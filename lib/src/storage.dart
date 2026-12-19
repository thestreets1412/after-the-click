part of 'lab.dart';

// Allow headroom for committing SQLite metadata after the PNG has been staged.
// Actual write and commit failures still go through journal recovery.
const _captureHeadroom = 128 * 1024;

class StorageUsage {
  const StorageUsage({
    required this.sourceBytes,
    required this.renderBytes,
    required this.databaseBytes,
    required this.pendingPrintBytes,
    required this.sourceCount,
    required this.freeBytes,
  });

  final int sourceBytes, renderBytes, databaseBytes;
  final int pendingPrintBytes, sourceCount;
  final int? freeBytes;

  int get libraryBytes => sourceBytes + renderBytes + databaseBytes;

  // Start at 2 MiB per PNG until the device has its own capture history.
  // A new shot eventually needs both its negative and its developed print.
  int? get estimatedShots {
    final free = freeBytes;
    if (free == null) return null;
    final available = free - pendingPrintBytes - _captureHeadroom;
    if (available <= 0) return 0;
    final perImage = sourceCount == 0
        ? 2 * 1024 * 1024
        : (sourceBytes / sourceCount).ceil();
    return available ~/ (2 * perImage);
  }
}

extension StorageManagement on LocalLab {
  Future<void> checkCaptureSpace() =>
      _run(() => _files.reserve(_captureHeadroom));

  Future<StorageUsage> storageUsage() => _run(() async {
    // Count asset records once even when many prints share a render.
    final row = await _one("""
      SELECT
        COALESCE(SUM(CASE WHEN kind='source' THEN size_bytes END),0) AS sources,
        COALESCE(SUM(CASE WHEN kind='render' THEN size_bytes END),0) AS renders,
        COUNT(CASE WHEN kind='source' THEN 1 END) AS source_count,
        (SELECT COALESCE(SUM(a.size_bytes),0)
           FROM frames f JOIN assets a ON a.id=f.source_id
           JOIN rolls r ON r.id=f.roll_id WHERE r.state!='opened') AS pending
      FROM assets
    """);
    var databaseBytes = 0;
    for (final name in [
      'lab.sqlite',
      'lab.sqlite-wal',
      'lab.sqlite-shm',
      'lab.sqlite-journal',
    ]) {
      final file = File(path.join(_directory, name));
      if (await FileSystemEntity.type(file.path, followLinks: false) ==
          FileSystemEntityType.file) {
        final stat = await file.stat();
        if (stat.type == FileSystemEntityType.file) databaseBytes += stat.size;
      }
    }
    int? free;
    try {
      free = await _files.availableBytes?.call();
      if (free != null && free < 0) free = null;
    } on Exception {
      // Platform storage information may temporarily be unavailable.
    }
    return StorageUsage(
      sourceBytes: row.read('sources'),
      renderBytes: row.read('renders'),
      databaseBytes: databaseBytes,
      pendingPrintBytes: row.read('pending'),
      sourceCount: row.read('source_count'),
      freeBytes: free,
    );
  });
}
