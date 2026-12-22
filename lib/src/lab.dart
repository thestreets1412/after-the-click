import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:clock/clock.dart';
import 'package:flutter/widgets.dart' show Characters;
import 'package:drift/drift.dart' show QueryRow, Variable;
import 'package:path/path.dart' as path;
import 'package:sqlite3/sqlite3.dart' show SqliteException;
import 'package:synchronized/synchronized.dart';

import 'archive.dart';
import 'database.dart' show LabDatabase;
import 'domain.dart';
import 'files.dart';
import 'film.dart';
import 'language.dart';

part 'journal.dart';
part 'backup.dart';
part 'storage.dart';
part 'exchange.dart';
part 'book_storage.dart';
part 'collection.dart';

enum Product { film, bag, box }

typedef Inventory = ({int stock, int bag, int slots});

enum OperationStatus { pending, done, aborted }

/// Deterministic boundaries used by fault tests, not analytics.
enum Checkpoint {
  journal,
  staged,
  renamed,
  beforeCommit,
  committed,
  beforeCleanup,
  removed,
}

typedef PrintInfo = ({String id, int ordinal, String note, String? albumId});
typedef AlbumInfo = ({String id, String title, int count, int? capacity});
typedef AlbumPrintInfo = ({String rollId, PrintInfo print});

final _random = Random.secure();
String _id() => List.generate(
  16,
  (_) => _random.nextInt(256).toRadixString(16).padLeft(2, '0'),
).join();

/// One owner per private directory. Use a single isolate and await close().
final class LocalLab {
  LocalLab._(
    this._db,
    this._files,
    this._clock,
    this._boxSize,
    this.quickDevelopment,
    this._checkpoint,
    this._lease,
    this._directory,
  );
  final LabDatabase _db;
  final AssetFiles _files;
  final Clock _clock;
  int _boxSize;
  final bool quickDevelopment;
  final void Function(Checkpoint)? _checkpoint;
  final RandomAccessFile _lease;
  final String _directory;
  final _lock = Lock();
  static final _owners = <String>{};
  bool _closed = false;
  bool _dirty = true;

  /// [root] must be a persistent, app-private, backup-excluded directory.
  static Future<LocalLab> open(
    Directory root, {
    Clock clock = const Clock(),
    int boxSize = 10,
    int startingFilm = 2,
    bool quickDevelopment = false,
    Future<int> Function()? availableBytes,
    void Function(Checkpoint)? checkpoint,
  }) async {
    if (boxSize < 1) throw ArgumentError.value(boxSize);
    await root.create(recursive: true);
    final dir = await root.resolveSymbolicLinks();
    if (!_owners.add(dir)) throw StateError('Already open');
    RandomAccessFile? lease;
    LabDatabase? db;
    try {
      lease = await File(path.join(dir, '.owner')).open(mode: FileMode.append);
      await lease.lock(FileLock.exclusive);
      db = LabDatabase(File(path.join(dir, 'lab.sqlite')));
      final lab = LocalLab._(
        db,
        AssetFiles(Directory(dir), availableBytes: availableBytes),
        clock,
        boxSize,
        quickDevelopment,
        checkpoint,
        lease,
        dir,
      );
      if (startingFilm < 0 || startingFilm > 10) {
        throw ArgumentError.value(startingFilm);
      }
      await lab._exec('INSERT OR IGNORE INTO supplies VALUES(1,?,10,?,?)', [
        startingFilm,
        boxSize,
        lab._today,
      ]);
      await lab._exec('INSERT OR IGNORE INTO camera_cabinet VALUES(1,0,0,0)');
      await lab._recover();
      await lab._clearBackupScratch();
      await lab.inventory();
      await lab._refreshAll();
      return lab;
    } catch (_) {
      try {
        await db?.close();
      } finally {
        await lease?.close();
        _owners.remove(dir);
      }
      rethrow;
    }
  }

  Future<void> close() => _lock.synchronized(() async {
    if (_closed) return;
    _closed = true;
    try {
      await _db.close();
    } finally {
      await _lease.close();
      _owners.remove(_directory);
    }
  });

