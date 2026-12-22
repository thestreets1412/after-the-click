import 'dart:typed_data';

import 'language.dart';

enum Film {
  natural('Original', 'สีธรรมชาติ', 'Natural colours', 0xff486a5e),
  honey('Sunday', 'แดดอุ่น สีทองนุ่ม', 'Soft, golden sunlight', 0xffb85a20),
  coast('Seaside', 'ฟ้าอมเขียว สีจาง', 'Faded blue-green tones', 0xff37647a),
  mono('Noir', 'ขาวดำ เงาเข้ม', 'Black and white, deep shadows', 0xff33332f),
  sunset(
    'Sunset',
    'ทองอุ่น แสงฟุ้งหลังล้าง',
    'Warm gold, glow after development',
    0xffcb4822,
  ),
  nightlife(
    'Nightlife',
    'นีออนสด แสงฟุ้งหลังล้าง',
    'Vivid neon, glow after development',
    0xff543971,
  ),
  bangkok(
    'Bangkok 1998',
    'แดดสีอำพัน เงาอมเขียว ใช้ทั้งม้วน',
    'Amber sunlight, jade shadows · full roll',
    0xffad4c28,
  );

  static const standard = [natural, honey, coast, mono, sunset, nightlife];

  const Film(this.name, this._thai, this._english, this.ink);
  final String name;
  final String _thai, _english;
  String get description => tr(_thai, _english);
  final int ink;
}

/// A per-frame tonal adjustment, not a hardware ISO or exposure setting.
/// The same sRGB transform drives the viewfinder and the stored negative.
class FilmLook {
  const FilmLook([Film film = Film.natural, int light = 0])
    : this.capture(film, light);
  const FilmLook.capture(
    this.film,
    this.light, {
    this.stamp,
    this.buddhist = false,
  });
  final Film film;
  final int light;
  final DateTime? stamp;
  final bool buddhist;

  /// Local shutter date, frozen with the other capture settings for retries.
  String? get stampText {
    final date = stamp;
    if (date == null) return null;
    String two(int value) => (value % 100).toString().padLeft(2, '0');
    final year = date.year + (buddhist ? 543 : 0);
    return '${two(date.day)} ${two(date.month)} ${two(year)}';
  }

  List<double> get matrix {
    final List<double> m = switch (film) {
      // Amber highlights and raised blue-green shadows on faded stock.
      Film.bangkok => [
        1.12,
        .055,
        -.025,
        0,
        -4,
        .035,
        .91,
        .015,
        0,
        10,
        -.095,
        .055,
        .79,
        0,
        22,
        0,
        0,
        0,
        1,
        0,
      ],
      Film.natural => [
        1,
        0,
        0,
        0,
        0,
        0,
        1,
        0,
        0,
        0,
        0,
        0,
        1,
        0,
        0,
        0,
        0,
        0,
        1,
        0,
      ],
      Film.honey => [
        1.01,
        .06,
        0,
        0,
        9,
        .035,
        .92,
        .015,
        0,
        6,
        .025,
        .055,
        .77,
        0,
        8,
        0,
        0,
        0,
        1,
        0,
      ],
      Film.coast => [
        .75,
        .12,
        .04,
        0,
        9,
        .07,
        .81,
        .09,
        0,
        14,
        .05,
        .16,
        .76,
        0,
        19,
        0,
        0,
        0,
        1,
        0,
      ],
      Film.sunset => [
        1.24,
        -.04,
        -.04,
        0,
        -9,
        .08,
        1.01,
        -.04,
        0,
        -9,
        -.09,
        .02,
        .91,
        0,
        -2,
        0,
        0,
        0,
        1,
        0,
      ],
      Film.nightlife => [
        1.26,
        -.16,
        .02,
        0,
        -14,
        -.12,
        1.22,
        .04,
        0,
        -15,
        .05,
        -.06,
        1.23,
        0,
        -5,
        0,
        0,
        0,
        1,
        0,
      ],
      Film.mono => [
        for (var i = 0; i < 3; i++) ...[.32, .66, .12, 0.0, -12.0],
        0,
        0,
        0,
        1,
        0,
      ],
    };
    for (var i = 0; i < 15; i++) {
      if (i % 5 != 4) m[i] *= 1 + light * .14;
    }
    return m;
  }

  void apply(Uint8List rgba) {
    if (film == Film.natural && light == 0) return;
    final m = matrix;
    for (var i = 0; i < rgba.length; i += 4) {
      final r = rgba[i], g = rgba[i + 1], b = rgba[i + 2];
      for (var c = 0; c < 3; c++) {
        final j = c * 5;
        rgba[i + c] = (m[j] * r + m[j + 1] * g + m[j + 2] * b + m[j + 4])
            .round()
            .clamp(0, 255);
      }
    }
  }
}
