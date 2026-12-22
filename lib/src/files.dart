import 'dart:io';

import 'film.dart';
import 'date_segments.dart';
import 'first_exposure.dart';

import 'dart:isolate';
import 'dart:math' as math;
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
  static Future<(Uint8List, String)> prepareCapture(
    Uint8List input, [
    FilmLook look = const FilmLook(),
    int? firstFrameSeed,
  ]) => Isolate.run(() {
    final clean = normalize(input, look, firstFrameSeed);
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
  static Uint8List normalize(
    Uint8List input, [
    FilmLook look = const FilmLook(),
    int? firstFrameSeed,
  ]) {
    final oriented = img.bakeOrientation(_decode(input));
    final raster = oriented.convert(format: img.Format.uint8, numChannels: 4);
    final pixels = raster.toUint8List();
    look.apply(pixels);
    final clean = img.Image.fromBytes(
      width: raster.width,
      height: raster.height,
      bytes: pixels.buffer,
      bytesOffset: pixels.offsetInBytes,
      numChannels: 4,
    );
    if (look.film == Film.nightlife || look.film == Film.sunset) {
      _lightBloom(clean, look.film == Film.sunset);
    }
    if (firstFrameSeed != null) exposeFirstFrame(clean, firstFrameSeed);
    final stamp = look.stampText;
    if (stamp != null) _dateStamp(clean, stamp);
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

/// Expose a seven-segment date onto the oriented frame. Work only in the
/// bottom-right strip, with a soft red halo and a brighter orange core.
void _dateStamp(img.Image image, String text) {
  final edge = math.min(image.width, image.height);
  if (edge < 16 || image.width < 48) return;
  final scale = math.max(1.0, edge / 175);
  final top = image.height - 15 * scale;
  var left = image.width - 45 * scale;
  for (final ch in text.codeUnits) {
    if (ch == 32) {
      left += DateSegments.gap * scale;
      continue;
    }
    final mask = DateSegments.masks[ch - 48];
    for (var y = (top - 1.5 * scale).floor(); y < top + 9.5 * scale; y++) {
      final dy = (y - top) / scale;
      for (var x = (left - scale).floor(); x < left + 5 * scale; x++) {
        final dx = (x - left) / scale;
        var distance = 2.0;
        for (final (i, bar) in DateSegments.bars.indexed) {
          if (mask & (1 << i) == 0) continue;
          final (cx, cy, horizontal) = bar;
          final a = (dx - cx).abs(), b = (dy - cy).abs();
          // Intersect the bar with two diagonal cuts for tapered LED ends.
          final across = horizontal ? b : a;
          final bevel = (a + b - DateSegments.halfLength) * .70710678;
          distance = math.min(
            distance,
            math.max(across - DateSegments.radius, bevel),
          );
        }
        if (distance > 1.1) continue;
        final core = (.5 - distance * scale).clamp(0.0, 1.0);
        final halo =
            .48 * math.exp(-2.4 * math.pow(math.max(0.0, distance), 2));
        final pixel = image.getPixel(x, y);
        final opacity = halo + core * (1 - halo);
        pixel
          ..r = (pixel.r * (1 - opacity) + 255 * opacity).round()
          ..g = (pixel.g * (1 - opacity) + 38 * halo * (1 - core) + 143 * core)
              .round()
          ..b = (pixel.b * (1 - opacity) + 41 * core).round();
      }
    }
    left += DateSegments.spacing * scale;
  }
}

/// Develop a soft halo around bright points, without lifting the whole frame.
/// Work at 1/6 scale, then sample bilinearly into the metadata-free raster.
void _lightBloom(img.Image photo, bool warm) {
  const step = 6;
  if (photo.width < 36 || photo.height < 36) return;
  final glow = img.copyResize(
    photo,
    width: photo.width ~/ step,
    height: photo.height ~/ step,
    interpolation: img.Interpolation.average,
  );
  for (final p in glow) {
    final strength = warm
        ? ((p.r - 195) / 60).clamp(0, 1) * ((p.g - p.b + 18) / 80).clamp(0, 1)
        : ((p.rMaxValueForGlow - 165) / 90).clamp(0, 1);
    p.setRgb(
      p.r * strength,
      p.g * strength * (warm ? .78 : 1),
      p.b * strength * (warm ? .45 : 1),
    );
  }
  img.gaussianBlur(glow, radius: warm ? 5 : 3);
  final target = photo.toUint8List();
  final mask = glow.toUint8List();
  final gain = warm ? .36 : .52;
  for (var y = 0; y < photo.height; y++) {
    final fy = y * (glow.height - 1) / (photo.height - 1);
    final y0 = fy.floor(), dy = fy - y0;
    final y1 = y0 + 1 < glow.height ? y0 + 1 : y0;
    for (var x = 0; x < photo.width; x++) {
      final fx = x * (glow.width - 1) / (photo.width - 1);
      final x0 = fx.floor(), dx = fx - x0;
      final x1 = x0 + 1 < glow.width ? x0 + 1 : x0;
      for (int c = 0; c < 3; c++) {
        final a =
            mask[4 * (y0 * glow.width + x0) + c] * (1 - dx) +
            mask[4 * (y0 * glow.width + x1) + c] * dx;
        final b =
            mask[4 * (y1 * glow.width + x0) + c] * (1 - dx) +
            mask[4 * (y1 * glow.width + x1) + c] * dx;
        final i = (y * photo.width + x) * 4 + c;
        target[i] =
            (target[i] + (1 - target[i] / 255) * gain * (a * (1 - dy) + b * dy))
                .round()
                .clamp(0, 255);
      }
    }
  }
}

extension on img.Pixel {
  num get rMaxValueForGlow => r > g ? (r > b ? r : b) : (g > b ? g : b);
}
