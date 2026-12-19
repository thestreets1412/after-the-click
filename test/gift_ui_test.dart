import 'dart:io';

import 'package:after_the_click/after_the_click.dart';
import 'package:after_the_click/src/lab.dart' show Exchange;
import 'package:after_the_click/src/print_back.dart';
import 'package:after_the_click/src/transfer_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
    'M9 preview a specific gift, check the back and leave without sending',
    (t) async {
      late LocalLab lab;
      late PrintInfo print;
      late String roll;
      await t.runAsync(() async {
        final dir = await Directory.systemTemp.createTemp('gift-preview-');
        var now = DateTime.utc(2026);
        lab = await LocalLab.open(dir, clock: Clock(() => now));
        addTearDown(() async {
          await lab.close();
          await dir.delete(recursive: true);
        });
        roll = (await lab.startRoll()).id;
        await lab.capture(
          roll,
          'gift',
          img.encodePng(img.Image(width: 5, height: 6)),
        );
        await lab.submit(roll);
        now = now.add(Roll.developmentTime);
        await lab.claim(roll);
        await lab.openEnvelope(roll);
        await lab.writeNote(
          (await lab.prints(roll)).single.id,
          'Happy travels',
        );
        print = (await lab.prints(roll)).single;
      });
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(320, 700);
      addTearDown(t.view.reset);
      Future<void> waitFor(Finder f) async {
        for (var i = 0; i < 180 && f.evaluate().isEmpty; i++) {
          await t.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 20)),
          );
          await t.pump(const Duration(milliseconds: 60));
        }
        expect(f, findsOneWidget);
      }

      await t.pumpWidget(
        MaterialApp(
          home: TransferPage(
            lab: lab,
            item: print.id,
            print: print,
            design: BackDesign(),
          ),
        ),
      );
      await waitFor(find.byType(Image));
      expect(find.text('Happy travels'), findsNothing);
      await t.tap(find.text('ตรวจด้านหลัง'));
      await t.pump();
      expect(find.text('Happy travels'), findsOneWidget);
      expect(find.textContaining('แชร์สำเนา'), findsOneWidget);
      await t.pumpWidget(const SizedBox.shrink());
      await t.runAsync(() async {
        expect((await lab.prints(roll)).single.id, print.id);
        expect(await lab.pendingTransfers(), isEmpty);
      });
      await t.pumpWidget(MaterialApp(home: TransferPage(lab: lab)));
      await waitFor(find.text('จากเพื่อน'));
      await waitFor(find.text('เปิดรับรูป'));
      expect(find.byType(Image), findsNothing);
      await t.pumpWidget(const SizedBox.shrink());

      late String reference;
      await t.runAsync(() async {
        final gift = await lab.offer(print.id, 'friend');
        await lab.lockOffer(gift.delivery);
        reference = gift.delivery.id.substring(0, 6).toUpperCase();
      });
      await t.pumpWidget(MaterialApp(home: TransferPage(lab: lab)));
      await waitFor(find.textContaining(reference));
      expect(find.text('ส่งต่อ'), findsOneWidget);
      expect(find.byType(Image), findsNothing);
      await t.pumpWidget(const SizedBox.shrink());
    },
  );
}
