part of 'lab.dart';

// Stable column order for archive version 4, independent of SQLite migrations.
// Pairing secrets and device-local delivery receipts never leave this device.
const _columns = {
  'rolls': 'id,state,submitted_us,ready_us,label,open_at_us,letter',
  'frames': 'id,roll_id,ordinal,source_id',
  'envelopes': 'roll_id,claimed_us,opened_us',
  'negatives': 'roll_id,slot',
  'albums': 'id,title,capacity,cover_id,memory_excluded',
  'operations': 'id,kind,target,phase,manifest',
  'prints':
      'id,frame_id,render_id,envelope_id,album_id,note,design,origin,op_id',
  'book_pages': 'album_id,page_no,layout,caption',
  'book_slots': 'album_id,page_no,position,print_id',
  'supplies': 'singleton,stock,bag,slots,last_day',
  'camera_cabinet': 'singleton,unlocked,pocket90,next_bangkok',
  'bangkok_rolls': 'roll_id',
  'bangkok_covers': 'album_id',
};
const _metadataLimit = 64 * 1024 * 1024;

class TransferConflict implements Exception {}

extension LibraryBackup on LocalLab {
  Directory get _scratch => Directory(path.join(_directory, 'backup-work'));

  Future<void> _clearBackupScratch() async {
    final dir = _scratch;
    if (await FileSystemEntity.type(dir.path, followLinks: false) ==
        FileSystemEntityType.directory) {
      await dir.delete(recursive: true);
    }
  }

  Future<void> _checkTransfers() async {
    if ((await _rows(
      "SELECT id FROM transfers WHERE phase IN ('sending','held','sent') LIMIT 1",
    )).isNotEmpty) {
      throw TransferConflict();
    }
  }

  Future<void> _withSnapshot(Future<void> Function(File) work) =>
      _run(() async {
        await _checkTransfers();
        await _clearBackupScratch();
        if (await FileSystemEntity.type(_scratch.path, followLinks: false) !=
            FileSystemEntityType.notFound) {
          throw const FileSystemException('Unsafe backup directory');
        }
        await _scratch.create();
        try {
          await work(File(path.join(_scratch.path, 'snapshot')));
        } finally {
          try {
            await _clearBackupScratch();
          } on FileSystemException {
            // Retried under the library lease at startup.
          }
        }
      });

  Future<void> createBackup(File destination, String password) =>
      _withSnapshot((snapshot) async {
        final metadata = <String, Object>{'version': 4};
        for (final table in _columns.entries) {
          final rows = await _rows(
            'SELECT ${table.value} FROM ${table.key} ORDER BY rowid',
          );
          metadata[table.key] = [
            for (final row in rows) row.data.values.toList(),
          ];
        }
        final assets = await _rows(
          'SELECT id,size_bytes,digest,kind FROM assets ORDER BY rowid',
        );
        metadata['assets'] = [for (final a in assets) a.data.values.toList()];
        final header = utf8.encode(jsonEncode(metadata));
        if (header.length > _metadataLimit) {
          throw const FormatException('Library index too large');
        }
        final size = assets.fold<int>(
          header.length,
          (sum, a) => sum + a.read<int>('size_bytes'),
        );
        await _files.reserve(size * 2 + 2 * 1024 * 1024);
        final out = await snapshot.open(mode: FileMode.write);
        try {
          await out.writeFrom(
            (ByteData(4)..setUint32(0, header.length)).buffer.asUint8List(),
          );
          await out.writeFrom(header);
          for (final a in assets) {
            await out.writeFrom(
              await _files.read(
                a.read('id'),
                a.read('size_bytes'),
                a.read('digest'),
              ),
            );
          }
        } finally {
          await out.close();
        }
        await encryptArchive(snapshot, destination, password);
      });