  Future<T> _run<T>(Future<T> Function() task) => _lock.synchronized(() async {
    if (_closed) throw StateError('Closed');
    if (_dirty) await _recover();
    return task();
  });

  Future<List<QueryRow>> _rows(String sql, [List<String> args = const []]) =>
      _db
          .customSelect(sql, variables: args.map(Variable.withString).toList())
          .get();
  Future<QueryRow> _one(String sql, [List<String> args = const []]) async =>
      (await _rows(sql, args)).single;
  Future<void> _exec(String sql, [List<Object?> args = const []]) =>
      _db.customStatement(sql, args);
  int get _now => _clock.now().toUtc().microsecondsSinceEpoch;

  Future<OperationStatus?> operationStatus(String token) => _run(() async {
    final rows = await _rows("SELECT phase FROM operations WHERE id=?", [
      _clientKey(token),
    ]);
    return rows.isEmpty
        ? null
        : OperationStatus.values.byName(rows.single.read("phase"));
  });

  int get _today {
    final now = _clock.now().toLocal();
    return DateTime.utc(now.year, now.month, now.day).millisecondsSinceEpoch ~/
        Duration.millisecondsPerDay;
  }

  bool get freeShop =>
      !const bool.fromEnvironment('dart.vm.product') &&
      !const bool.fromEnvironment('dart.vm.profile');
  Future<Inventory> _restock() async {
    final day = _today;
    await _exec(
      'UPDATE supplies SET stock=min(bag,stock+?-last_day),last_day=? WHERE last_day<?',
      [day, day, day],
    );
    final row = await _one('SELECT * FROM supplies');
    return (
      stock: row.read<int>('stock'),
      bag: row.read<int>('bag'),
      slots: row.read<int>('slots'),
    );
  }

  Future<Inventory> inventory() => _run(() async {
    final state = await _db.transaction(_restock);
    _boxSize = state.slots;
    return state;
  });
  Future<Inventory> purchase(Product product) => _run(() async {
    if (!freeShop) throw StateError('Shop unavailable');
    final state = await _db.transaction(() async {
      final current = await _restock();
      if (product == Product.film && current.stock >= current.bag) {
        throw StateError('Bag full');
      }
      await _exec(switch (product) {
        Product.film => 'UPDATE supplies SET stock=stock+1',
        Product.bag => 'UPDATE supplies SET bag=bag+5',
        Product.box => 'UPDATE supplies SET slots=slots+5',
      });
      return _restock();
    });
    _boxSize = state.slots;
    return state;
  });

  Future<Roll> startRoll() => _run(
    () => _db.transaction(() async {
      if ((await _rows(
        "SELECT id FROM rolls WHERE state IN ('shooting','full')",
      )).isNotEmpty) {
        throw StateError('Active roll exists');
      }
      final bag = await _restock();
      if (bag.stock == 0) throw StateError('No film');
      await _exec('UPDATE supplies SET stock=stock-1');
      final id = _id();
      await _exec("INSERT INTO rolls (id,state) VALUES (?,'shooting')", [id]);
      if ((await _collection()).nextBangkok) {
        await _exec('INSERT INTO bangkok_rolls(roll_id) VALUES(?)', [id]);
        await _exec('UPDATE camera_cabinet SET next_bangkok=0');
      }
      return _load(id);
    }),
  );

  Future<Roll> _load(String id) async {
    final row = await _one(
      'SELECT r.*, EXISTS(SELECT 1 FROM bangkok_rolls WHERE roll_id=r.id) AS bangkok, (SELECT COUNT(*) FROM frames WHERE roll_id=r.id) AS exposures FROM rolls r WHERE id=?',
      [id],
    );
    DateTime? stamp(String key) {
      final value = row.readNullable<int>(key);
      return value == null
          ? null
          : DateTime.fromMicrosecondsSinceEpoch(value, isUtc: true);
    }

    return Roll(
      id: id,
      state: RollState.values.byName(row.read('state')),
      label: row.read('label'),
      bangkok: row.read<int>('bangkok') == 1,
      count: row.read('exposures'),
      submittedAtUtc: stamp('submitted_us'),
      readyAtUtc: stamp('ready_us'),
      openAtUtc: stamp('open_at_us'),
      letter: row.read<String>('state') == 'opened'
          ? row.read<String>('letter')
          : '',
      quickDevelopment: quickDevelopment,
    );
  }

