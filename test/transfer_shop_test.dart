import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;

import 'dart:typed_data';

import 'package:after_the_click/src/bluetooth_link.dart';
import 'package:after_the_click/src/lab.dart';
import 'package:after_the_click/src/post_office.dart';
import 'package:after_the_click/src/print_back.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

class _Link implements TransferTransport {
  _Link(this.receiver, this.drop);
  final PrintReceiver receiver;
  final String drop;
  @override
  Future<void> close() async {}
  @override
  Future<Uint8List> request(
    Uint8List packet,
    void Function(double) progress,
  ) async {
    if (packet.length != 48 && packet.first == 2 && drop == 'before') {
      throw StateError('disconnect');
    }
    final reply = await receiver.handle(packet);
    if (packet.length != 48 &&
        ((packet.first == 2 && drop == 'ack') ||
            (packet.first == 3 && drop == 'final'))) {
      throw StateError('disconnect');
    }
    if (packet.length != 48 && packet.first == 2 && drop == 'tamper') {
      reply.last ^= 1;
    }
    return reply;
  }
}

void main() {
  // The two simulated devices have separate databases and private roots.
  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);
  tearDownAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = false);
  late Directory root;
  late LocalLab a, b;
  late DateTime now;
  late String roll, item, album, design;
  final photo = img.encodePng(
    img.Image(width: 3, height: 2)..setPixelRgb(0, 0, 200, 1, 70),
  );
  Future<void> reopen() async {
    a = await LocalLab.open(
      Directory('${root.path}/one'),
      clock: Clock(() => now),
    );
    b = await LocalLab.open(
      Directory('${root.path}/two'),
      clock: Clock(() => now),
    );
  }

  setUp(() async {
    root = await Directory.systemTemp.createTemp('atc-bt-');
    now = DateTime(2026, 1, 2, 12);
    await reopen();
  });
  tearDown(() async {
    await a.close();
    await b.close();
    await root.delete(recursive: true);
  });
  Future<void> seed() async {
    roll = (await a.startRoll()).id;
    await a.capture(roll, 'first', photo);
    await a.submit(roll);
    now = now.add(const Duration(hours: 48));
    await a.claim(roll);
    await a.openEnvelope(roll);
    item = (await a.prints(roll)).single.id;
    final style = BackDesign()..bold = true;
    style.strokes.add([0xff292621, 3, 4, 5, 6, 7]);
    design = style.encode();
    await a.saveBack(item, 'ของขวัญ', design);
    album = await a.createAlbum('ต้นทาง');
    await a.move(item, album);
  }

  Future<void> send({
    String drop = '',
    bool accept = true,
    Delivery? resume,
  }) async {
    String? code;
    void progress(String _, double? f) {}
    final rx = PrintReceiver(b, (peer, s) async {
      expect(s, code);
      return accept;
    }, progress);
    final tx = PrintSender(a, _Link(rx, drop), (peer, s) async {
      code = s;
      return true;
    }, progress);
    await tx.send(item: item, resume: resume);
  }

  test(
    'stock is spent atomically, daily credit caps, upgrades survive restart',
    () async {
      expect((await a.inventory()).stock, 2);
      final r = await a.startRoll();
      await expectLater(a.startRoll(), throwsStateError);
      expect((await a.inventory()).stock, 1);
      await a.capture(r.id, 'first', photo);
      await a.submit(r.id);
      final r2 = await a.startRoll();
      await a.capture(r2.id, 'second', photo);
      await a.submit(r2.id);
      await expectLater(a.startRoll(), throwsStateError);
      now = DateTime(2026, 1, 3);
      expect((await a.inventory()).stock, 1);
      expect((await a.inventory()).stock, 1);
      now = DateTime(2026, 1, 1);
      expect((await a.inventory()).stock, 1);
      now = DateTime(2026, 1, 23);
      expect((await a.inventory()).stock, 10);
      await expectLater(a.purchase(Product.film), throwsStateError);
      await a.purchase(Product.bag);
      await a.purchase(Product.box);
      await a.purchase(Product.film);
      await a.close();
      await b.close();
      await reopen();
      expect(await a.inventory(), (stock: 11, bag: 15, slots: 15));
      expect(a.boxSize, 15);
    },
  );

  test('decline leaves original untouched', () async {
    await seed();
    await send(accept: false);
    expect((await a.albumPrints(album)).single.print.id, item);
    expect(await a.pendingTransfers(), isEmpty);
    expect(await b.albums(), isEmpty);
  });
  for (final drop in ['', 'before', 'ack', 'tamper', 'final']) {
    test('move only the selected print and resume safely at "$drop"', () async {
      await seed();
      if (drop.isNotEmpty) {
        await expectLater(send(drop: drop), throwsA(anything));
        await a.close();
        await b.close();
        await reopen();
        final pending = (await a.pendingTransfers()).single;
        if (drop != 'final') {
          expect(await b.albums(), isEmpty);
          await expectLater(a.move(item, null), throwsStateError);
          await expectLater(a.discardAlbum(album, {item}), throwsStateError);
          await expectLater(a.discardPrint(item), throwsStateError);
          await expectLater(a.reprint(roll, 1, 'dup'), throwsStateError);
          await expectLater(
            a.acknowledge(pending.id, 'other', pending.digest),
            throwsStateError,
          );
        }
        await send(resume: pending);
      } else {
        await send();
      }
      expect(await a.pendingTransfers(), isEmpty);
      expect(await b.pendingTransfers(), isEmpty);
      expect(await a.albumPrints(album), isEmpty);
      await expectLater(a.readPrint(item), throwsStateError);
      expect(await a.canReprint(roll), isTrue);
      final gift = (await b.albumPrints((await b.albums()).single.id)).single;
      expect(gift.print.note, 'ของขวัญ');
      expect(await b.printDesign(gift.print.id), design);
      expect(await b.canReprint(gift.rollId), isFalse);
      expect(
        img.decodePng(await b.readPrint(gift.print.id))!.getPixel(0, 0).r,
        200,
      );
    });
  }
}
