import 'dart:io';

import 'package:after_the_click/after_the_click.dart';
import 'package:after_the_click/src/files.dart';
import 'package:after_the_click/src/first_exposure.dart';
import 'package:after_the_click/src/film.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

void main() {
  final png = img.encodePng(
    img.Image(width: 240, height: 160)..clear(img.ColorRgb8(35, 55, 80)),
  );
  test('Three stable edge exposures preserve the centre and leave preview look alone', () {
    const look = FilmLook();
    final original = AssetFiles.normalize(png, look);
    final hashes = <String>{};
    for (final style in FirstExposure.values) {
      final bytes = AssetFiles.normalize(png, look, style.index);
      hashes.add(AssetFiles.digest(bytes));
      expect(bytes, AssetFiles.normalize(png, look, style.index));
      final photo = img.decodePng(bytes)!;
      expect(photo.any((p) => p.r > 170), isTrue);
      expect(photo.any((p) => p.x > 82 && p.x < 158 && p.r != 35), isFalse);
      expect(photo.every((p) => p.a == 255), isTrue);
    }
    expect(hashes, hasLength(3));
    expect(AssetFiles.normalize(png, look), original);
    expect(hashes, isNot(contains(AssetFiles.digest(original))));
  });
  test('Only first frame per roll is exposed, hidden until opening and stable on retry and reprint', () async {
    final root = await Directory.systemTemp.createTemp('first-exposure-');
    var now = DateTime.utc(2026);
    Future<LocalLab> open() => LocalLab.open(root, clock: Clock(() => now));
    var lab = await open();
    addTearDown(() async {
      await lab.close();
      await root.delete(recursive: true);
    });
    for (final i in [1, 2]) {
      final id = (await lab.startRoll()).id;
      await lab.capture(id, 'first-$i', png);
      await lab.close();
      lab = await open();
      await lab.capture(id, 'first-$i', png);
      await lab.capture(id, 'next-$i', png);
      expect((await lab.roll(id)).count, 2);
      await lab.submit(id);
      await expectLater(lab.prints(id), throwsStateError);
      now = now.add(Roll.developmentTime);
      await lab.claim(id);
      await expectLater(lab.negativeFrame(id, 1), throwsStateError);
      await lab.openEnvelope(id);
      final prints = await lab.prints(id);
      final first = await lab.readPrint(prints.first.id);
      final normal = AssetFiles.normalize(png);
      expect(first, isNot(equals(normal)));
      expect(await lab.readPrint(prints.last.id), normal);
      expect(await lab.negativeFrame(id, 1), first);
      await lab.reprint(id, 1, 'copy-$i');
      final copy = (await lab.prints(id)).where((p) => p.ordinal == 1).last;
      expect(await lab.readPrint(copy.id), first);
    }
  });
}