  Future<void> _save(Roll r) =>
      _exec('UPDATE rolls SET state=?,submitted_us=?,ready_us=? WHERE id=?', [
        r.state.name,
        r.submittedAtUtc?.microsecondsSinceEpoch,
        r.storedDeadline?.microsecondsSinceEpoch,
        r.id,
      ]);
  Future<Roll> _refresh(String id) => _db.transaction(() async {
    final old = await _load(id);
    final next = old.refresh(_clock);
    if (next.state != old.state) {
      await _save(next);
      await _exec('INSERT INTO envelopes (roll_id) VALUES (?)', [id]);
    }
    return next;
  });
  Future<void> _refreshAll() async {
    for (final r in await _rows(
      "SELECT id FROM rolls WHERE state='developing'",
    )) {
      await _refresh(r.read('id'));
    }
  }

  Future<Roll> roll(String id) => _run(() => _refresh(id));
  Future<List<Roll>> rolls() => _run(() async {
    await _refreshAll();
    return [
      for (final r in await _rows('SELECT id FROM rolls ORDER BY rowid'))
        await _load(r.read('id')),
    ];
  });

  Future<void> submit(String id, {DateTime? openAtUtc, String letter = ''}) =>
      _run(
        () => _db.transaction(() async {
          final r = await _load(id);
          if (r.submittedAtUtc != null) return;
          final next = r.submit(_clock);
          if (openAtUtc != null && !openAtUtc.isAfter(next.submittedAtUtc!)) {
            throw ArgumentError('Choose a future date');
          }
          if (Characters(letter).length > 1000) {
            throw ArgumentError('Letter too long');
          }
          await _save(next);
          if (openAtUtc != null || letter.isNotEmpty) {
            await _exec('UPDATE rolls SET open_at_us=?,letter=? WHERE id=?', [
              openAtUtc?.microsecondsSinceEpoch,
              letter.trim(),
              id,
            ]);
          }
        }),
      );

  Future<void> claim(String id) => _run(() async {
    // Becoming ready must survive even if the negative box is full.
    final r = await _refresh(id);
    final next = r.claim();
    if (next.state == r.state) return;
    await _atomic(() async {
      final used = (await _rows('SELECT slot FROM negatives'))
          .map((row) => row.read<int>('slot'))
          .toSet();
      if (used.length >= _boxSize) throw StateError('Negative box full');
      var slot = 1;
      while (used.contains(slot)) {
        slot++;
      }
      await _exec('INSERT INTO negatives (roll_id,slot) VALUES (?,?)', [
        id,
        slot,
      ]);
      await _exec('UPDATE envelopes SET claimed_us=? WHERE roll_id=?', [
        _now,
        id,
      ]);
      await _save(next);
    });
  });

  Future<void> capture(
    String id,
    String operationId,
    Uint8List bytes, {
    FilmLook look = const FilmLook(),
  }) {
    final snapshot = Uint8List.fromList(bytes);
    return _run(() async {
      final key = _clientKey(operationId);
      final roll = await _load(id);
      if (!roll.bangkok && look.film == Film.bangkok) {
        throw StateError(
          'Bangkok 1998 must be selected before loading the roll',
        );
      }
      final applied = roll.bangkok
          ? FilmLook.capture(
              Film.bangkok,
              look.light,
              stamp: look.stamp,
              buddhist: look.buddhist,
            )
          : look;
      // A repeated shutter operation can arrive after the counter advanced.
      // Keep its original rendering recipe without modifying existing rolls.
      final first =
          roll.count == 0 ||
          (await _rows(
            "SELECT 1 FROM operations WHERE id=? AND kind='capture' AND phase='done' AND target LIKE '%:leader'",
            [key],
          )).isNotEmpty;
      final seed = first
          ? int.tryParse(id.substring(0, min(id.length, 8)), radix: 16) ?? 0
          : null;
      final (clean, hash) = await AssetFiles.prepareCapture(
        snapshot,
        applied,
        seed,
      );
      final target = first ? '$id:$hash:leader' : '$id:$hash';
      if (await _alreadyDone(key, 'capture', target)) return;
      final r = roll.capture();
      final slot = _Output(_id(), _id(), r.count, clean.length, hash);
      await _prepare(key, 'capture', target, [slot], input: clean);
    });
  }

