import 'dart:io';

import 'package:after_the_click/after_the_click.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:sqlite3/sqlite3.dart';

void main() {
  for (final version in [4, 5, 6]) {
    test(
      'Database v$version retains rolls and albums on upgrade to M11',
      () async {
        final root = await Directory.systemTemp.createTemp('m7-db-');
        addTearDown(() => root.delete(recursive: true));
        final old = await LocalLab.open(root);
        final album = await old.createAlbum('Home');
        await old.setAlbumExcluded(album, true);
        final roll = await old.startRoll();
        await old.close();
        final db = sqlite3.open('${root.path}/lab.sqlite');
        db.execute(
          'DROP TABLE camera_cabinet; DROP TABLE bangkok_rolls; DROP TABLE bangkok_covers;',
        );
        if (version < 6) {
          db.execute('DROP TABLE book_slots; DROP TABLE book_pages;');
        }
        if (version == 4) {
          db.execute(
            'ALTER TABLE rolls DROP COLUMN open_at_us; ALTER TABLE rolls DROP COLUMN letter; ALTER TABLE albums DROP COLUMN memory_excluded;',
          );
        }
        db.userVersion = version;
        db.close();
        final lab = await LocalLab.open(root);
        addTearDown(lab.close);
        expect((await lab.roll(roll.id)).openAtUtc, isNull);
        expect((await lab.albums()).single.id, album);
        expect(await lab.excludedAlbums(), version == 4 ? isEmpty : {album});
        expect(await lab.bookPages(album), isEmpty);
        expect((await lab.collection()).unlocked, isFalse);
        expect((await lab.roll(roll.id)).bangkok, isFalse);
      },
    );
  }

  test('Scheduled photos and letter stay private through restart and encrypted restore', () async {
    final root = await Directory.systemTemp.createTemp('m8-schedule-');
    var now = DateTime.utc(2026, 1, 1);
    final clock = Clock(() => now);
    final due = DateTime.parse('2026-02-01T08:00:00+07:00');
    final original = Directory('${root.path}/device');
    var lab = await LocalLab.open(
      original,
      clock: clock,
      quickDevelopment: true,
    );
    addTearDown(() async {
      await lab.close();
      await root.delete(recursive: true);
    });
    final id = (await lab.startRoll()).id;
    final album = await lab.createAlbum('Home');
    await lab.setAlbumExcluded(album, true);
    await lab.capture(
      id,
      'frame',
      img.encodePng(img.Image(width: 4, height: 4)),
    );
    await expectLater(lab.submit(id, openAtUtc: now), throwsArgumentError);
    await lab.submit(id, openAtUtc: due, letter: 'ถึงตัวฉัน');
    await lab.submit(id);
    now = now.add(const Duration(days: 3));
    await lab.close();
    lab = await LocalLab.open(original, clock: clock, quickDevelopment: true);
    Future<void> checkHidden() async {
      final roll = await lab.roll(id);
      expect(roll.readyAtUtc, DateTime.utc(2026, 2, 1, 1));
      expect(roll.state, RollState.developing);
      expect(roll.letter, isEmpty);
      expect(await lab.excludedAlbums(), {album});
      expect(await lab.negativeRolls(), isEmpty);
      await expectLater(lab.claim(id), throwsStateError);
      await expectLater(lab.openEnvelope(id), throwsStateError);
      await expectLater(lab.prints(id), throwsStateError);
      await expectLater(lab.negativeFrame(id, 1), throwsStateError);
      await expectLater(lab.reprint(id, 1, 'copy'), throwsStateError);
    }

    await checkHidden();
    final backup = File('${root.path}/m8.atc');
    await lab.createBackup(backup, 'future envelope backup');
    await lab.close();
    lab = await LocalLab.open(Directory('${root.path}/new'), clock: clock);
    await lab.restoreBackup(backup, 'future envelope backup');
    now = due.subtract(const Duration(microseconds: 1));
    await checkHidden();
    now = due;
    await lab.claim(id);
    expect((await lab.roll(id)).letter, isEmpty);
    await expectLater(lab.negativeFrame(id, 1), throwsStateError);
    await lab.openEnvelope(id);
    expect((await lab.roll(id)).letter, 'ถึงตัวฉัน');
    expect(await lab.prints(id), hasLength(1));
  });

  test('An early date cannot shorten development', () {
    final t = DateTime.utc(2026);
    final r = Roll(
      id: 'r',
      state: RollState.developing,
      count: 1,
      submittedAtUtc: t,
      readyAtUtc: t.add(Roll.developmentTime),
      openAtUtc: t.add(const Duration(hours: 1)),
    );
    expect(r.readyAtUtc, t.add(Roll.developmentTime));
  });
}
