import 'dart:io';

import 'package:after_the_click/after_the_click.dart';
import 'package:after_the_click/src/print_viewer.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('A07/A12 print actions via buttons with reduced motion', (
    t,
  ) async {
    late Directory root;
    late LocalLab lab;
    late String roll;
    await t.runAsync(() async {
      var now = DateTime.utc(2026);
      root = await Directory.systemTemp.createTemp('m3-print-');
      lab = await LocalLab.open(root, clock: Clock(() => now));
      roll = (await lab.startRoll()).id;
      await lab.capture(
        roll,
        'first',
        img.encodePng(img.Image(width: 3, height: 2)),
      );
      await lab.submit(roll);
      now = now.add(const Duration(hours: 48));
      await lab.claim(roll);
      await lab.openEnvelope(roll);
      await lab.createAlbum('ทริปแรก', capacity: 1);
    });
    addTearDown(() async {
      await lab.close();
      await root.delete(recursive: true);
    });
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(390, 844);
    addTearDown(t.view.reset);

    Future<void> waitFor(Finder target) async {
      for (var n = 0; n < 120; n++) {
        await t.pump(const Duration(milliseconds: 100));
        if (target.evaluate().isNotEmpty) {
          await t.pump(const Duration(milliseconds: 350));
          return;
        }
        await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 25)),
        );
      }
      expect(target, findsOneWidget);
    }

    Future<void> press(String label) async {
      final target = find.text(label);
      await waitFor(target);
      await t.ensureVisible(target);
      await t.tap(target);
      await t.pump();
    }

    await t.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(
            size: Size(390, 844),
            disableAnimations: true,
          ),
          child: PrintViewer(lab: lab, rollId: roll),
        ),
      ),
    );
    await press('พลิกด้านหลัง');
    await press('เขียนข้อความ');
    await waitFor(find.byType(TextField));
    await t.enterText(find.byType(TextField), 'ความทรงจำ');
    await press('บันทึก');
    await waitFor(find.text('ความทรงจำ'));
    await press('ร้านอัดรูป · 4×6 และโปสการ์ด');
    await waitFor(find.text('4×6 ขอบขาว'));
    await press('โปสการ์ด');
    await waitFor(find.text('ใส่ข้อความหลังรูป'));
    expect(find.text('ความทรงจำ'), findsNothing);
    await t.pageBack();
    await t.pumpAndSettle();
    await press('อัดเพิ่ม');
    await press('อัดเพิ่ม 1 ใบ');
    await waitFor(find.textContaining('1/2'));
    await t.tap(find.byTooltip('ใบถัดไป'));
    await press('พลิกด้านหลัง');
    await waitFor(find.text('ด้านหลังยังว่าง'));
    await press('ย้ายรูป');
    await press('ทริปแรก');
    await waitFor(find.textContaining('1/1'));
    await press('ย้ายรูป');
    await press('ทริปแรก');
    await waitFor(find.text('อัลบั้มเต็ม รูปยังอยู่ที่เดิม'));
    await press('ทิ้งเนกาทีฟทั้งม้วน');
    await press('ยกเลิก');
    await press('ทิ้งเนกาทีฟทั้งม้วน');
    await press('ยืนยันทิ้งเนกาทีฟ');
    await waitFor(find.text('ทิ้งรูปใบนี้'));
    expect(find.text('อัดเพิ่ม'), findsNothing);
    await press('ทิ้งรูปใบนี้');
    await press('ยืนยันทิ้งรูป');
    await waitFor(find.text('ไม่มีรูปในซองนี้แล้ว'));
    await t.runAsync(() async {
      expect((await lab.prints(roll)).single.note, isEmpty);
      expect(await lab.canReprint(roll), isFalse);
    });
  });
}