  Future<void> openEnvelope(String id) => _run(() async {
    final r = await _load(id);
    if (r.visible) return;
    r.open(); // Require sealed before reading sources.
    final outputs = [
      for (final row in await _rows(
        'SELECT f.id,f.ordinal,a.size_bytes,a.digest FROM frames f JOIN assets a ON a.id=f.source_id WHERE f.roll_id=? ORDER BY ordinal',
        [id],
      ))
        _Output(
          _id(),
          row.read('id'),
          row.read('ordinal'),
          row.read('size_bytes'),
          row.read('digest'),
        ),
    ];
    if (outputs.length != r.count) throw const AssetCorrupt();
    await _prepare('open:$id', 'open', id, outputs);
  });

  Future<bool> _rights(String id) async => (await _rows(
    "SELECT n.slot FROM negatives n JOIN rolls r ON r.id=n.roll_id WHERE n.roll_id=? AND r.state='opened'",
    [id],
  )).isNotEmpty;
  Future<bool> canReprint(String id) => _run(() => _rights(id));

  int get boxSize => _boxSize;
  Future<Set<String>> negativeRolls() => _run(
    () async => {
      for (final row in await _rows('SELECT roll_id FROM negatives'))
        row.read<String>('roll_id'),
    },
  );

  Future<void> reprint(String id, int ordinal, String operationId) =>
      _run(() async {
        final key = _clientKey(operationId);
        final target = '$id:$ordinal';
        if (await _alreadyDone(key, 'copy', target)) return;
        await _unlockedRoll(id);
        if (!await _rights(id)) throw StateError('No reprint rights');
        final row = await _one(
          'SELECT f.id,a.size_bytes,a.digest FROM frames f JOIN assets a ON a.id=f.source_id WHERE f.roll_id=? AND f.ordinal=?',
          [id, ordinal.toString()],
        );
        final frame = row.read<String>('id');
        final existing = await _rows(
          'SELECT render_id FROM prints WHERE frame_id=? LIMIT 1',
          [frame],
        );
        if (existing.isNotEmpty) {
          final asset = existing.single.read<String>('render_id');
          await _asset(asset);
          await _atomic(() async {
            await _record(key, 'copy', target, 'done', '[]');
            await _insertPrint(id, frame, asset, 'copy', key);
          });
        } else {
          await _prepare(key, 'copy', target, [
            _Output(
              _id(),
              frame,
              ordinal,
              row.read('size_bytes'),
              row.read('digest'),
            ),
          ]);
        }
      });

  Future<List<PrintInfo>> prints(String id) => _run(() async {
    if (!(await _load(id)).visible) throw StateError('Envelope not opened');
    final rows = await _rows(
      'SELECT p.id,p.album_id,p.note,f.ordinal FROM prints p JOIN frames f ON f.id=p.frame_id WHERE f.roll_id=? AND p.id NOT IN (SELECT item FROM transfers WHERE phase=\'sending\') ORDER BY f.ordinal,p.rowid',
      [id],
    );
    return rows.map(_info).toList();
  });

  static PrintInfo _info(QueryRow r) => (
    id: r.read<String>('id'),
    ordinal: r.read<int>('ordinal'),
    note: r.read<String>('note'),
    albumId: r.readNullable<String>('album_id'),
  );

  Future<Set<String>> excludedAlbums() => _run(
    () async => {
      for (final row in await _rows(
        'SELECT id FROM albums WHERE memory_excluded=1',
      ))
        row.read<String>('id'),
    },
  );

