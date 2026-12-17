import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as path;

/// Missing or untrusted bytes. Never include a path, a photo or its digest.
class AssetCorrupt implements Exception {
  const AssetCorrupt();
}

/// Private storage for still photos. The host supplies a persistent private
/// root (including its trusted ancestors) and serializes access with the DB.
/// Only the journal owner knows when removing a file is safe.
class AssetFiles {
  AssetFiles(Directory root, {this.availableBytes}) : _root = root.absolute;

  final Directory _root;
  final Future<int> Function()? availableBytes;
  static final _idPattern = RegExp(r'^[a-f0-9]{32}$');
  // Provisional decode limits, not target camera resolution or album quotas.
  static const _maxPixels = 24000000;
  static const _maxBytes = 128 * 1024 * 1024;

  static String digest(Uint8List bytes) => sha256.convert(bytes).toString();

  // Pass only pixels and strings to workers. The database and storage lease
  // remain on the owning isolate, including during recovery.
  static Future<(Uint8List, String)> prepareCapture(Uint8List input) =>
      Isolate.run(() {
        final clean = normalize(input);
        return (clean, digest(clean));
      });

  static Future<void> _checkPng(Uint8List bytes, [String? expected]) =>
      Isolate.run(() {
        if (expected != null && digest(bytes) != expected) {
          throw const AssetCorrupt();
        }
        _decode(bytes, pngOnly: true);
      });

  static img.Image _decode(Uint8List bytes, {bool pngOnly = false}) {
    if (bytes.length < 8 || bytes.length > _maxBytes) {
      throw const AssetCorrupt();
    }
    final data = ByteData.sublistView(bytes);
    final img.Decoder decoder;
    if (data.getUint32(0) == 0x89504e47 &&
        data.getUint32(bytes.length - 8) == 0x49454e44 &&
        data.getUint32(bytes.length - 4) == 0xae426082) {
      decoder = img.PngDecoder(maxPixels: _maxPixels);
    } else if (!pngOnly &&
        data.getUint16(0) == 0xffd8 &&
        data.getUint16(bytes.length - 2) == 0xffd9) {
      decoder = img.JpegDecoder(maxPixels: _maxPixels);
    } else {
      throw const AssetCorrupt();
    }
    try {
      final info = decoder.startDecode(bytes);
      if (info != null &&
          info.numFrames == 1 &&
          info.width > 0 &&
          info.height > 0 &&
          info.width * info.height <= _maxPixels) {
        final image = decoder.decodeFrame(0);
        if (image != null) return image;
      }
    } on Exception {
      throw const AssetCorrupt();
    } on ArgumentError {
      throw const AssetCorrupt();
    }
    throw const AssetCorrupt();
  }

  /// Keep only oriented pixels. Reconstruct the raster to avoid copying EXIF,
  /// GPS, embedded thumbnails, comments or profiles into the stored PNG.
  static Uint8List normalize(Uint8List input) {
    final oriented = img.bakeOrientation(_decode(input));
    final raster = oriented.convert(format: img.Format.uint8, numChannels: 4);
    final pixels = raster.toUint8List();
    final clean = img.Image.fromBytes(
      width: raster.width,
      height: raster.height,
      bytes: pixels.buffer,
      bytesOffset: pixels.offsetInBytes,
      numChannels: 4,
    );
    return img.encodePng(clean);
  }

  /// A preflight estimate, not a guarantee. Always handle write/flush errors.
  Future<void> reserve(int bytes) async {
    if (bytes < 0) throw ArgumentError('Invalid byte count');
    final probe = availableBytes;
    if (probe != null && await probe() < bytes) {
      throw const FileSystemException('Insufficient private storage');
    }
  }

  static Future<FileSystemEntityType> _type(FileSystemEntity entry) =>
      FileSystemEntity.type(entry.path, followLinks: false);

  Future<File> _file(
    String id, {
    required bool staged,
    bool create = false,
  }) async {
    if (!_idPattern.hasMatch(id)) throw ArgumentError('Invalid asset id');
    final directory = Directory(
      path.join(_root.path, staged ? 'staging' : 'assets'),
    );
    for (final dir in [_root, directory]) {
      if (create && await _type(dir) == FileSystemEntityType.notFound) {
        await dir.create(recursive: true);
      }
      final type = await _type(dir);
      if (type != FileSystemEntityType.directory &&
          type != FileSystemEntityType.notFound) {
        throw const FileSystemException('Unsafe asset directory');
      }
    }
    final file = File(
      path.join(directory.path, staged ? '$id.part' : '$id.png'),
    );
    final type = await _type(file);
    if (type != FileSystemEntityType.file &&
        type != FileSystemEntityType.notFound) {
      throw const FileSystemException('Unsafe asset entry');
    }
    return file;
  }

  Future<Uint8List> _verified(File file, int length, String expected) async {
    if (length <= 0 ||
        length > _maxBytes ||
        !await file.exists() ||
        await file.length() != length) {
      throw const AssetCorrupt();
    }
    final bytes = await file.readAsBytes();
    if (bytes.length != length) {
      throw const AssetCorrupt();
    }
    await _checkPng(bytes, expected);
    return bytes;
  }

  /// Only pass the output of [normalize] or [read] here. Do not overwrite a
  /// previous attempt. The journal reconciles incomplete stages separately.
  Future<void> stage(String id, Uint8List bytes) async {
    final file = await _file(id, staged: true, create: true);
    if (await file.exists()) {
      await _verified(file, bytes.length, digest(bytes));
      return;
    }
    await reserve(bytes.length);
    await _checkPng(bytes);
    await file.create(exclusive: true);
    await file.writeAsBytes(bytes, flush: true);
  }

  /// The rename is the only publication point. Both subdirectories must
  /// share a filesystem. On retry after a crash the final file may exist.
  Future<void> publish(String id, int length, String digest) async {
    final target = await _file(id, staged: false, create: true);
    if (await target.exists()) {
      await _verified(target, length, digest);
      await discardStage(id);
      return;
    }
    final stage = await _file(id, staged: true);
    await _verified(stage, length, digest);
    await stage.rename(target.path);
  }

  Future<Uint8List> read(String id, int length, String digest) async =>
      _verified(await _file(id, staged: false), length, digest);

  Future<void> discardStage(String id) async {
    final file = await _file(id, staged: true);
    if (await file.exists()) await file.delete();
  }

  Future<void> remove(String id) async {
    await discardStage(id);
    final file = await _file(id, staged: false);
    if (await file.exists()) await file.delete();
  }
}
