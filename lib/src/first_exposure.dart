import 'dart:math' as math;

import 'package:image/image.dart' as img;

/// Simulate a short section exposed while loading. A roll's random ID keeps
/// its pattern stable across retries. The live finder never calls this pass.
enum FirstExposure { leader, flare, leak }

void exposeFirstFrame(img.Image photo, int seed) {
  final w = photo.width, h = photo.height;
  if (math.min(w, h) < 32) return;
  final random = math.Random(seed);
  final kind = FirstExposure.values[seed % FirstExposure.values.length];
  final right = random.nextBool();
  final phase = random.nextDouble() * math.pi * 2;
  final centre = .18 + random.nextDouble() * .64;
  final reach = .075 + random.nextDouble() * .085;
  final tilt = (random.nextDouble() - .5) * .055;
  final width = math.min(w, (w * .34).ceil());
  final pixels = photo.toUint8List();
  for (var y = 0; y < h; y++) {
    final v = y / h;
    final dy = v - centre;
    final ripple =
        .004 * math.sin(phase + v * 17) + .0013 * math.sin(phase + v * 76);
    final boundary = reach + tilt * (v - .5) + ripple;
    final plume = math.exp(-dy * dy * 15);
    final jitter = (random.nextDouble() - .5) * .002;
    for (var x = 0; x < width; x++) {
      final u = x / w;
      final grain = (random.nextDouble() - .5);
      final d = u - boundary + jitter + grain * .003;
      // Different falloff for each colour creates the amber/red fringe.
      double red, green, blue;
      switch (kind) {
        case FirstExposure.leader:
          final tail = math.max(0.0, d);
          red = math.exp(-tail * tail * 270);
          green = math.exp(-tail * tail * 1700);
          blue = math.exp(-tail * tail * 7800);
        case FirstExposure.flare:
          final offset = u - (boundary * .65 + .042 * math.sin(v * 5 + phase));
          final streak = math.exp(-offset * offset * 950);
          final haze = math.exp(-u * u * 36);
          red = (.51 + .48 * plume) * haze + .39 * streak;
          green = .27 * haze + (.24 + .58 * plume) * streak;
          blue = .08 * haze + .47 * plume * streak;
        case FirstExposure.leak:
          final pool = math.exp(-u * u / (reach * reach * 1.55) - dy * dy * 8);
          final edge = math.exp(-u * 24);
          red = .94 * pool + .29 * edge;
          green = .55 * pool * pool + .28 * edge;
          blue = .16 * pool * pool + .12 * edge;
      }
      final fade = ((.34 - u) / .09).clamp(0.0, 1.0) * (1 + grain * .065);
      final i = 4 * (y * w + (right ? w - 1 - x : x));
      int expose(int value, double light) =>
          (value + (255 - value) * (light * fade).clamp(0.0, 1.0)).round();
      pixels[i] = expose(pixels[i], red);
      pixels[i + 1] = expose(pixels[i + 1], green);
      pixels[i + 2] = expose(pixels[i + 2], blue);
    }
  }
}
