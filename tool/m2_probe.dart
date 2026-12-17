// From the repository root, run dart run tool/m2_probe.dart.
// Synthetic storage benchmark only. Never accepts a path or real photos.
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:after_the_click/after_the_click.dart';
import 'package:image/image.dart' as img;

const _width = 1280;
const _height = 720;
const _orientations = [1, 3, 6, 8];

void _check(bool valid, String label) {
  if (!valid) throw StateError(label);
}

Uint8List _sample(int frame, int orientation) {
  final image = img.Image(width: _width, height: _height);
  final noise = Random(frame);
  for (final pixel in image) {
    // Distinctive top-left marker against a textured background.
    if (pixel.x < 80 && pixel.y < 80) {
      pixel.setRgb(255, 0, 0);
    } else {
      final grain = noise.nextInt(40);
      pixel.setRgb(
        20 + grain,
        50 + pixel.x ~/ 9 + grain,
        50 + pixel.y ~/ 5 + grain,
      );
    }
  }
  image.exif.imageIfd.orientation = orientation;
  image.exif.gpsIfd.setGpsLocation(latitude: 0, longitude: 0);
  final jpeg = img.encodeJpg(image, quality: 90);
  _check(
    img.decodeJpg(jpeg)!.exif.gpsIfd.hasGPSLatitude,
    'Missing GPS fixture',
  );
  return jpeg;
}

void _verify(Uint8List bytes, int orientation) {
  final photo = img.decodePng(bytes)!;
  final rotated = orientation == 6 || orientation == 8;
  _check(
    photo.width == (rotated ? _height : _width) &&
        photo.height == (rotated ? _width : _height),
    'Wrong dimensions',
  );
  final marker = photo.getPixel(
    orientation == 3 || orientation == 6 ? photo.width - 40 : 40,
    orientation == 3 || orientation == 8 ? photo.height - 40 : 40,
  );
  _check(marker.r > 220 && marker.g < 40 && marker.b < 40, 'Wrong rotation');
  _check(photo.exif.isEmpty, 'Retained EXIF');
}

class _Meter {
  _Meter(this.root);
  final Directory root;
  int peak = 0, stagingPeak = 0, stored = 0, total = 0;

  void sample() {
    total = stored = 0;
    var staging = 0;
    for (final file
        in root
            .listSync(recursive: true, followLinks: false)
            .whereType<File>()) {
      final bytes = file.lengthSync();
      total += bytes;
      if (file.path.endsWith('.part')) staging += bytes;
      if (file.path.endsWith('.png')) stored += bytes;
    }
    peak = max(peak, total);
    stagingPeak = max(stagingPeak, staging);
  }

  Future<void> measure(
    String step,
    Future<void> Function() action, {
    int jpeg = 0,
  }) async {
    peak = stagingPeak = 0;
    sample();
    final before = stored;
    final timer = Stopwatch()..start();
    await action();
    timer.stop();
    sample();
    final ms = (timer.elapsedMicroseconds / 1000).toStringAsFixed(1);
    stdout.writeln(
      '| $step | $ms | $jpeg | ${stored - before} | $stagingPeak | $peak | $total |',
    );
  }
}

Future<void> main() async {
  final root = await Directory.systemTemp.createTemp('m2-storage-');
  try {
    final meter = _Meter(root);
    var now = DateTime.utc(2026, 1, 1);
    final lab = await LocalLab.open(
      root,
      clock: Clock(() => now),
      checkpoint: (_) => meter.sample(),
    );
    try {
      final id = (await lab.startRoll()).id;
      stdout.writeln(
        '| Step | ms | JPEG B | PNG delta B | Stage peak B | Peak B | End B |',
      );
      stdout.writeln('| --- | ---: | ---: | ---: | ---: | ---: | ---: |');
      for (var i = 0; i < Roll.exposures; i++) {
        final jpeg = _sample(i, _orientations[i % 4]);
        await meter.measure(
          '${i + 1}',
          () => lab.capture(id, 'shot-$i', jpeg),
          jpeg: jpeg.length,
        );
      }
      _check((await lab.roll(id)).state == RollState.full, 'Incomplete roll');
      await lab.submit(id);
      now = now.add(Roll.developmentTime);
      await lab.claim(id);
      await meter.measure('Open', () => lab.openEnvelope(id));
      await meter.measure('Reprint', () => lab.reprint(id, 1, 'extra'));
      final prints = await lab.prints(id);
      _check(
        prints.length == Roll.exposures + 1 &&
            prints.map((p) => p.ordinal).toSet().length == Roll.exposures &&
            prints.where((p) => p.ordinal == 1).length == 2,
        'Wrong prints',
      );
      for (final print in prints) {
        _verify(
          await lab.readPrint(print.id),
          _orientations[(print.ordinal - 1) % 4],
        );
      }
      stdout.writeln(
        'Verified ${prints.length} prints. Process max RSS: ${ProcessInfo.maxRss} B',
      );
    } finally {
      await lab.close();
    }
  } finally {
    await root.delete(recursive: true);
  }
}
