import 'dart:io';

import 'package:after_the_click/after_the_click.dart';
import 'package:after_the_click/src/film.dart';
import 'package:after_the_click/src/files.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

void main() {
  late Directory root;
  late LocalLab lab;
  late DateTime now;
  final image = img.encodePng(
    img.Image(width: 4, height: 3)..setPixelRgb(0, 0, 135, 89, 56),
  );
  Future<LocalLab> open(String name) => LocalLab.open(
    Directory('${root.path}/$name'),
    clock: Clock(() => now),
    startingFilm: 1,
  );
  setUp(() async {
    root = await Directory.systemTemp.createTemp('m11-rolls-');
    now = DateTime.utc(2026, 2, 1, 10);
    lab = await open('home');
  });
  tearDown(() async {
    await lab.close();
    await root.delete(recursive: true);
  });

  test(
    'M11 trial is permanent, separate from blank rolls and never retroactive',
    () async {
      final album = await lab.createAlbum('In town');
      expect(Film.standard, hasLength(6));
      expect(Film.standard, isNot(contains(Film.bangkok)));
      await expectLater(lab.selectCollection(pocket90: true), throwsStateError);
      await expectLater(
        lab.selectCollection(nextBangkok: true),
        throwsStateError,
      );
      await expectLater(lab.setBangkokCover(album, true), throwsStateError);
      final free = await lab.startRoll();
      expect(free.bangkok, isFalse);
      await expectLater(
        lab.capture(
          free.id,
          'rejected',
          image,
          look: const FilmLook(Film.bangkok),
        ),
        throwsStateError,
      );
      expect((await lab.roll(free.id)).count, 0);
      final before = await lab.inventory();
      await lab.unlockBangkok();
      expect(await lab.unlockBangkok(), (
        unlocked: true,
        pocket90: false,
        nextBangkok: false,
      ));
      expect(await lab.inventory(), before);
      await lab.selectCollection(pocket90: true, nextBangkok: true);
      await expectLater(lab.startRoll(), throwsStateError);
      expect((await lab.collection()).nextBangkok, isTrue);
      await lab.capture(free.id, 'free', image);
      await lab.submit(free.id);
      await expectLater(lab.startRoll(), throwsStateError);
      expect((await lab.collection()).nextBangkok, isTrue);
      now = now.add(const Duration(days: 1));
      final roll = await lab.startRoll();
      expect(roll.bangkok, isTrue);
      expect((await lab.inventory()).stock, 0);
      expect(await lab.collection(), (
        unlocked: true,
        pocket90: true,
        nextBangkok: false,
      ));
      await lab.capture(roll.id, 'first', image);
      await lab.close();
      lab = await open('home');
      await lab.selectCollection(pocket90: false);
      await lab.capture(
        roll.id,
        'second',
        image,
        look: const FilmLook(Film.mono),
      );
      await lab.submit(roll.id);
      now = now.add(Roll.developmentTime);
      for (final r in [free, roll]) {
        await lab.claim(r.id);
        await lab.openEnvelope(r.id);
        expect((await lab.roll(r.id)).bangkok, r.bangkok);
        final prints = await lab.prints(r.id);
        expect(prints, hasLength(r.bangkok ? 2 : 1));
        for (final p in prints) {
          final decoded = img.decodePng(await lab.readPrint(p.id))!;
          final original = img.decodePng(
            AssetFiles.normalize(
              image,
              FilmLook(r.bangkok ? Film.bangkok : Film.natural),
            ),
          )!;
          expect(decoded.getBytes(), original.getBytes());
        }
      }
      expect((await lab.startRoll()).bangkok, isFalse);
      expect((await lab.collection()).unlocked, isTrue);
    },
  );

  test('M11 restore keeps roll, camera and covers, older snapshots cannot revoke unlock', () async {
    const password = 'cabinet storage test';
    final old = File('${root.path}/old.atc');
    final backup = File('${root.path}/new.atc');
    final album = await lab.createAlbum('River');
    await lab.createBackup(old, password);
    await lab.unlockBangkok();
    await lab.selectCollection(nextBangkok: true, pocket90: true);
    await lab.setBangkokCover(album, true);
    final roll = await lab.startRoll();
    await lab.capture(roll.id, 'trial', image);
    await lab.createBackup(backup, password);
    await lab.close();
    lab = await open('moved');
    await lab.restoreBackup(backup, password);
    expect(await lab.collection(), (
      unlocked: true,
      pocket90: true,
      nextBangkok: false,
    ));
    expect((await lab.roll(roll.id)).bangkok, isTrue);
    expect(await lab.bangkokCovers(), {album});
    await lab.renameAlbum(album, 'คลอง');
    expect(await lab.bangkokCovers(), {album});
    await lab.discardAlbum(album, {});
    expect(await lab.bangkokCovers(), isEmpty);
    await lab.restoreBackup(old, password);
    expect(await lab.collection(), (
      unlocked: true,
      pocket90: false,
      nextBangkok: false,
    ));
    expect(await lab.bangkokCovers(), isEmpty);
  }, timeout: const Timeout(Duration(minutes: 3)));
}
