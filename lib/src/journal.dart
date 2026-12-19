part of 'lab.dart';

/// The random asset ID determines both paths. Never put image bytes or
/// user-entered notes into a recovery record.
final class _Output {
  const _Output(this.asset, this.frame, this.ordinal, this.size, this.hash);
  final String asset, frame, hash;
  final int ordinal, size;
  List<Object> toJson() => [asset, frame, ordinal, size, hash];
  factory _Output.parse(List<dynamic> v) => _Output(
    v[0] as String,
    v[1] as String,
    v[2] as int,
    v[3] as int,
    v[4] as String,
  );
}

String _clientKey(String token) {
  if (token.isEmpty || token.length > 100) {
    throw ArgumentError('Invalid operation token');
  }
  return 'client:${AssetFiles.digest(Uint8List.fromList(utf8.encode(token)))}';
}

extension _Journal on LocalLab {
  Future<bool> _alreadyDone(String key, String kind, String target) async {
    final rows = await _rows('SELECT * FROM operations WHERE id=?', [key]);
    if (rows.isEmpty) return false;
    final op = rows.single;
    if (op.read<String>('kind') != kind ||
        op.read<String>('target') != target) {
      throw StateError('Operation token was reused for a different request');
    }
    return op.read<String>('phase') == 'done';
  }

  Future<void> _record(
    String key,
    String kind,
    String target,
    String phase,
    String manifest,
  ) => _exec(
    '''INSERT INTO operations(id,kind,target,phase,manifest) VALUES(?,?,?,?,?)
       ON CONFLICT(id) DO UPDATE SET phase=excluded.phase,manifest=excluded.manifest
       WHERE operations.phase='aborted' ''',
    [key, kind, target, phase, manifest],
  );

  Future<void> _transaction(Future<void> Function() body) =>
      _db.transaction(() async {
        await body();
        _checkpoint?.call(Checkpoint.beforeCommit);
      });

  /// Commands with no new files need only SQLite's own rollback journal.
  Future<void> _atomic(Future<void> Function() body) async {
    _dirty = true;
    await _transaction(body);
    _checkpoint?.call(Checkpoint.committed);
    await _cleanup();
    _dirty = false;
  }

  Future<void> _prepare(
    String key,
    String kind,
    String target,
    List<_Output> files, {
    Uint8List? input,
  }) async {
    final bytes = files.fold<int>(0, (n, e) => n + e.size);
    await _files.reserve(bytes + (kind == 'capture' ? _captureHeadroom : 0));
    _dirty = true;
    await _record(key, kind, target, 'pending', jsonEncode(files));
    _checkpoint?.call(Checkpoint.journal);
    try {
      // Read one source at a time even for full rolls.
      for (final out in files) {
        final bytes =
            input ??
            await _asset(
              (await _one('SELECT source_id FROM frames WHERE id=?', [
                out.frame,
              ])).read('source_id'),
            );
        await _files.stage(out.asset, bytes);
        _checkpoint?.call(Checkpoint.staged);
      }
      await _finish(key, kind, target, files);
      if (kind == 'repair') await _cleanup();
    } on FileSystemException {
      await _abort(key, files);
      rethrow;
    } on AssetCorrupt {
      await _abort(key, files);
      rethrow;
    } on SqliteException {
      // If SQLite cannot even write the abort marker, leave the durable
      // pending intent for reconciliation. Never guess the commit outcome.
      await _abort(key, files);
      rethrow;
    }
    _dirty = false;
  }

  Future<void> _abort(String key, List<_Output> files) async {
    final row = await _one('SELECT phase FROM operations WHERE id=?', [key]);
    if (row.read<String>('phase') != 'pending') return;
    for (final out in files) {
      if ((await _rows('SELECT id FROM assets WHERE id=?', [
        out.asset,
      ])).isNotEmpty) {
        throw StateError('Pending asset already referenced');
      }
      await _files.remove(out.asset);
    }
    await _exec(
      "UPDATE operations SET phase='aborted',manifest='[]' WHERE id=?",
      [key],
    );
  }