  Future<void> setAlbumExcluded(String id, bool excluded) => _run(() async {
    await _one('SELECT id FROM albums WHERE id=?', [id]);
    await _exec('UPDATE albums SET memory_excluded=? WHERE id=?', [
      excluded ? 1 : 0,
      id,
    ]);
  });

  Future<List<AlbumInfo>> albums() => _run(() async {
    final rows = await _rows('''
      SELECT a.id, a.title, a.capacity, COUNT(p.id) AS used
      FROM albums a LEFT JOIN prints p ON p.album_id=a.id
      GROUP BY a.id ORDER BY a.rowid''');
    return [
      for (final row in rows)
        (
          id: row.read<String>('id'),
          title: row.read<String>('title'),
          count: row.read<int>('used'),
          capacity: row.readNullable<int>('capacity'),
        ),
    ];
  });

  Future<List<AlbumPrintInfo>> albumPrints(String albumId) => _run(() async {
    final rows = await _rows(
      '''
      SELECT p.id,p.album_id,p.note,f.ordinal,f.roll_id FROM prints p
      JOIN frames f ON f.id=p.frame_id JOIN rolls r ON r.id=f.roll_id
      WHERE p.album_id=? AND r.state='opened' AND p.id NOT IN (SELECT item FROM transfers WHERE phase='sending') ORDER BY p.rowid''',
      [albumId],
    );
    return [
      for (final row in rows)
        (rollId: row.read<String>('roll_id'), print: _info(row)),
    ];
  });

  Future<Uint8List> _asset(String id) async {
    final a = await _one('SELECT * FROM assets WHERE id=?', [id]);
    return _files.read(id, a.read('size_bytes'), a.read('digest'));
  }

  Future<QueryRow> _print(String id) => _one(
    '''SELECT p.*,f.roll_id,f.ordinal FROM prints p
    JOIN frames f ON f.id=p.frame_id JOIN rolls r ON r.id=f.roll_id
    WHERE p.id=? AND r.state='opened' AND p.id NOT IN (SELECT item FROM transfers WHERE phase='sending') ''',
    [id],
  );
  Future<Uint8List> readPrint(String id) =>
      _run(() async => _asset((await _print(id)).read('render_id')));

  /// Call explicitly after [readPrint] reports corruption. Never resurrect a
  /// discarded print, manufacture a new source, or bypass a revoked negative.
  Future<void> repairPrint(String printId) => _run(() async {
    final row = await _print(printId);
    final roll = row.read<String>('roll_id');
    if (!await _rights(roll)) throw StateError('No reprint rights');
    final old = row.read<String>('render_id');
    try {
      await _asset(old);
      return;
    } on AssetCorrupt {
      // Preserve the print ID, album and notes, including those of all copies.
      final expected = await _one(
        'SELECT size_bytes,digest FROM assets WHERE id=?',
        [old],
      );
      await _prepare('repair:$old', 'repair', '$roll:$old', [
        _Output(
          _id(),
          row.read('frame_id'),
          row.read('ordinal'),
          expected.read('size_bytes'),
          expected.read('digest'),
        ),
      ]);
    }
  });

  Future<void> nameRoll(String id, String title) => _run(() async {
    await _load(id);
    await _exec('UPDATE rolls SET label=? WHERE id=?', [title.trim(), id]);
  });

  Future<Uint8List> negativeFrame(String id, int ordinal) => _run(() async {
    if (!await _rights(id)) throw StateError('Negative unavailable');
    final row = await _one(
      'SELECT source_id FROM frames WHERE roll_id=? AND ordinal=?',
      [id, ordinal.toString()],
    );
    return _asset(row.read('source_id'));
  });

  Future<String> printDesign(String id) =>
      _run(() async => (await _print(id)).read<String>('design'));

  Future<void> saveBack(String id, String note, String design) =>
      _run(() async {
        await _print(id);
        await _exec('UPDATE prints SET note=?,design=? WHERE id=?', [
          note,
          design,
          id,
        ]);
      });

