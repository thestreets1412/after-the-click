import 'dart:io';

import 'package:after_the_click/after_the_click.dart';
import 'package:after_the_click/src/lab.dart' show StorageManagement;
import 'package:after_the_click/src/language.dart';
import 'package:after_the_click/src/storage_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as image;
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
    'Storage page refreshes free space and handles an unavailable probe',
    (t) async {
      late LocalLab lab;
      late Directory root;
      var free = 0;
      final previous = language.value;
      language.value = 'en';
      await t.runAsync(() async {
        root = await Directory.systemTemp.createTemp('storage-ui-');
        lab = await LocalLab.open(
          root,
          availableBytes: () async {
            if (free < 0) throw const FileSystemException();
            return free;
          },
        );
      });
      addTearDown(() async {
        language.value = previous;
        await lab.close();
        await root.delete(recursive: true);
      });
      Future<void> waitFor(String label) async {
        final target = find.textContaining(label);
        for (var i = 0; i < 150 && target.evaluate().isEmpty; i++) {
          await t.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 20)),
          );
          await t.pump(const Duration(milliseconds: 30));
        }
        expect(target, findsOneWidget);
      }

      await t.pumpWidget(MaterialApp(home: StoragePage(lab: lab)));
      await waitFor('Storage is low');
      expect(find.text('0 B'), findsWidgets);
      free = 17 * 1024 * 1024;
      await t.tap(find.byTooltip('Refresh'));
      await waitFor('Room for about 4 more shots');
      expect(find.textContaining('Storage is low'), findsNothing);
      free = -1;
      await t.tap(find.byTooltip('Refresh'));
      await waitFor('Unavailable');
      expect(find.textContaining('Room for about'), findsNothing);
      expect(find.text('Film and negatives'), findsOneWidget);
      await t.pumpWidget(const SizedBox.shrink());
    },
  );

  test(
    'Storage reserves space for unopened rolls and counts a shared print once',
    () async {
      final root = await Directory.systemTemp.createTemp('storage-check-');
      addTearDown(() => root.delete(recursive: true));
      var now = DateTime.utc(2026);
      var free = 1024 * 1024 * 16;
      final lab = await LocalLab.open(
        root,
        clock: Clock(() => now),
        availableBytes: () async => free,
      );
      addTearDown(lab.close);
      final id = (await lab.startRoll()).id;
      final photo = image.encodePng(image.Image(width: 2, height: 2));
      free = 4096;
      await expectLater(
        lab.checkCaptureSpace(),
        throwsA(isA<FileSystemException>()),
      );
      await expectLater(
        lab.capture(id, 'first', photo),
        throwsA(isA<FileSystemException>()),
      );
      expect((await lab.roll(id)).count, 0);
      expect((await lab.storageUsage()).estimatedShots, 0);
      free = 1024 * 1024 * 16;
      await lab.capture(id, 'first', photo);
      final before = await lab.storageUsage();
      expect(before.sourceBytes, greaterThan(0));
      expect(before.pendingPrintBytes, before.sourceBytes);
      expect(before.renderBytes, 0);
      await lab.submit(id);
      now = now.add(Roll.developmentTime);
      await lab.claim(id);
      await lab.openEnvelope(id);
      await lab.reprint(id, 1, 'copy');
      final after = await lab.storageUsage();
      expect(after.pendingPrintBytes, 0);
      expect(after.renderBytes, before.sourceBytes);
      expect(after.databaseBytes, greaterThan(0));
      expect((await lab.prints(id)).length, 2);
      free = 0;
      final destination = File('${root.path}/insufficient.atc');
      await expectLater(
        lab.createBackup(destination, 'test passphrase!'),
        throwsA(isA<FileSystemException>()),
      );
      expect(await destination.exists(), isFalse);
      expect((await lab.prints(id)).length, 2);
      expect((await lab.storageUsage()).renderBytes, after.renderBytes);
    },
  );
}
