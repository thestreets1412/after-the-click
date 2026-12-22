import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:after_the_click/after_the_click.dart';
import 'package:after_the_click/src/archive.dart';
import 'package:after_the_click/src/print_back.dart';
import 'package:after_the_click/src/lab.dart' show Exchange;
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

void main() {
  for (final version in [1, 2, 3]) {
    test('Legacy archive v$version imports albums without book data', () async {
      final dir = await Directory.systemTemp.createTemp('legacy-backup-');
      final lab = await LocalLab.open(Directory('${dir.path}/db'));
      addTearDown(() async {
        await lab.close();
        await dir.delete(recursive: true);
      });
      final header = utf8.encode(
        jsonEncode({
          'version': version,
          if (version == 3) 'book_pages': [],
          if (version == 3) 'book_slots': [],
          'rolls': [
            [
              'active',
              'shooting',
              null,
              null,
              'M6',
              if (version >= 2) ...[null, ''],
            ],
          ],
          'albums': [
            ['summer', 'Summer', null, null, if (version >= 2) 1],
          ],
          'supplies': [
            [1, 2, 10, 10, 0],
          ],
          for (final name in [
            'assets',
            'frames',
            'envelopes',
            'negatives',
            'operations',
            'prints',
          ])
            name: [],
        }),
      );
      final snapshot = File('${dir.path}/old');
      await snapshot.writeAsBytes([
        ...(ByteData(4)..setUint32(0, header.length)).buffer.asUint8List(),
        ...header,
      ]);
      final file = File('${dir.path}/old.atc');
      await encryptArchive(snapshot, file, 'legacy archive password');
      await lab.restoreBackup(file, 'legacy archive password');
      expect((await lab.roll('active')).openAtUtc, isNull);
      expect((await lab.albums()).single.title, 'Summer');
      expect(await lab.excludedAlbums(), version == 1 ? isEmpty : {'summer'});
      expect(await lab.bookPages('summer'), isEmpty);
      expect((await lab.collection()).unlocked, isFalse);
      expect(await lab.bangkokCovers(), isEmpty);
    });
  }

  test(
    'Inconsistent authenticated backup cannot replace the current library',
    () async {
      final dir = await Directory.systemTemp.createTemp('invalid-backup-');
      final lab = await LocalLab.open(Directory('${dir.path}/device'));
      addTearDown(() async {
        await lab.close();
        await dir.delete(recursive: true);
      });
      final old = await lab.startRoll();
      final index = utf8.encode(
        jsonEncode({
          'version': 1,
          'rolls': [
            ['broken', 'full', null, null, ''],
          ],
          'supplies': [
            [1, 2, 10, 10, 0],
          ],
          for (final table in [
            'assets',
            'frames',
            'envelopes',
            'negatives',
            'albums',
            'operations',
            'prints',
          ])
            table: [],
        }),
      );
      final snapshot = File('${dir.path}/snapshot');
      await snapshot.writeAsBytes([
        ...(ByteData(4)..setUint32(0, index.length)).buffer.asUint8List(),
        ...index,
      ]);
      const password = 'backup test password';
      final backup = File('${dir.path}/bad.atc');
      await encryptArchive(snapshot, backup, password);
      await expectLater(lab.restoreBackup(backup, password), throwsStateError);
      expect((await lab.rolls()).single.id, old.id);
    },
    timeout: const Timeout(Duration(minutes: 2)),
  );

  test('Encrypted move preserves prints, rolls and deadlines and rejects bad input safely', () async {
    final dir = await Directory.systemTemp.createTemp('backup-test-');
    var now = DateTime.utc(2026);
    final clock = Clock(() => now);
    final a = await LocalLab.open(
      Directory('${dir.path}/a'),
      clock: clock,
      startingFilm: 4,
    );
    var space = 1 << 30;
    final b = await LocalLab.open(
      Directory('${dir.path}/b'),
      clock: clock,
      availableBytes: () async => space,
    );
    addTearDown(() async {
      await a.close();
      await b.close();
      await dir.delete(recursive: true);
    });
    final png = img.encodePng(img.Image(width: 3, height: 3));
    final first = (await a.startRoll()).id;
    await a.capture(first, 'one', png);
    await a.submit(first);
    now = now.add(Roll.developmentTime);
    await a.claim(first);
    await a.openEnvelope(first);
    final p = (await a.prints(first)).single.id;
    final album = await a.createAlbum('Summer');
    await a.move(p, album);
    final back = BackDesign()
      ..bold = true
      ..font = 'Charm'
      ..strokes.add([0xff244b86, 3, 20, 12, 42, 28, 48, 15]);
    await a.saveBack(p, 'Hello', back.encode());
    final second = (await a.startRoll()).id;
    await a.capture(second, 'two', png);
    await a.submit(second);
    final third = (await a.startRoll()).id;
    await a.capture(third, 'three', png);
    final backup = File('${dir.path}/test.atc');
    const password = 'test passphrase!';
    await a.createBackup(backup, password);
    final old = (await b.startRoll()).id;
    await b.capture(old, 'old', png);
    space = 0;
    await expectLater(
      b.restoreBackup(backup, password),
      throwsA(isA<FileSystemException>()),
    );
    space = 1 << 30;
    await expectLater(b.restoreBackup(backup, 'wrong'), throwsA(anything));
    expect((await b.roll(old)).count, 1);
    await b.restoreBackup(backup, password);
    expect(await b.readPrint(p), await a.readPrint(p));
    expect((await b.albumPrints(album)).single.print.note, 'Hello');
    expect(await b.printDesign(p), await a.printDesign(p));
    expect(await b.negativeRolls(), {first});
    expect(
      (await b.roll(second)).readyAtUtc,
      (await a.roll(second)).readyAtUtc,
    );
    expect((await b.roll(third)).count, 1);
    expect(await b.inventory(), await a.inventory());
    final offer = (await b.offer(p, 'friend')).delivery;
    await b.lockOffer(offer);
    await expectLater(
      b.restoreBackup(backup, password),
      throwsA(isA<TransferConflict>()),
    );
    await b.acknowledge(offer.id, offer.peer, offer.digest);
    await b.finishSend(offer);
    await expectLater(
      b.restoreBackup(backup, password),
      throwsA(isA<TransferConflict>()),
    );
    expect(await b.albumPrints(album), isEmpty);
  }, timeout: const Timeout(Duration(minutes: 3)));
}
