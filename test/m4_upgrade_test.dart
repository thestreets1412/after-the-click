// Storage-level A12 regression. Actual binary replacement is checked on-device.
import 'dart:io';

import 'package:after_the_click/after_the_click.dart';
import 'package:after_the_click/src/reminders.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

import '../tool/m4_fixture.dart'
    show albumTitle, fixtureTime, printNote, seedM4;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'A05/A12 mixed store survives reopen and stale notification retries',
    () async {
      final root = await Directory.systemTemp.createTemp('m4-continuity-');
      addTearDown(() => root.delete(recursive: true));
      await seedM4(root, fixtureTime);
      var now = fixtureTime;
      Future<LocalLab> open() => LocalLab.open(root, clock: Clock(() => now));
      var lab = await open();
      addTearDown(() => lab.close());
      final before = await lab.rolls();
      expect(before.map((r) => r.state), [
        RollState.opened,
        RollState.opened,
        RollState.sealed,
        RollState.ready,
        RollState.developing,
        RollState.shooting,
      ]);
      expect(before.map((r) => r.count), [2, 1, 1, 1, 1, 3]);
      final [kept, discarded, sealed, ready, pending, active] = before
          .map((r) => r.id)
          .toList();
      final deadline = fixtureTime.add(const Duration(hours: 47, minutes: 30));
      final album = (await lab.albums()).single;
      expect((album.title, album.count, album.capacity), (albumTitle, 2, 2));
      final originals = await lab.albumPrints(album.id);
      expect(originals.map((p) => p.rollId), [kept, discarded]);
      expect(originals.map((p) => p.print.note), everyElement(printNote));
      final keptPrints = await lab.prints(kept);
      expect(keptPrints.map((p) => p.ordinal), [1, 1, 2]);
      expect(keptPrints[1].note, isEmpty);

      final channel = const MethodChannel('after_the_click/reminders');
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      final schedules = <Object?>[];
      messenger.setMockMethodCallHandler(channel, (call) async {
        if (call.method == 'initialRoll') return discarded;
        if (call.method == 'sync') schedules.add(call.arguments);
        return null;
      });
      final reminders = Reminders();
      addTearDown(() {
        reminders.dispose();
        messenger.setMockMethodCallHandler(channel, null);
      });
      for (var pass = 0; pass < 2; pass++) {
        await lab.close();
        now = now.add(const Duration(hours: 1));
        lab = await open();
        final id = (await reminders.initialRoll())!;
        expect((await lab.roll(id)).state, RollState.opened);
        await lab.claim(id);
        await lab.openEnvelope(id);
        await lab.reprint(kept, 1, 'copy-1');
        await lab.submit(pending);
        final rolls = await lab.rolls();
        await reminders.sync(rolls);
        expect(schedules.last, {
          pending: (deadline.microsecondsSinceEpoch + 999) ~/ 1000,
        });
        expect(
          rolls.map(
            (r) => (r.id, r.state, r.count, r.submittedAtUtc, r.readyAtUtc),
          ),
          before.map(
            (r) => (r.id, r.state, r.count, r.submittedAtUtc, r.readyAtUtc),
          ),
        );
        expect(await lab.negativeRolls(), {kept, sealed});
        expect(await lab.canReprint(kept), isTrue);
        expect(await lab.canReprint(discarded), isFalse);
        await expectLater(
          lab.reprint(discarded, 1, 'blocked'),
          throwsStateError,
        );
        for (final hidden in [sealed, ready, pending, active]) {
          await expectLater(lab.prints(hidden), throwsStateError);
          expect(await lab.canReprint(hidden), isFalse);
        }
        expect(await lab.albums(), [album]);
        expect(await lab.albumPrints(album.id), originals);
        expect(await lab.prints(kept), keptPrints);
        for (final entry in originals) {
          final data = await lab.readPrint(entry.print.id);
          expect(
            img.decodePng(data)!.getPixel(0, 0).r,
            entry.rollId == kept ? 1 : 3,
          );
        }
      }
      now = deadline.subtract(const Duration(microseconds: 1));
      await expectLater(lab.claim(pending), throwsStateError);
      now = deadline;
      await lab.close();
      lab = await open();
      expect((await lab.roll(pending)).state, RollState.ready);
      await reminders.sync(await lab.rolls());
      expect(schedules.last, isEmpty);
      await lab.claim(pending);
      await lab.openEnvelope(pending);
      await lab.openEnvelope(pending);
      expect(await lab.prints(pending), hasLength(1));
      expect((await lab.roll(active)).count, 3);
    },
  );
}
