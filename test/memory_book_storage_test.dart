import 'dart:io';

import 'package:after_the_click/src/lab.dart';
import 'package:after_the_click/src/print_back.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

void main() {
  late Directory root;
  late LocalLab lab;
  late String roll, album, first, second, third, design;
  late DateTime now;
  const caption = 'วันแรกที่เชียงใหม่';
  const note = 'ข้อความส่วนตัวหลังรูป';
  const password = 'book archive password';
  Future<LocalLab> open(String folder) =>
      LocalLab.open(Directory('${root.path}/$folder'), clock: Clock(() => now));

  setUp(() async {
    root = await Directory.systemTemp.createTemp('atc-book-');
    now = DateTime.utc(2026, 5);
    lab = await open('source');
    addTearDown(() async {
      await lab.close();
      await root.delete(recursive: true);
    });
    roll = (await lab.startRoll()).id;
    for (var i = 1; i <= 3; i++) {
      final image = img.Image(width: 5, height: 4)
        ..setPixelRgb(0, 0, i * 60, 20, 10);
      await lab.capture(roll, 'frame-$i', img.encodePng(image));
    }
    await lab.submit(roll);
    now = now.add(const Duration(days: 2));
    await lab.claim(roll);
    await lab.openEnvelope(roll);
    final prints = await lab.prints(roll);
    first = prints[0].id;
    second = prints[1].id;
    third = prints[2].id;
    album = await lab.createAlbum('ทริปแรก');
    for (final p in prints) {
      await lab.move(p.id, album);
    }
    design = (BackDesign()..strokes.add([0xff29343a, 3, 1, 12, 7, 25]))
        .encode();
    await lab.saveBack(first, note, design);
  });

  List<BookPage> spreads() => [
    (layout: BookLayout.pair, printIds: [second, first], caption: caption),
    (layout: BookLayout.single, printIds: [third], caption: ''),
  ];

  test('M10 invalid pages cannot partially overwrite a saved book', () async {
    final limit = List.filled(160, 'ป่').join();
    final page = (
      layout: BookLayout.trio,
      printIds: [third, first, second],
      caption: limit,
    );
    await lab.saveBook(album, [page]);
    for (final invalid in <BookPage>[
      (layout: BookLayout.single, printIds: [first, second], caption: ''),
      (layout: BookLayout.pair, printIds: [first, first], caption: ''),
      (layout: BookLayout.single, printIds: [first], caption: '${limit}x'),
    ]) {
      await expectLater(
        lab.saveBook(album, [spreads().last, invalid]),
        throwsArgumentError,
      );
      final saved = (await lab.bookPages(album)).single;
      expect(saved.caption, limit);
      expect(saved.printIds, [third, first, second]);
    }
  });

  test('M10 layout order survives restart and backup without changing originals or notes', () async {
    expect(await lab.bookPages(album), isEmpty);
    final image = await lab.readPrint(first);
    final negative = await lab.negativeFrame(roll, 1);
    await lab.saveBook(album, spreads());
    await lab.renameAlbum(album, 'เชียงใหม่');
    await lab.close();
    lab = await open('source');

    Future<void> verify() async {
      final pages = await lab.bookPages(album);
      expect(pages.map((p) => p.layout), [BookLayout.pair, BookLayout.single]);
      expect(pages.map((p) => p.caption), [caption, '']);
      expect(pages.first.printIds, [second, first]);
      expect(pages.last.printIds, [third]);
      final prints = await lab.albumPrints(album);
      expect(prints.map((p) => p.print.id), [first, second, third]);
      expect(prints.first.print.note, note);
      expect(await lab.printDesign(first), design);
      expect(await lab.readPrint(first), image);
      expect(await lab.negativeFrame(roll, 1), negative);
    }

    await verify();
    final file = File('${root.path}/album.atc');
    await lab.createBackup(file, password);
    await lab.close();
    lab = await open('destination');
    await lab.restoreBackup(file, password);
    await verify();
    await lab.saveBook(album, []);
    expect(await lab.bookPages(album), isEmpty);
    expect(await lab.readPrint(first), image);
  }, timeout: const Timeout(Duration(minutes: 2)));

  test('M10 moved or deleted prints leave readable pages and stale edits fail atomically', () async {
    await lab.saveBook(album, spreads());
    final other = await lab.createAlbum('Another album');
    await lab.move(second, other);
    await lab.discardPrint(third);
    await expectLater(
      lab.saveBook(album, spreads().reversed.toList()),
      throwsStateError,
    );
    final pages = await lab.bookPages(album);
    expect(pages.first.caption, caption);
    expect(pages.first.printIds, [first]);
    expect(pages.last.layout, BookLayout.single);
    expect(pages.last.printIds, isEmpty);
    expect(await lab.bookPages(other), isEmpty);
    await lab.discardAlbum(album, {first});
    expect((await lab.albums()).single.id, other);
    expect((await lab.albumPrints(other)).single.print.id, second);
  });

  test('M10 locked gifts disappear from book pages until declined and never reappear after delivery', () async {
    await lab.saveBook(album, spreads());
    Future<List<String>> visible() async =>
        (await lab.bookPages(album)).first.printIds;
    final offer = (await lab.offer(first, 'friend')).delivery;
    await lab.lockOffer(offer);
    expect(await visible(), [second]);
    await expectLater(lab.saveBook(album, spreads()), throwsStateError);
    await lab.confirmRejection(offer);
    expect(await visible(), [second, first]);

    final accepted = (await lab.offer(first, 'friend')).delivery;
    await lab.lockOffer(accepted);
    await lab.acknowledge(accepted.id, accepted.peer, accepted.digest);
    await lab.finishSend(accepted);
    expect(await visible(), [second]);
    expect((await lab.bookPages(album)).first.caption, caption);
    await expectLater(lab.readPrint(first), throwsStateError);
  });
}