  Future<void> renameAlbum(String id, String title) => _run(() async {
    if (title.trim().isEmpty) throw ArgumentError('Empty album title');
    await _one('SELECT id FROM albums WHERE id=?', [id]);
    await _exec('UPDATE albums SET title=? WHERE id=?', [title.trim(), id]);
  });

  Future<void> discardAlbum(String id, Set<String> confirmed) {
    final expected = Set<String>.of(confirmed);
    return _run(
      () => _atomic(() async {
        await _one('SELECT id FROM albums WHERE id=?', [id]);
        final rows = await _rows('SELECT id FROM prints WHERE album_id=?', [
          id,
        ]);
        if (rows.length != expected.length ||
            rows.any((r) => !expected.contains(r.read<String>('id')))) {
          throw StateError('Album changed');
        }
        if ((await _rows(
          "SELECT 1 FROM transfers t JOIN prints p ON t.item=p.id WHERE p.album_id=? AND t.phase='sending'",
          [id],
        )).isNotEmpty) {
          throw StateError('Transfer pending');
        }
        // The existing recovery queue retains renders shared by surviving copies.
        await _exec(
          'INSERT OR IGNORE INTO cleanup SELECT render_id FROM prints WHERE album_id=?',
          [id],
        );
        await _exec('DELETE FROM prints WHERE album_id=?', [id]);
        await _exec('DELETE FROM albums WHERE id=?', [id]);
      }),
    );
  }

  Future<void> writeNote(String id, String note) => _run(() async {
    await _print(id);
    await _exec('UPDATE prints SET note=? WHERE id=?', [note, id]);
  });
  Future<String> createAlbum(String title, {int? capacity}) => _run(() async {
    if (capacity != null && capacity < 1) throw ArgumentError.value(capacity);
    final id = _id();
    await _exec('INSERT INTO albums(id,title,capacity) VALUES(?,?,?)', [
      id,
      title,
      capacity,
    ]);
    return id;
  });
  Future<void> move(String id, String? albumId) => _run(
    () => _db.transaction(() async {
      final p = await _print(id);
      if (p.readNullable<String>('album_id') == albumId) return;
      if (albumId != null) {
        final a = await _one(
          'SELECT capacity,(SELECT count(*) FROM prints WHERE album_id=albums.id) AS used FROM albums WHERE id=?',
          [albumId],
        );
        final limit = a.readNullable<int>('capacity');
        if (limit != null && a.read<int>('used') >= limit) {
          throw StateError('Album full');
        }
      }
      await _exec('DELETE FROM book_slots WHERE print_id=?', [id]);
      await _exec('UPDATE prints SET album_id=?,envelope_id=? WHERE id=?', [
        albumId,
        albumId == null ? p.read<String>('roll_id') : null,
        id,
      ]);
    }),
  );

  Future<void> discardPrint(String id) => _run(
    () => _atomic(() async {
      if ((await _rows('SELECT id FROM prints WHERE id=?', [id])).isEmpty) {
        return;
      }
      final p = await _print(id);
      await _exec('DELETE FROM prints WHERE id=?', [id]);
      await _exec('INSERT OR IGNORE INTO cleanup VALUES(?)', [
        p.read<String>('render_id'),
      ]);
    }),
  );

  Future<void> discardNegative(String id) => _run(
    () => _atomic(() async {
      if (!(await _load(id)).visible) throw StateError('Envelope not opened');
      await _unlockedRoll(id);
      if (!await _rights(id)) return;
      // Do not destroy a good source if a kept print needs repair.
      for (final row in await _rows(
        'SELECT DISTINCT p.render_id FROM prints p JOIN frames f ON f.id=p.frame_id WHERE f.roll_id=?',
        [id],
      )) {
        await _asset(row.read('render_id'));
      }
      await _exec(
        'INSERT OR IGNORE INTO cleanup SELECT source_id FROM frames WHERE roll_id=? AND source_id IS NOT NULL',
        [id],
      );
      await _exec('UPDATE frames SET source_id=NULL WHERE roll_id=?', [id]);
      await _exec('DELETE FROM negatives WHERE roll_id=?', [id]);
    }),
  );
}
