import 'dart:io';
import 'dart:typed_data';

import 'package:after_the_click/after_the_click.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as image;

// A different pixel per frame makes a count-preserving mix-up observable.
Uint8List _picture(int ordinal) {
  final pixel = image.Image(width: 1, height: 1);
  pixel.setPixelRgb(0, 0, ordinal, 85, 160);
  return image.encodePng(pixel);
}

void main() {
  late Directory root;
  late DateTime now;
  late LocalLab lab;
  late int sequence;

  String operation() => (++sequence).toRadixString(16).padLeft(32, '0');
  Future<LocalLab> connect() =>
      LocalLab.open(root, clock: Clock(() => now), startingFilm: 10);

  setUp(() async {
    sequence = 0;
    now = DateTime.utc(2026, 1, 31, 10);
    root = await Directory.systemTemp.createTemp('local-lab-');
    addTearDown(() => root.delete(recursive: true));
    lab = await connect();
    addTearDown(() => lab.close());
  });

  Future<void> restart() async {
    await lab.close();
    lab = await connect();
  }

  Future<String> shoot(int count) async {
    final roll = await lab.startRoll();
    for (var i = 1; i <= count; i++) {
      await lab.capture(roll.id, operation(), _picture(i));
    }
    return roll.id;
  }

  Future<void> develop(String id) async {
    await lab.submit(id);
    now = now.add(const Duration(hours: 48));
    expect((await lab.roll(id)).state, RollState.ready);
    await lab.claim(id);
    await lab.openEnvelope(id);
  }

  Future<void> verifyPrints(String id, int count) async {
    final prints = await lab.prints(id);
    expect(prints.map((p) => p.id).toSet(), hasLength(count));
    expect(prints.map((p) => p.ordinal), [for (var i = 1; i <= count; i++) i]);
    for (final print in prints) {
      final bytes = await lab.readPrint(print.id);
      expect(image.decodePng(bytes)!.getPixel(0, 0).r, print.ordinal);
    }
  }

  test('A02: resume at 3/12, race two requests for the last frame', () async {
    final id = await shoot(3);
    now = now.add(const Duration(days: 1));
    await restart();
    expect((await lab.rolls()).single.id, id);
    expect((await lab.roll(id)).count, 3);
    await expectLater(lab.startRoll(), throwsStateError);
    await expectLater(lab.prints(id), throwsStateError);

    for (var i = 4; i <= 11; i++) {
      await lab.capture(id, operation(), _picture(i));
    }
    Future<bool> tryLastFrame() async {
      try {
        await lab.capture(id, operation(), _picture(12));
        return true;
      } on StateError {
        return false;
      }
    }

    final results = await Future.wait([tryLastFrame(), tryLastFrame()]);
    expect(results, unorderedEquals([true, false]));
    await restart();
    final full = await lab.roll(id);
    expect(full.state, RollState.full);
    expect(full.count, 12);
    await expectLater(lab.prints(id), throwsStateError);
    await expectLater(lab.startRoll(), throwsStateError);
    await develop(id);
    await verifyPrints(id, 12);
  });

  test(
    'A03: rejecting an empty roll leaves it available for capture',
    () async {
      final id = await shoot(0);
      await expectLater(lab.submit(id), throwsStateError);
      expect((await lab.roll(id)).submittedAtUtc, isNull);
      final key = operation();
      await lab.capture(id, key, _picture(1));
      await restart();
      await lab.capture(id, key, _picture(1));
      expect((await lab.roll(id)).count, 1);
      await develop(id);
      await verifyPrints(id, 1);
    },
  );

  for (final count in [1, 11, 12]) {
    test('A03: double confirmation seals exactly $count exposures', () async {
      final id = await shoot(count);
      final sent = now;
      await Future.wait([lab.submit(id), lab.submit(id)]);
      now = now.add(const Duration(seconds: 1));
      await restart();
      await lab.submit(id);
      final waiting = await lab.roll(id);
      expect(waiting.submittedAtUtc, sent);
      expect(waiting.readyAtUtc, sent.add(const Duration(hours: 48)));
      await expectLater(
        lab.capture(id, operation(), _picture(1)),
        throwsStateError,
      );
      final next = await lab.startRoll();
      expect(next.id, isNot(id));
      now = waiting.readyAtUtc!;
      expect((await lab.roll(id)).state, RollState.ready);
      await lab.claim(id);
      await lab.openEnvelope(id);
      await verifyPrints(id, count);
      expect((await lab.roll(next.id)).count, 0);
    });
  }

  test(
    'A04: one second early, exact UTC boundary and rollback after ready',
    () async {
      final id = await shoot(3);
      now = DateTime.parse('2026-02-01T17:00:00+07:00').toLocal();
      await lab.submit(id);
      await restart();
      final due = (await lab.roll(id)).readyAtUtc!;
      expect(due.isUtc, isTrue);
      expect(due, DateTime.utc(2026, 2, 3, 10));

      now = DateTime.parse('2026-02-03T04:59:59-05:00');
      expect((await lab.roll(id)).state, RollState.developing);
      await expectLater(lab.claim(id), throwsStateError);
      await expectLater(lab.openEnvelope(id), throwsStateError);
      await expectLater(lab.prints(id), throwsStateError);
      now = due;
      expect((await lab.roll(id)).state, RollState.ready);
      await expectLater(lab.openEnvelope(id), throwsStateError);
      await expectLater(lab.prints(id), throwsStateError);

      now = due.subtract(const Duration(days: 1));
      await restart();
      expect((await lab.roll(id)).state, RollState.ready);
      await Future.wait([lab.claim(id), lab.claim(id)]);
      expect((await lab.roll(id)).state, RollState.sealed);
      await expectLater(lab.prints(id), throwsStateError);
      expect(await lab.canReprint(id), isFalse);
      await expectLater(lab.reprint(id, 1, operation()), throwsStateError);
      await expectLater(lab.discardNegative(id), throwsStateError);
      await Future.wait([lab.openEnvelope(id), lab.openEnvelope(id)]);
      await verifyPrints(id, 3);
      final firstIds = (await lab.prints(id)).map((p) => p.id).toList();
      now = due.add(const Duration(days: 7));
      await restart();
      await lab.claim(id);
      await lab.openEnvelope(id);
      expect((await lab.prints(id)).map((p) => p.id), firstIds);
    },
  );

  test(
    'A06: the eleventh envelope waits until one negative is discarded',
    () async {
      final rolls = <String>[];
      for (var i = 0; i < 11; i++) {
        if (i == 10) await lab.purchase(Product.film);
        final id = await shoot(1);
        await lab.submit(id);
        rolls.add(id);
      }
      now = now.add(const Duration(hours: 48));
      for (final id in rolls.take(10)) {
        expect((await lab.roll(id)).state, RollState.ready);
        await lab.claim(id);
        await lab.claim(id);
      }
      final waiting = rolls.last;
      final deadline = (await lab.roll(waiting)).readyAtUtc;
      await expectLater(lab.claim(waiting), throwsStateError);
      await lab.openEnvelope(rolls.first);
      final first = (await lab.prints(rolls.first)).single;
      await lab.discardPrint(first.id);
      await expectLater(lab.claim(waiting), throwsStateError);

      now = now.add(const Duration(days: 90));
      await restart();
      await lab.discardNegative(rolls.first);
      final unclaimed = await lab.roll(waiting);
      expect(unclaimed.readyAtUtc, deadline);
      expect(unclaimed.state, RollState.ready);
      await lab.claim(waiting);
      await lab.openEnvelope(waiting);
      await verifyPrints(waiting, 1);
      expect((await lab.roll(rolls[1])).state, RollState.sealed);
    },
  );

  test(
    'A06: a full album keeps the other print and its note in the envelope',
    () async {
      final id = await shoot(2);
      await develop(id);
      final pair = await lab.prints(id);
      final album = await lab.createAlbum('ทดลอง', capacity: 1);
      await lab.writeNote(pair.last.id, 'วันฟ้าใส');
      await lab.move(pair.first.id, album);
      await expectLater(lab.move(pair.last.id, album), throwsStateError);
      await restart();
      final saved = await lab.prints(id);
      expect(saved.first.albumId, album);
      expect(saved.last.albumId, isNull);
      expect(saved.last.note, 'วันฟ้าใส');
      expect(await lab.canReprint(id), isTrue);
      await lab.move(pair.first.id, null);
      await lab.move(pair.last.id, album);
      expect((await lab.prints(id)).last.albumId, album);
    },
  );

  test('A07: print IDs, notes, album membership and reprint rights are independent', () async {
    final id = await shoot(2);
    await develop(id);
    final original = (await lab.prints(id)).first;
    final bytes = await lab.readPrint(original.id);
    await lab.writeNote(original.id, 'วันฟ้าใส');
    await restart();
    final key = operation();
    await lab.reprint(id, 1, key);
    await lab.reprint(id, 1, key);
    final three = await lab.prints(id);
    expect(three, hasLength(3));
    expect(three.singleWhere((p) => p.id == original.id).note, 'วันฟ้าใส');
    final copy = three.singleWhere(
      (p) => p.ordinal == 1 && p.id != original.id,
    );
    expect(copy.note, isEmpty);
    expect(await lab.readPrint(copy.id), orderedEquals(bytes));
    await lab.discardPrint(copy.id);
    await restart();
    await lab.reprint(id, 1, key);
    await expectLater(lab.readPrint(copy.id), throwsStateError);
    await verifyPrints(id, 2);

    await lab.reprint(id, 1, operation());
    await lab.discardPrint(original.id);
    await expectLater(lab.readPrint(original.id), throwsStateError);
    expect(await lab.canReprint(id), isTrue);
    final survivor = (await lab.prints(id)).singleWhere((p) => p.ordinal == 1);
    expect(survivor.note, isEmpty);
    expect(await lab.readPrint(survivor.id), orderedEquals(bytes));

    final album = await lab.createAlbum('ทดลอง');
    await lab.move(survivor.id, album);
    await lab.writeNote(survivor.id, 'ฟ้าหลังฝน');
    await lab.discardNegative(id);
    await restart();
    await lab.openEnvelope(id);
    expect(await lab.canReprint(id), isFalse);
    for (final ordinal in [1, 2]) {
      await expectLater(
        lab.reprint(id, ordinal, operation()),
        throwsStateError,
      );
    }
    final remaining = await lab.prints(id);
    expect(remaining, hasLength(2));
    final kept = remaining.singleWhere((p) => p.id == survivor.id);
    expect(kept.albumId, album);
    expect(kept.note, 'ฟ้าหลังฝน');
    expect(await lab.readPrint(kept.id), orderedEquals(bytes));
    expect((await lab.roll(id)).count, 2);
  });
  test(
    'A07: the last print can be reprinted, never silently restored',
    () async {
      final id = await shoot(1);
      await develop(id);
      final first = (await lab.prints(id)).single;
      final bytes = await lab.readPrint(first.id);
      await lab.writeNote(first.id, 'ลมทะเล');
      await lab.discardPrint(first.id);
      await restart();
      await lab.openEnvelope(id);
      expect(await lab.prints(id), isEmpty);
      expect(await lab.canReprint(id), isTrue);
      await lab.reprint(id, 1, operation());
      final replacement = (await lab.prints(id)).single;
      expect(replacement.id, isNot(first.id));
      expect(replacement.note, isEmpty);
      expect(await lab.readPrint(replacement.id), orderedEquals(bytes));
      await lab.discardNegative(id);
      await lab.discardPrint(replacement.id);
      await restart();
      await lab.openEnvelope(id);
      expect(await lab.prints(id), isEmpty);
      expect(await lab.canReprint(id), isFalse);
      await expectLater(lab.reprint(id, 1, operation()), throwsStateError);
    },
  );
}
