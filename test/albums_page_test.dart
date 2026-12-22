import 'dart:io';

import 'package:after_the_click/src/albums_page.dart';
import 'package:after_the_click/src/lab.dart';
import 'package:after_the_click/src/print_viewer.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';

void main() {
  late Directory dir;
  late LocalLab lab;
  late DateTime now;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('album-view-');
    now = DateTime.utc(2026, 1, 2);
    lab = await LocalLab.open(dir, clock: Clock(() => now));
  });

  tearDown(() async {
    await lab.close();
    await dir.delete(recursive: true);
  });

  // Let the real SQLite and file operations run between simulated UI frames.
  Future<void> until(WidgetTester t, Finder target) async {
    for (var i = 0; i < 150 && target.evaluate().isEmpty; i++) {
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await t.pump(const Duration(milliseconds: 60));
    }
    expect(target, findsOneWidget);
    await t.pump(const Duration(milliseconds: 400));
  }

  testWidgets(
    'A01 create a Thai album without camera access and reject blanks',
    (t) async {
      await t.pumpWidget(MaterialApp(home: AlbumsPage(lab: lab)));
      await until(t, find.text('สร้างอัลบั้ม'));
      await t.tap(find.text('สร้างอัลบั้ม'));
      await t.pumpAndSettle();
      await t.enterText(find.byType(TextField), '   ');
      expect(
        t
            .widget<FilledButton>(find.widgetWithText(FilledButton, 'สร้าง'))
            .onPressed,
        isNull,
      );
      await t.enterText(find.byType(TextField), '  วันหยุด  ');
      await t.pump();
      await t.tap(find.text('สร้าง'));
      await until(t, find.text('วันหยุด'));
      expect(find.text('0 รูป'), findsOneWidget);
      await t.tap(find.text('วันหยุด'));
      await until(t, find.textContaining('ยังไม่มีรูปในอัลบั้มนี้'));
      expect(find.byType(Image), findsNothing);
    },
  );

  testWidgets('album gestures work on both sides and in full screen', (
    t,
  ) async {
    late String album;
    await t.runAsync(() async {
      album = await lab.createAlbum('ริมทะเล');
      final id = (await lab.startRoll()).id;
      for (int i = 0; i < 2; i++) {
        await lab.capture(
          id,
          'photo-$i',
          img.encodePng(img.Image(width: 2, height: 2)),
        );
      }
      await lab.submit(id);
      now = now.add(const Duration(hours: 48));
      await lab.claim(id);
      await lab.openEnvelope(id);
      for (final print in await lab.prints(id)) {
        await lab.writeNote(print.id, 'ใบ ${print.ordinal}');
        await lab.move(print.id, album);
      }
    });
    await t.pumpWidget(
      MaterialApp(
        home: PrintViewer(lab: lab, rollId: '', albumId: album),
      ),
    );
    final front = find.byKey(const ValueKey('print-front'));
    await until(t, front);
    await t.tap(front);
    await t.pump(const Duration(milliseconds: 90));
    await t.tap(front);
    await t.pumpAndSettle();
    expect(find.text('ใบ 1'), findsOneWidget);
    await t.drag(find.text('ใบ 1'), const Offset(-210, 0));
    await until(t, find.textContaining('ใบที่ 2/2'));
    await t.tap(find.byTooltip('ดูเต็มจอ'));
    await t.pumpAndSettle();
    final image = find.byType(InteractiveViewer);
    await t.drag(image, const Offset(220, 0));
    for (int i = 0; i < 24; i++) {
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 25)),
      );
      await t.pump(const Duration(milliseconds: 80));
    }
    await t.tap(image);
    await t.pump(const Duration(milliseconds: 100));
    await t.tap(image);
    await t.pumpAndSettle();
    expect(find.text('ใบ 1'), findsOneWidget);
  });

  testWidgets(
    'A06 full album opens the selected print without showing notes in the grid',
    (t) async {
      late String album;
      late String roll;
      late String printId;
      await t.runAsync(() async {
        album = await lab.createAlbum('ทริป', capacity: 1);
        roll = (await lab.startRoll()).id;
        await lab.capture(
          roll,
          'photo',
          img.encodePng(img.Image(width: 2, height: 2)),
        );
        await lab.submit(roll);
        now = now.add(const Duration(hours: 48));
        await lab.claim(roll);
        await lab.openEnvelope(roll);
        printId = (await lab.prints(roll)).single.id;
        await lab.writeNote(printId, 'ข้อความด้านหลัง');
        await lab.move(printId, album);
      });
      await t.pumpWidget(MaterialApp(home: AlbumsPage(lab: lab)));
      await until(t, find.text('1/1 รูป · เต็มแล้ว'));
      await t.tap(find.byTooltip('จัดการอัลบั้ม'));
      await t.pumpAndSettle();
      await t.tap(find.text('ทิ้งอัลบั้ม'));
      await until(t, find.textContaining('ยังไม่ได้ย้ายออกทั้ง 1 ใบ'));
      await t.tap(find.text('ยกเลิก'));
      await t.pumpAndSettle();
      await until(t, find.text('ทริป'));
      await t.tap(find.text('ทริป'));
      await until(t, find.byType(Image));
      expect(find.text('ข้อความด้านหลัง'), findsNothing);
      await t.tap(
        find
            .ancestor(of: find.byType(Image), matching: find.byType(InkWell))
            .first,
      );
      await until(t, find.byType(PrintViewer));
      final viewer = t.widget<PrintViewer>(find.byType(PrintViewer));
      expect(viewer.rollId, roll);
      expect(viewer.initialPrintId, printId);
      expect(viewer.albumId, album);
      await until(t, find.byKey(const ValueKey('print-front')));
      await t.tap(find.byTooltip('ดูเต็มจอ'));
      await t.pumpAndSettle();
      expect(find.byType(InteractiveViewer), findsOneWidget);
      await t.tap(find.text('พลิกด้านหลัง'));
      await t.pumpAndSettle();
      expect(find.text('ข้อความด้านหลัง'), findsOneWidget);
      await t.tap(find.text('ดูด้านหน้า'));
      await t.pumpAndSettle();
      await t.tap(find.byTooltip('ออกจากเต็มจอ'));
      await t.pumpAndSettle();
      await t.runAsync(() => lab.move(printId, null));
      await t.pageBack();
      await until(t, find.textContaining('ยังไม่มีรูปในอัลบั้มนี้'));
      await t.pageBack();
      await until(t, find.text('0/1 รูป'));
    },
  );
}
