import 'dart:io';

import 'package:after_the_click/src/lab.dart';
import 'package:after_the_click/src/shop.dart';
import 'package:after_the_click/src/welcome_art.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
    'M11 cabinet preview, cancellation and independent selections on a narrow screen',
    (t) async {
      late LocalLab lab;
      late Inventory bag;
      await t.runAsync(() async {
        final root = await Directory.systemTemp.createTemp('cabinet-');
        lab = await LocalLab.open(root);
        bag = await lab.inventory();
        addTearDown(() async {
          await lab.close();
          await root.delete(recursive: true);
        });
      });
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(320, 700);
      addTearDown(t.view.reset);
      Future<void> until(bool Function() found) async {
        for (int i = 0; i < 150 && !found(); i++) {
          await t.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 20)),
          );
          await t.pump(const Duration(milliseconds: 40));
        }
        expect(found(), isTrue);
        await t.pumpAndSettle();
      }

      Future<void> tap(String text) async {
        final target = find.text(text);
        await t.ensureVisible(target);
        await t.pumpAndSettle();
        await t.tap(target);
        await t.pump();
        await t.pump(const Duration(milliseconds: 450));
      }

      await t.pumpWidget(
        MaterialApp(
          home: FilmShop(lab: lab, initial: bag),
        ),
      );
      expect(find.byType(VerticalDivider), findsNothing);
      t.view.physicalSize = const Size(700, 320);
      await t.pumpAndSettle();
      expect(find.byType(VerticalDivider), findsOneWidget);
      expect(
        t.getCenter(find.text('ตู้สะสมกล้อง')).dx,
        lessThan(t.getCenter(find.text('ฟิล์ม 1 ม้วน')).dx),
      );
      await tap('ตู้สะสมกล้อง');
      await until(() => find.text('Pocket 90').evaluate().isNotEmpty);
      final previews = find.byWidgetPredicate(
        (w) => w is CustomPaint && w.painter is SampleScene,
      );
      expect(previews, findsNWidgets(2));
      expect(find.byType(VerticalDivider), findsOneWidget);
      await tap('ดูตัวอย่างกลางคืน');
      t.view.physicalSize = const Size(320, 700);
      await t.pumpAndSettle();
      expect(find.byType(VerticalDivider), findsNothing);
      expect(
        t
            .widgetList<CustomPaint>(previews)
            .every((w) => (w.painter as SampleScene).night),
        isTrue,
      );
      await tap('ลองชุดนี้ฟรี · 0 พอยต์');
      await tap('ใช้ฟรีแบบเดิม');
      expect(find.byType(SwitchListTile), findsNothing);
      await tap('ลองชุดนี้ฟรี · 0 พอยต์');
      await tap('ยืนยัน 0 พอยต์');
      await until(() => find.byType(SwitchListTile).evaluate().isNotEmpty);
      expect(
        t.widget<SwitchListTile>(find.byType(SwitchListTile)).value,
        isFalse,
      );
      await t.pump(const Duration(seconds: 5));
      await t.pumpAndSettle();
      await tap('Pocket 90');
      await until(
        () =>
            t.widget<SwitchListTile>(find.byType(SwitchListTile)).onChanged !=
            null,
      );
      await tap('Bangkok 1998 ม้วนถัดไป');
      await until(
        () => t.widget<SwitchListTile>(find.byType(SwitchListTile)).value,
      );
      await t.runAsync(() async {
        expect(await lab.collection(), (
          unlocked: true,
          pocket90: true,
          nextBangkok: true,
        ));
        expect(await lab.inventory(), bag);
      });
      await t.pumpWidget(const SizedBox.shrink());
    },
  );
}