  Future<void> restoreBackup(File source, String password) => _withSnapshot((
    snapshot,
  ) async {
    await _files.reserve(2 * (await source.length()) + 2 * 1024 * 1024);
    await decryptArchive(source, snapshot, password);
    final input = await snapshot.open();
    try {
      final length = ByteData.sublistView(await input.read(4)).getUint32(0);
      if (length > _metadataLimit) throw const FormatException();
      final data = jsonDecode(
        utf8.decode(await input.read(length)),
      ) as Map<String, dynamic>;
      // Older readers must reject v2 rather than drop a future pickup date.
      if (data['version'] == 1) {
        for (final row in data['rolls'] as List) {
          (row as List).addAll([null, '']);
        }
        for (final row in data['albums'] as List) {
          (row as List).add(0);
        }
      }
      if (data['version'] == 1 || data['version'] == 2) {
        data['book_pages'] = [];
        data['book_slots'] = [];
      }
      if (const [1, 2, 3].contains(data['version'])) {
        data['camera_cabinet'] = [
          [1, 0, 0, 0],
        ];
        data['bangkok_rolls'] = [];
        data['bangkok_covers'] = [];
      } else if (data['version'] != 4) {
        throw const FormatException('Unsupported backup');
      }
      List<List<dynamic>> rows(String table) =>
          (data[table] as List).cast<List<dynamic>>();
      if (rows('operations').any((r) => r[3] == 'pending')) {
        throw const FormatException();
      }
      final sent = {
        for (final r in await _rows(
          "SELECT item FROM transfers WHERE phase='done'",
        ))
          r.read<String>('item'),
      };
      if (rows('prints').any((p) => sent.contains(p.first))) {
        throw TransferConflict();
      }
      // A transfer receipt survives restore. Never replace a still-owned
      // gift with an older snapshot that predates its arrival, including
      // after moving the print out of the inbox or migrating devices.
      final incomingIds = rows('prints').map((p) => p.first as String).toSet();
      final gifts = await _rows(
        "SELECT p.id FROM prints p JOIN operations o ON p.op_id=o.id WHERE o.kind='receive'",
      );
      if (gifts.any((p) => !incomingIds.contains(p.read<String>('id')))) {
        throw TransferConflict();
      }
      final ids = <String, String>{};
      // Register fresh files for cleanup before writing them. After interruption
      // _recover removes only unreferenced files, on either side of the commit.
      _dirty = true;
      await _db.transaction(() async {
        for (final asset in rows('assets')) {
          final old = asset[0] as String;
          final id = _id();
          if (ids.containsKey(old)) throw const FormatException();
          ids[old] = id;
          await _exec('INSERT INTO assets VALUES(?,?,?,?,?)', [
            id,
            'assets/$id.png',
            ...asset.skip(1),
          ]);
          await _exec('INSERT INTO cleanup VALUES(?)', [id]);
        }
      });
      for (final asset in rows('assets')) {
        final id = ids[asset.first]!;
        final size = asset[1] as int;
        if (size <= 0 || size > 128 * 1024 * 1024) {
          throw const FormatException();
        }
        final bytes = await input.read(size);
        if (bytes.length != size || AssetFiles.digest(bytes) != asset[2]) {
          throw const FormatException();
        }
        await _files.stage(id, bytes);
        await _files.publish(id, size, asset[2] as String);
      }
      if (await input.position() != await input.length()) {
        throw const FormatException();
      }
      final slots = rows('supplies').single[3] as int;
      // An older snapshot can replace the library but cannot revoke a local unlock.
      final keepUnlock = (await _collection()).unlocked;
      await _db.transaction(() async {
        for (final name in _columns.keys.toList().reversed) {
          await _exec('DELETE FROM $name');
        }
        await _exec('INSERT OR IGNORE INTO cleanup SELECT id FROM assets');
        for (final entry in _columns.entries) {
          final count = entry.value.split(',').length;
          final placeholders = List.filled(count, '?').join(',');
          for (final row in rows(entry.key)) {
            if (row.length != count) throw const FormatException();
            if (entry.key == 'frames' && row[3] != null) row[3] = ids[row[3]]!;
            if (entry.key == 'prints') row[2] = ids[row[2]]!;
            await _exec(
              'INSERT INTO ${entry.key} (${entry.value}) VALUES ($placeholders)',
              row.cast<Object?>(),
            );
          }
        }
        await _validateRestoredLibrary(slots);
        if (keepUnlock) {
          await _exec('UPDATE camera_cabinet SET unlocked=1');
        }
      });
      _boxSize = slots;
    } finally {
      await input.close();
      if (_dirty) {
        try {
          await _cleanup();
          _dirty = false;
        } on FileSystemException {
          // The transaction already decided which library survives.
        }
      }
    }
  });

  // Run before commit. Foreign keys alone allow a full roll with zero frames
  // or a sealed envelope without the originals needed to open it.
  Future<void> _validateRestoredLibrary(int slots) async {
    if ((await _rows('PRAGMA foreign_key_check')).isNotEmpty) {
      throw const FormatException('Broken backup references');
    }
    if (!(await _collection()).unlocked &&
        (await _rows(
          'SELECT 1 FROM bangkok_rolls UNION ALL SELECT 1 FROM bangkok_covers LIMIT 1',
        )).isNotEmpty) {
      throw const FormatException('Missing trial collection');
    }
    await _validateBooks();
    for (final row in await _rows('SELECT id FROM rolls')) {
      await _load(row.read<String>('id')); // Validate counts and timestamps.
    }
    final invalid = await _rows(
      '''
      SELECT r.id FROM rolls r
      LEFT JOIN envelopes e ON e.roll_id = r.id
      LEFT JOIN negatives n ON n.roll_id = r.id
      LEFT JOIN frames f ON f.roll_id = r.id
      GROUP BY r.id
      HAVING (r.state IN ('ready','sealed','opened')) != (e.roll_id IS NOT NULL)
          OR (r.state IN ('sealed','opened')) != (e.claimed_us IS NOT NULL)
          OR (r.state = 'opened') != (e.opened_us IS NOT NULL)
          OR (r.state = 'sealed' AND n.slot IS NULL)
          OR (n.slot IS NOT NULL AND (e.claimed_us IS NULL OR n.slot > ?))
          OR MAX(f.ordinal) != COUNT(f.id)
          OR COUNT(f.source_id) != CASE WHEN r.state = 'opened' AND n.slot IS NULL
                                          THEN 0 ELSE COUNT(f.id) END
      UNION ALL
      SELECT p.id FROM prints p
      JOIN frames f ON p.frame_id = f.id
      JOIN rolls r ON r.id = f.roll_id
      WHERE r.state != 'opened' OR p.envelope_id != r.id
      LIMIT 1
    ''',
      [slots.toString()],
    );
    if (invalid.isNotEmpty) throw const FormatException('Inconsistent library');
  }
}
