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
      await t.tap(find.text('ทริป'));
      await until(t, find.byType(Image));
      expect(find.text('ข้อความด้านหลัง'), findsNothing);
      await t.tap(find.byType(Image));
      await until(t, find.byType(PrintViewer));
      final viewer = t.widget<PrintViewer>(find.byType(PrintViewer));
      expect(viewer.rollId, roll);
      expect(viewer.initialPrintId, printId);
      expect(viewer.albumId, album);
      await until(t, find.byKey(const ValueKey('print-front')));
      await t.runAsync(() => lab.move(printId, null));
      await t.pageBack();
      await until(t, find.textContaining('ยังไม่มีรูปในอัลบั้มนี้'));
      await t.pageBack();
      await until(t, find.text('0/1 รูป'));
    },
  );
}
