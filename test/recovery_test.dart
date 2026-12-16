import 'dart:io';
import 'dart:typed_data';

import 'package:after_the_click/after_the_click.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';

class _Stop implements Exception {}

void main() {
  late Directory root;
  late DateTime now;
  late LocalLab lab;
  late String id;
  late Uint8List bytes;
  void Function(Checkpoint)? interrupt;
  late int free;
  Future<LocalLab> connect() => LocalLab.open(
    root,
    clock: Clock(() => now),
    availableBytes: () async => free,
    checkpoint: (step) => interrupt?.call(step),
  );
  void stop(Checkpoint boundary) {
    interrupt = (step) {
      if (step == boundary) throw _Stop();
    };
  }

  Future<void> restart() async {
    interrupt = null;
    await lab.close();
    lab = await connect();
  }

  List<File> files(String ext) => root
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith(ext))
      .toList();
  Future<void> audit(int count) async {
    await lab.close();
    expect(files('.part'), isEmpty);
    final db = sqlite3.open(p.join(root.path, 'lab.sqlite'));
    try {
      expect(db.select('PRAGMA integrity_check').single.values.single, 'ok');
      expect(db.select('PRAGMA foreign_key_check'), isEmpty);
      expect(db.select('SELECT * FROM cleanup'), isEmpty);
      expect(
        db.select("SELECT * FROM operations WHERE phase='pending'"),
        isEmpty,
      );
      expect(
        db
            .select('SELECT relative_path FROM assets')
            .map(
              (row) => p.join(
                root.path,
                p.normalize(row['relative_path'] as String),
              ),
            ),
        unorderedEquals(files('.png').map((f) => f.path)),
      );
      expect(files('.png'), hasLength(count));
    } finally {
      db.close();
    }
  }

  Future<void> ready([int n = 1]) async {
    for (var i = 0; i < n; i++) {
      await lab.capture(id, 'f$i', bytes);
    }
    await lab.submit(id);
    now = now.add(const Duration(hours: 48));
    await lab.roll(id);
  }

  Future<void> opened([int n = 1]) async {
    await ready(n);
    await lab.claim(id);
    await lab.openEnvelope(id);
  }

  setUp(() async {
    free = 100000000;
    interrupt = null;
    root = await Directory.systemTemp.createTemp('lab-fault-');
    addTearDown(() => root.delete(recursive: true));
    now = DateTime.utc(2026, 2, 1, 10);
    bytes = img.encodePng(img.Image(width: 3, height: 2));
    lab = await connect();
    addTearDown(() => lab.close());
    id = (await lab.startRoll()).id;
  });

  test('A08 refuse another owner and reject changed operation input', () async {
    await expectLater(connect(), throwsStateError);
    await lab.capture(id, 'a', bytes);
    await expectLater(
      lab.capture(id, 'a', img.encodePng(img.Image(width: 1, height: 1))),
      throwsStateError,
    );
    expect((await lab.roll(id)).count, 1);
  });

  for (final step in [
    Checkpoint.journal,
    Checkpoint.staged,
    Checkpoint.renamed,
    Checkpoint.beforeCommit,
    Checkpoint.committed,
  ]) {
    test('A08 stop at $step on capture, reopen twice and replay', () async {
      stop(step);
      await expectLater(lab.capture(id, 'one', bytes), throwsA(isA<_Stop>()));
      for (var i = 0; i < 2; i++) {
        await restart();
        final aborted = step == Checkpoint.journal;
        expect((await lab.roll(id)).count, aborted ? 0 : 1);
        expect(
          await lab.operationStatus('one'),
          aborted ? OperationStatus.aborted : OperationStatus.done,
        );
      }
      await lab.capture(id, 'one', bytes);
      expect((await lab.roll(id)).count, 1);
      await audit(1);
    });
    test('A08 all-or-none envelope at $step', () async {
      await ready(3);
      await lab.claim(id);
      stop(step);
      await expectLater(lab.openEnvelope(id), throwsA(isA<_Stop>()));
      for (var i = 0; i < 2; i++) {
        await restart();
        if (step == Checkpoint.journal || step == Checkpoint.staged) {
          expect((await lab.roll(id)).state, RollState.sealed);
          await expectLater(lab.prints(id), throwsStateError);
          expect(files('.png'), hasLength(3));
        } else {
          expect(await lab.prints(id), hasLength(3));
        }
      }
      await lab.openEnvelope(id);
      expect(await lab.prints(id), hasLength(3));
      await audit(6);
    });
    test(
      'A08 new render only once after last print discarded at $step',
      () async {
        await opened();
        await lab.discardPrint((await lab.prints(id)).single.id);
        stop(step);
        await expectLater(lab.reprint(id, 1, 'new'), throwsA(isA<_Stop>()));
        for (var i = 0; i < 2; i++) {
          await restart();
          expect(
            await lab.prints(id),
            hasLength(step == Checkpoint.journal ? 0 : 1),
          );
        }
        await lab.reprint(id, 1, 'new');
        expect((await lab.prints(id)).single.note, isEmpty);
        await audit(2);
      },
    );
  }

  for (final step in [Checkpoint.beforeCommit, Checkpoint.committed]) {
    test('A08 interrupted claim and shared reprint at $step', () async {
      await ready();
      stop(step);
      await expectLater(lab.claim(id), throwsA(isA<_Stop>()));
      await restart();
      expect(
        (await lab.roll(id)).state,
        step == Checkpoint.committed ? RollState.sealed : RollState.ready,
      );
      await lab.claim(id);
      await lab.openEnvelope(id);
      stop(step);
      await expectLater(lab.reprint(id, 1, 'copy'), throwsA(isA<_Stop>()));
      await restart();
      expect(
        await lab.prints(id),
        hasLength(step == Checkpoint.committed ? 2 : 1),
      );
      await lab.reprint(id, 1, 'copy');
      await restart();
      expect(await lab.prints(id), hasLength(2));
      await audit(2);
    });
  }

  for (final step in [
    Checkpoint.beforeCommit,
    Checkpoint.committed,
    Checkpoint.beforeCleanup,
    Checkpoint.removed,
  ]) {
    for (final negative in [true, false]) {
      test('A08 discard ${negative ? 'negative' : 'print'} at $step', () async {
        await opened();
        final print = (await lab.prints(id)).single;
        Future<void> discard() =>
            negative ? lab.discardNegative(id) : lab.discardPrint(print.id);
        stop(step);
        await expectLater(discard(), throwsA(isA<_Stop>()));
        for (var i = 0; i < 2; i++) {
          await restart();
          final rollback = step == Checkpoint.beforeCommit;
          expect(await lab.canReprint(id), !negative || rollback);
          expect(await lab.prints(id), hasLength(negative || rollback ? 1 : 0));
          if (negative) expect(await lab.readPrint(print.id), isNotEmpty);
        }
        await discard();
        await audit(1);
      });
    }
  }

  test(
    'A09 low space before capture and mid-batch stops publication',
    () async {
      free = 0;
      await expectLater(
        lab.capture(id, 'f0', bytes),
        throwsA(isA<FileSystemException>()),
      );
      expect((await lab.roll(id)).count, 0);
      free = 1000000;
      await ready(3);
      await lab.claim(id);
      interrupt = (step) {
        if (step == Checkpoint.staged) free = 0;
      };
      await expectLater(
        lab.openEnvelope(id),
        throwsA(isA<FileSystemException>()),
      );
      await restart();
      expect(files('.png'), hasLength(3));
      expect((await lab.roll(id)).state, RollState.sealed);
      free = 1000000;
      await lab.openEnvelope(id);
      await audit(6);
    },
  );

  test(
    'A09 inject SQLITE_FULL inside transaction; abort and retry same ID',
    () async {
      interrupt = (step) {
        if (step == Checkpoint.beforeCommit) {
          throw SqliteException(
            extendedResultCode: 13,
            message: 'simulated SQLITE_FULL',
          );
        }
      };
      await expectLater(
        lab.capture(id, 'f0', bytes),
        throwsA(isA<SqliteException>()),
      );
      await restart();
      expect(await lab.operationStatus('f0'), OperationStatus.aborted);
      expect((await lab.roll(id)).count, 0);
      expect(files('.png'), isEmpty);
      await lab.capture(id, 'f0', bytes);
      await audit(1);
    },
  );

  test('A09 torn stage: no lost slot and no orphan on second start', () async {
    stop(Checkpoint.staged);
    await expectLater(lab.capture(id, 'a', bytes), throwsA(isA<_Stop>()));
    await lab.close();
    await files('.part').single.writeAsBytes([0, 1]);
    await restart();
    await restart();
    expect((await lab.roll(id)).count, 0);
    expect(await lab.operationStatus('a'), OperationStatus.aborted);
    await audit(0);
  });

  test('A09 committed source corruption does not open or drop rows', () async {
    await ready();
    await lab.claim(id);
    final source = files('.png').single;
    final original = await source.readAsBytes();
    await source.writeAsBytes([0, 1]);
    await restart();
    await expectLater(lab.openEnvelope(id), throwsA(isA<AssetCorrupt>()));
    await restart();
    expect((await lab.roll(id)).state, RollState.sealed);
    expect((await lab.roll(id)).count, 1);
    expect(await source.readAsBytes(), [0, 1]);
    await source.writeAsBytes(original);
    await lab.openEnvelope(id);
    await audit(2);
  });

  test(
    'A09 damaged shared render repaired only from retained source',
    () async {
      await opened();
      await lab.reprint(id, 1, 'copy');
      final pair = await lab.prints(id);
      await lab.writeNote(pair.first.id, 'ต้นแบบ');
      final original = await lab.readPrint(pair.first.id);
      await lab.close();
      final db = sqlite3.open(p.join(root.path, 'lab.sqlite'));
      final file = File(
        p.join(
          root.path,
          db
                  .select(
                    "SELECT relative_path FROM assets WHERE kind='render'",
                  )
                  .single['relative_path']
              as String,
        ),
      );
      db.close();
      await file.writeAsBytes([0, 1]);
      await restart();
      await expectLater(
        lab.readPrint(pair.first.id),
        throwsA(isA<AssetCorrupt>()),
      );
      await expectLater(lab.discardNegative(id), throwsA(isA<AssetCorrupt>()));
      expect(await lab.canReprint(id), isTrue);
      stop(Checkpoint.renamed);
      await expectLater(lab.repairPrint(pair.last.id), throwsA(isA<_Stop>()));
      await restart();
      await restart();
      expect((await lab.prints(id)).first.note, 'ต้นแบบ');
      for (final print in pair) {
        expect(await lab.readPrint(print.id), orderedEquals(original));
      }
      await lab.discardNegative(id);
      await files('.png').single.delete();
      await restart();
      await expectLater(
        lab.readPrint(pair.last.id),
        throwsA(isA<AssetCorrupt>()),
      );
      await expectLater(lab.repairPrint(pair.last.id), throwsStateError);
      expect(await lab.prints(id), hasLength(2));
      expect(await lab.canReprint(id), isFalse);
      expect(files('.png'), isEmpty);
    },
  );

  test('schema enforces one active roll, first print, slot and envelope', () async {
    await opened();
    await lab.startRoll();
    await lab.close();
    final db = sqlite3.open(p.join(root.path, 'lab.sqlite'));
    try {
      db.execute('PRAGMA foreign_keys=ON');
      for (final sql in [
        "INSERT INTO rolls(id,state) VALUES('extra','shooting')",
        "INSERT INTO frames SELECT 'extra',roll_id,ordinal,NULL FROM frames",
        "INSERT INTO frames SELECT 'extra',roll_id,13,NULL FROM frames",
        "INSERT INTO envelopes SELECT * FROM envelopes",
        "UPDATE prints SET envelope_id=NULL",
        "INSERT INTO operations VALUES ('extra','open','x','done','[]'); INSERT INTO prints SELECT 'second',frame_id,render_id,envelope_id,NULL,'','initial','extra' FROM prints",
        "DELETE FROM assets WHERE kind='render'",
      ]) {
        expect(
          () => db.execute(sql),
          throwsA(isA<SqliteException>()),
          reason: sql,
        );
      }
      db.execute(
        "INSERT INTO envelopes SELECT id,NULL,NULL FROM rolls WHERE state='shooting'",
      );
      expect(
        () => db.execute(
          "INSERT INTO negatives SELECT id,1 FROM rolls WHERE state='shooting'",
        ),
        throwsA(isA<SqliteException>()),
      );
    } finally {
      db.close();
    }
  });
}
