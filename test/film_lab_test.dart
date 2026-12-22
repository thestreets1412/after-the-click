import 'dart:io';

import 'package:after_the_click/src/files.dart';

import 'package:after_the_click/after_the_click.dart';
import 'package:after_the_click/src/film.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

void main() {
  test(
    'new stocks bloom around light sources without globally lifting shadows',
    () {
      for (final film in [Film.sunset, Film.nightlife]) {
        final sample = img.Image(width: 144, height: 144);
        for (int y = 54; y < 90; y++) {
          for (int x = 54; x < 90; x++) {
            sample.setPixelRgb(x, y, 255, 180, 32);
          }
        }
        final result = img.decodePng(
          AssetFiles.normalize(img.encodePng(sample), FilmLook(film)),
        )!;
        expect(result.getPixel(92, 72).r, greaterThan(result.getPixel(0, 0).r));
        expect(result.getPixel(0, 0).r, 0);
      }
    },
  );
  test('debug uses original submission, works across restart and stores filtered prints', () async {
    final root = await Directory.systemTemp.createTemp('film-roll-');
    addTearDown(() => root.delete(recursive: true));
    final start = DateTime.utc(2026, 11, 23, 20);
    var now = start;
    Future<LocalLab> open(bool quick) =>
        LocalLab.open(root, quickDevelopment: quick, clock: Clock(() => now));
    var lab = await open(false);
    addTearDown(() => lab.close());
    final id = (await lab.startRoll()).id;
    final input = img.encodePng(
      img.Image(width: 2, height: 1)..setPixelRgb(0, 0, 178, 103, 50),
    );
    for (final film in Film.standard) {
      await lab.capture(id, 'frame-${film.name}', input, look: FilmLook(film));
    }
    await lab.submit(id);
    expect(
      (await lab.roll(id)).readyAtUtc,
      start.add(const Duration(hours: 48)),
    );
    await lab.close();
    now = start.add(const Duration(seconds: 119));
    lab = await open(true);
    final roll = await lab.roll(id);
    expect(roll.readyAtUtc, start.add(const Duration(minutes: 2)));
    await expectLater(lab.claim(id), throwsStateError);
    await lab.close();
    now = start.add(const Duration(minutes: 2));
    lab = await open(true);
    expect((await lab.roll(id)).state, RollState.ready);
    await lab.claim(id);
    await lab.openEnvelope(id);
    final colors = <int>{};
    for (final print in await lab.prints(id)) {
      final pixel = img
          .decodePng(await lab.readPrint(print.id))!
          .getPixel(0, 0);
      colors.add(
        (pixel.r.toInt() << 16) | (pixel.g.toInt() << 8) | pixel.b.toInt(),
      );
      switch (Film.standard[print.ordinal - 1]) {
        case Film.bangkok:
          fail('Whole-roll stock cannot appear in the per-frame selector');
        case Film.sunset:
          expect(pixel.r, greaterThan(200));
        case Film.nightlife:
          expect(pixel.b, greaterThan(50));
        case Film.mono:
          expect(pixel.r, pixel.g);
          expect(pixel.g, pixel.b);
        case Film.natural:
          expect(pixel.r, 178);
        case Film.honey:
          expect(pixel.r, greaterThan(178));
        case Film.coast:
          expect(pixel.r, lessThan(178));
      }
    }
    expect(colors, hasLength(Film.standard.length));
    final next = (await lab.startRoll()).id;
    await lab.capture(next, 'new-frame', input);
    await lab.submit(next);
    expect(
      (await lab.roll(next)).readyAtUtc,
      now.add(const Duration(minutes: 2)),
    );
    await lab.close();
    lab = await open(false);
    expect((await lab.roll(id)).visible, isTrue);
    expect(
      (await lab.roll(next)).readyAtUtc,
      now.add(const Duration(hours: 48)),
    );
    now = now.add(const Duration(minutes: 3));
    await expectLater(lab.claim(next), throwsStateError);
  });
}
