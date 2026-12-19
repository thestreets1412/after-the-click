import 'dart:io';

import 'package:after_the_click/src/albums_page.dart';
import 'package:after_the_click/src/lab.dart';
import 'package:after_the_click/src/print_viewer.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
    'M8 memories skip excluded albums before preview and after reopening',
    (t) async {
      late LocalLab lab;
      late String hidden;
      late String visible;
      late String expectedId;
      await t.runAsync(() async {
        final dir = await Directory.systemTemp.createTemp('memory-');
        var now = DateTime.utc(2026, 4, 17);
        lab = await LocalLab.open(dir, clock: Clock(() => now));
        addTearDown(() async {
          await lab.close();
          await dir.delete(recursive: true);
        });
        hidden = await lab.createAlbum('ส่วนตัว');
        visible = await lab.createAlbum('วันหยุด');
        final roll = (await lab.startRoll()).id;
        for (var i = 0; i < 2; i++) {
          await lab.capture(
            roll,
            'day-$i',
            img.encodePng(img.Image(width: 4, height: 4)),
          );
        }
        await lab.submit(roll);
        now = now.add(const Duration(hours: 48));
        await lab.claim(roll);
        await lab.openEnvelope(roll);
        final prints = await lab.prints(roll);
        expectedId = prints.last.id;
        await lab.move(prints.first.id, hidden);
        await lab.move(expectedId, visible);
      });

      Future<void> waitFor(Finder finder) async {
        for (var i = 0; i < 180 && finder.evaluate().isEmpty; i++) {
          await t.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 20)),
          );
          await t.pump(const Duration(milliseconds: 60));
        }
        expect(finder, findsOneWidget);
        await t.pump(const Duration(milliseconds: 450));
      }

      await t.pumpWidget(MaterialApp(home: AlbumsPage(lab: lab)));
      final entry = find.text('ย้อนดูความทรงจำ');
      final toggle = find.byKey(ValueKey('memory-$hidden'));
      await waitFor(entry);
      await t.tap(entry);
      await t.pump();
      await waitFor(toggle);
      expect(find.byType(Image), findsNothing);
      await t.tap(toggle);
      await t.pump();
      await waitFor(
        find.byWidgetPredicate(
          (w) => w is SwitchListTile && !w.value && w.onChanged != null,
        ),
      );
      await t.pageBack();
      await t.pumpAndSettle();
      await waitFor(entry);
      await t.tap(entry);
      await t.pump();
      await waitFor(toggle);
      expect(t.widget<SwitchListTile>(toggle).value, isFalse);
      await t.tap(find.text('เปิดรูปของวันนี้'));
      await t.pump();
      final photo = find.byKey(ValueKey(expectedId));
      await waitFor(photo);
      expect(find.text('ส่วนตัว'), findsNothing);
      expect(find.text('ดูอีกใบ'), findsNothing);
      await waitFor(find.byType(Image));
      await t.tap(photo);
      await t.pump();
      await waitFor(find.byType(PrintViewer));
      expect(t.widget<PrintViewer>(find.byType(PrintViewer)).albumId, visible);
      await waitFor(find.byKey(const ValueKey('print-front')));
      await t.pumpWidget(const SizedBox.shrink());
    },
  );
}
