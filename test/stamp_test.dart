import 'package:after_the_click/src/files.dart';
import 'package:after_the_click/src/film.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

void main() {
  test('Optional shutter date uses two-digit DD MM YY in either era', () {
    expect(const FilmLook().stampText, isNull);
    final date = DateTime(2026, 8, 2, 23, 59);
    expect(
      FilmLook.capture(Film.natural, 0, stamp: date).stampText,
      '02 08 26',
    );
    expect(
      FilmLook.capture(Film.natural, 0, stamp: date, buddhist: true).stampText,
      '02 08 69',
    );
    expect(
      FilmLook.capture(
        Film.natural,
        0,
        stamp: DateTime(2057),
        buddhist: true,
      ).stampText,
      '01 01 00',
    );
  });

  test('Stamp survives monochrome processing and stays inside the corner', () {
    for (final (w, h) in [(350, 525), (525, 350)]) {
      final png = img.encodePng(img.Image(width: w, height: h));
      final date = DateTime(2026, 1, 1);
      final look = FilmLook.capture(Film.mono, 0, stamp: date);
      final bytes = AssetFiles.normalize(png, look);
      expect(AssetFiles.normalize(png, look), bytes);
      final photo = img.decodePng(bytes)!;
      expect(photo.any((p) => p.r == 255 && p.g > p.b), isTrue);
      expect(
        photo.any((p) => p.r > 0 && (p.x < w - 94 || p.y < h - 34)),
        isFalse,
      );
      final be = FilmLook.capture(Film.mono, 0, stamp: date, buddhist: true);
      expect(AssetFiles.normalize(png, be), isNot(equals(bytes)));
    }
  });
}
