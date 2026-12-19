import 'dart:io';
import 'dart:typed_data';

import 'package:after_the_click/src/bluetooth_link.dart';
import 'package:after_the_click/src/lab.dart';
import 'package:after_the_click/src/post_office.dart';
import 'package:after_the_click/src/print_back.dart';
import 'package:clock/clock.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

enum _Cut { beforeOffer, accepted, thirdReply }

class _Cable implements TransferTransport {
  _Cable(this.receiver, this.cut);

  final PrintReceiver receiver;
  final _Cut? cut;
  int requests = 0;

  @override
  Future<void> close() async {}

  @override
  Future<Uint8List> request(
    Uint8List packet,
    void Function(double) progress,
  ) async {
    // Simulate lost packets without modifying the production protocol.
    requests++;
    if (requests == 2 && cut == _Cut.beforeOffer ||
        requests == 3 && cut == _Cut.accepted) {
      throw const SocketException('Disconnected');
    }
    final reply = await receiver.handle(packet);
    if (requests == 3 && cut == _Cut.thirdReply) {
      throw const SocketException('Reply lost');
    }
    return reply;
  }
}

void main() {
  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);
  tearDownAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = false);

  late Directory root;
  late LocalLab sender, receiver;
  late String item, album, design;
  late DateTime now;
  late int space;
  const password = 'transfer test archive';
  const note = 'แล้วพบกันอีกนะ';

  Future<void> open() async {
    final clock = Clock(() => now);
    sender = await LocalLab.open(Directory('${root.path}/a'), clock: clock);
    receiver = await LocalLab.open(
      Directory('${root.path}/b'),
      clock: clock,
      availableBytes: () async => space,
    );
  }

  Future<void> close() async {
    await sender.close();
    await receiver.close();
  }

  setUp(() async {
    root = await Directory.systemTemp.createTemp('atc-gift-');
    now = DateTime.utc(2026, 1, 1);
    space = 1 << 30;
    await open();
    final id = (await sender.startRoll()).id;
    for (final frame in [1, 2]) {
      final image = img.Image(width: 5, height: 4)
        ..setPixelRgb(0, 0, frame * 100, 10, 20);
      await sender.capture(id, 'frame-$frame', img.encodePng(image));
    }
    await sender.submit(id);
    now = now.add(const Duration(days: 2));
    await sender.claim(id);
    await sender.openEnvelope(id);
    final prints = await sender.prints(id);
    item = prints.last.id;
    album = await sender.createAlbum('Travel');
    for (final p in prints) {
      await sender.move(p.id, album);
    }
    design =
        (BackDesign()
              ..font = 'Charm'
              ..italic = true
              ..strokes.add([0xff29343a, 3, 1, 12, 7, 25]))
            .encode();
    await sender.saveBack(item, note, design);
  });
  tearDown(() async {
    await close();
    await root.delete(recursive: true);
  });

  void report(String message, double? progress) {}
  Future<bool> agree(String peer, String code) async => true;
  Future<void> send({_Cut? cut, Delivery? resume, bool accept = true}) async {
    final rx = PrintReceiver(receiver, (peer, code) async => accept, report);
    await PrintSender(
      sender,
      _Cable(rx, cut),
      agree,
      report,
    ).send(item: resume == null ? item : null, resume: resume);
  }

  test('M9 insufficient receiver storage never retires a print or unlocks a pending move', () async {
    space = 0;
    await send();
    expect(await sender.readPrint(item), isNotEmpty);
    expect(await sender.pendingTransfers(), isEmpty);
    expect(await receiver.pendingTransfers(), isEmpty);
    space = 1 << 30;
    await expectLater(
      send(cut: _Cut.accepted),
      throwsA(isA<SocketException>()),
    );
    final pending = (await sender.pendingTransfers()).single;
    space = 0;
    await send(resume: pending);
    expect((await sender.pendingTransfers()).single, pending);
    await expectLater(sender.readPrint(item), throwsStateError);
    space = 1 << 30;
    await send(resume: pending);
    expect(await sender.pendingTransfers(), isEmpty);
    expect(await receiver.albumPrints('gift-inbox'), hasLength(1));
  });

  test(
    'M9 paused handoffs block new gifts but settle existing transfers',
    () async {
      Future<void> paused({Delivery? pending}) {
        final rx = PrintReceiver(receiver, agree, report, pauseNew: true);
        return PrintSender(
          sender,
          _Cable(rx, null),
          agree,
          report,
          pauseNew: true,
        ).send(item: pending == null ? item : null, resume: pending);
      }

      await expectLater(paused(), throwsStateError);
      expect(await sender.readPrint(item), isNotEmpty);
      // No data saved yet. A durable decline safely unlocks this print.
      await expectLater(
        send(cut: _Cut.accepted),
        throwsA(isA<SocketException>()),
      );
      await paused(pending: (await sender.pendingTransfers()).single);
      expect(await sender.pendingTransfers(), isEmpty);
      expect(await sender.readPrint(item), isNotEmpty);
      // Data saved before the pause. Settle the old receipt without resending.
      await expectLater(
        send(cut: _Cut.thirdReply),
        throwsA(isA<SocketException>()),
      );
      await paused(pending: (await sender.pendingTransfers()).single);
      expect(await receiver.albumPrints('gift-inbox'), hasLength(1));
      expect(await sender.pendingTransfers(), isEmpty);
      expect(await receiver.pendingTransfers(), isEmpty);
      await expectLater(sender.readPrint(item), throwsStateError);
    },
  );

  Future<String> verifyGift(LocalLab lab) async {
    final gift = (await lab.albumPrints('gift-inbox')).single;
    expect(gift.print.note, note);
    expect(await lab.printDesign(gift.print.id), design);
    expect(await lab.canReprint(gift.rollId), isFalse);
    expect(
      img.decodePng(await lab.readPrint(gift.print.id))!.getPixel(0, 0).r,
      200,
    );
    return gift.print.id;
  }

  test(
    'M9 known friends compare the same gift and can decline a new offer',
    () async {
      String? reference;
      String? code;
      int offers = 0;
      Future<void> offer({required bool accept}) async {
        final rx = PrintReceiver(
          receiver,
          agree,
          report,
          onOffer: (peer, pin, info) async {
            offers++;
            expect(pin, code);
            expect(info.reference, reference);
            expect(info.ordinal, 2);
            expect(info.hasInk, isTrue);
            expect(info.hasNote, isTrue);
            if (offers == 1) {
              await receiver.rememberFriend(peer, 'Alice');
            } else {
              expect(await receiver.friendName(peer), 'Alice');
            }
            return accept;
          },
        );
        final tx = PrintSender(
          sender,
          _Cable(rx, null),
          agree,
          report,
          onOffer: (peer, pin, info) async {
            code = pin;
            reference = info.reference;
            expect(reference, isNotEmpty);
            if (offers == 0) {
              await sender.rememberFriend(peer, 'Bob');
            } else {
              expect(await sender.friendName(peer), 'Bob');
            }
            return true;
          },
        );
        await tx.send(item: item);
      }

      await offer(accept: false);
      await close();
      await open();
      await offer(accept: false);
      expect(offers, 2);
      expect(await receiver.albums(), isEmpty);
      expect(await sender.pendingTransfers(), isEmpty);
      expect(await sender.albumPrints(album), hasLength(2));
      await offer(accept: true);
      expect(offers, 3);
      expect((await sender.albumPrints(album)).single.print.ordinal, 1);
      final gift = await verifyGift(receiver);
      await expectLater(send(), throwsStateError);
      expect(await verifyGift(receiver), gift);
      // Return the same keepsake to the original sender, preserving its back.
      final rx = PrintReceiver(sender, agree, report);
      await PrintSender(
        receiver,
        _Cable(rx, null),
        agree,
        report,
      ).send(item: gift);
      expect(await receiver.albumPrints('gift-inbox'), isEmpty);
      await verifyGift(sender);
    },
  );

  test('M9 interruption before consent and refusal after reconnect release the original', () async {
    await expectLater(
      send(cut: _Cut.beforeOffer),
      throwsA(isA<SocketException>()),
    );
    expect(await sender.pendingTransfers(), isEmpty);
    expect(await sender.albumPrints(album), hasLength(2));
    await expectLater(
      send(cut: _Cut.accepted),
      throwsA(isA<SocketException>()),
    );
    await close();
    await open();
    final pending = (await sender.pendingTransfers()).single;
    expect(await receiver.pendingTransfers(), isEmpty);
    await send(resume: pending, accept: false);
    expect(await sender.pendingTransfers(), isEmpty);
    expect(await sender.printDesign(item), design);
    expect(await sender.albumPrints(album), hasLength(2));
    expect(await receiver.albums(), isEmpty);
  });

  test('M9 a different friend cannot take over a pending gift', () async {
    await expectLater(
      send(cut: _Cut.thirdReply),
      throwsA(isA<SocketException>()),
    );
    await close();
    await open();
    final pending = (await sender.pendingTransfers()).single;
    final other = await LocalLab.open(Directory('${root.path}/other'));
    try {
      final link = _Cable(PrintReceiver(other, agree, report), null);
      await expectLater(
        PrintSender(sender, link, agree, report).send(resume: pending),
        throwsStateError,
      );
      expect(link.requests, 1);
      expect(await other.pendingTransfers(), isEmpty);
      expect(await other.albums(), isEmpty);
      expect((await sender.pendingTransfers()).single, pending);
      await expectLater(sender.readPrint(item), throwsStateError);
    } finally {
      await other.close();
    }
    await send(resume: pending);
    await verifyGift(receiver);
    expect(await sender.pendingTransfers(), isEmpty);
  });

  test('M9 restore cannot interrupt a held gift or undo a released gift after receipt loss', () async {
    final before = File('${root.path}/before.atc');
    final empty = File('${root.path}/empty.atc');
    await sender.createBackup(before, password);
    await receiver.createBackup(empty, password);
    final conflict = throwsA(isA<TransferConflict>());
    await expectLater(
      send(cut: _Cut.thirdReply),
      throwsA(isA<SocketException>()),
    );
    await expectLater(sender.restoreBackup(before, password), conflict);
    await expectLater(receiver.restoreBackup(empty, password), conflict);
    await close();
    await open();
    final pending = (await sender.pendingTransfers()).single;
    // A resumed held parcel skips the data request, so the third request releases it.
    await expectLater(
      send(resume: pending, cut: _Cut.thirdReply),
      throwsA(isA<SocketException>()),
    );
    final id = await verifyGift(receiver);
    await expectLater(receiver.restoreBackup(empty, password), conflict);
    await close();
    await open();
    await send(resume: (await sender.pendingTransfers()).single);
    expect(await verifyGift(receiver), id);
    expect(await sender.pendingTransfers(), isEmpty);
    expect(await receiver.pendingTransfers(), isEmpty);
    await expectLater(sender.restoreBackup(before, password), conflict);
    expect((await sender.albumPrints(album)).single.print.ordinal, 1);
    final current = File('${root.path}/current.atc');
    await receiver.createBackup(current, password);
    await receiver.restoreBackup(current, password);
    expect(await verifyGift(receiver), id);
    // A migrated library carries the print history but no pairing receipts.
    final migrated = await LocalLab.open(Directory('${root.path}/migrated'));
    try {
      await migrated.restoreBackup(current, password);
      final destination = await migrated.createAlbum('Moved');
      await migrated.move(id, destination);
      await expectLater(migrated.restoreBackup(empty, password), conflict);
      expect((await migrated.albumPrints(destination)).single.print.id, id);
      expect(await migrated.printDesign(id), design);
    } finally {
      await migrated.close();
    }
  }, timeout: const Timeout(Duration(minutes: 3)));
}