  Future<void> _insertPrint(
    String roll,
    String frame,
    String render,
    String origin,
    String key,
  ) => _exec(
    'INSERT INTO prints(id,frame_id,render_id,envelope_id,origin,op_id) VALUES(?,?,?,?,?,?)',
    [_id(), frame, render, roll, origin, key],
  );

  Future<void> _finish(
    String key,
    String kind,
    String target,
    List<_Output> files,
  ) async {
    for (final out in files) {
      await _files.publish(out.asset, out.size, out.hash);
      _checkpoint?.call(Checkpoint.renamed);
    }
    final id = target.split(':').first;
    await _transaction(() async {
      final r = kind == 'receive' ? null : await _load(id);
      if (kind == 'open' &&
          (r!.state != RollState.sealed || files.length != r.count)) {
        throw StateError('Incomplete envelope');
      }
      if ((kind == 'copy' || kind == 'repair') && !await _rights(id)) {
        throw StateError('No reprint rights');
      }
      for (final out in files) {
        await _exec(
          'INSERT INTO assets(id,relative_path,size_bytes,digest,kind) VALUES(?,?,?,?,?)',
          [
            out.asset,
            'assets/${out.asset}.png',
            out.size,
            out.hash,
            kind == 'capture' ? 'source' : 'render',
          ],
        );
        if (kind == 'receive') {
          await _publishGift(target.split(':').last, id, out, key);
        } else if (kind == 'capture') {
          final next = r!.capture();
          if (next.count != out.ordinal || files.length != 1) {
            throw StateError('Stale exposure');
          }
          await _exec(
            'INSERT INTO frames(id,roll_id,ordinal,source_id) VALUES(?,?,?,?)',
            [out.frame, id, out.ordinal, out.asset],
          );
          await _save(next);
        } else if (kind == 'repair') {
          final old = target.split(':').last;
          await _exec(
            'UPDATE prints SET render_id=? WHERE frame_id=? AND render_id=?',
            [out.asset, out.frame, old],
          );
          await _exec('INSERT OR IGNORE INTO cleanup VALUES(?)', [old]);
        } else {
          await _insertPrint(
            id,
            out.frame,
            out.asset,
            kind == 'open' ? 'initial' : 'copy',
            key,
          );
        }
      }
      if (kind == 'open') {
        await _exec('UPDATE envelopes SET opened_us=? WHERE roll_id=?', [
          _now,
          id,
        ]);
        await _save(r!.open());
      }
      await _exec(
        "UPDATE operations SET phase='done',manifest='[]' WHERE id=?",
        [key],
      );
    });
    _checkpoint?.call(Checkpoint.committed);
  }

  Future<void> _recover() async {
    for (final op in await _rows(
      "SELECT * FROM operations WHERE phase='pending'",
    )) {
      final key = op.read<String>('id');
      final manifest = jsonDecode(op.read<String>('manifest')) as List<dynamic>;
      final files = manifest.cast<List<dynamic>>().map(_Output.parse).toList();
      try {
        await _finish(key, op.read('kind'), op.read('target'), files);
      } on AssetCorrupt {
        // An incomplete batch cannot expose a partial envelope.
        await _abort(key, files);
      }
    }
    await _cleanup();
    _dirty = false;
  }

  /// Only drain after pending work resolves, while the writer lock is held.
  Future<void> _cleanup() async {
    for (final row in await _rows('SELECT asset_id FROM cleanup')) {
      final id = row.read<String>('asset_id');
      final refs = await _rows(
        'SELECT id FROM frames WHERE source_id=? UNION ALL SELECT id FROM prints WHERE render_id=?',
        [id, id],
      );
      if (refs.isEmpty) {
        _checkpoint?.call(Checkpoint.beforeCleanup);
        await _files.remove(id);
        _checkpoint?.call(Checkpoint.removed);
      }
      await _db.transaction(() async {
        await _exec('DELETE FROM cleanup WHERE asset_id=?', [id]);
        if (refs.isEmpty) await _exec('DELETE FROM assets WHERE id=?', [id]);
      });
    }
  }
}
