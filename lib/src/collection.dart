part of 'lab.dart';

typedef CollectionInfo = ({bool unlocked, bool pocket90, bool nextBangkok});

/// Device-local M11 trial. This is never proof of a real store purchase.
extension CameraCollection on LocalLab {
  Future<CollectionInfo> _collection() async {
    final row = await _one('SELECT * FROM camera_cabinet WHERE singleton=1');
    return (
      unlocked: row.read<int>('unlocked') == 1,
      pocket90: row.read<int>('pocket90') == 1,
      nextBangkok: row.read<int>('next_bangkok') == 1,
    );
  }

  Future<CollectionInfo> collection() => _run(_collection);

  Future<CollectionInfo> unlockBangkok() => _run(() async {
    if (!freeShop) throw StateError('Trial unavailable');
    await _exec('UPDATE camera_cabinet SET unlocked=1');
    return _collection();
  });

  Future<CollectionInfo> selectCollection({
    bool? pocket90,
    bool? nextBangkok,
  }) => _run(() async {
    final current = await _collection();
    final pocket = pocket90 ?? current.pocket90;
    final stock = nextBangkok ?? current.nextBangkok;
    if ((pocket || stock) && !current.unlocked) {
      throw StateError('Collection locked');
    }
    await _exec('UPDATE camera_cabinet SET pocket90=?, next_bangkok=?', [
      pocket ? 1 : 0,
      stock ? 1 : 0,
    ]);
    return _collection();
  });

  Future<Set<String>> bangkokCovers() => _run(
    () async => {
      for (final row in await _rows('SELECT album_id FROM bangkok_covers'))
        row.read<String>('album_id'),
    },
  );

  Future<void> setBangkokCover(String albumId, bool enabled) => _run(() async {
    if (enabled && !(await _collection()).unlocked) {
      throw StateError('Collection locked');
    }
    await _one('SELECT id FROM albums WHERE id=?', [albumId]);
    await _exec(
      enabled
          ? 'INSERT OR IGNORE INTO bangkok_covers(album_id) VALUES(?)'
          : 'DELETE FROM bangkok_covers WHERE album_id=?',
      [albumId],
    );
  });
}
