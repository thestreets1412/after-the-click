import 'dart:io';

import 'package:after_the_click/src/lab.dart';
import 'package:after_the_click/src/print_back.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('Rotating a print keeps the draft and separates ink from tools', (
    t,
  ) async {
    late Directory dir;
    late LocalLab lab;
    await t.runAsync(() async {
      dir = await Directory.systemTemp.createTemp('print-rotation-');
      lab = await LocalLab.open(dir);
    });
    addTearDown(() async {
      await lab.close();
      await dir.delete(recursive: true);
    });
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(360, 740);
    addTearDown(t.view.reset);
    await t.pumpWidget(
      MaterialApp(
        home: BackEditor(
          lab: lab,
          print: (id: 'test', ordinal: 1, note: '', albumId: null),
          initial: BackDesign(),
        ),
      ),
    );
    await t.enterText(find.byType(TextField), 'summer');
    t.view.physicalSize = const Size(640, 320);
    await t.pumpAndSettle();
    expect(find.text('summer'), findsOneWidget);
    final draw = find.text('ลายมือ');
    expect(
      t.getRect(find.byType(TextField)).right,
      lessThan(t.getRect(draw).left),
    );
    await t.tap(draw);
    await t.pumpAndSettle();
    final pad = find.byKey(const ValueKey('writing-pad'));
    final rect = t.getRect(pad);
    expect(rect.width / rect.height, closeTo(320 / 220, .01));
    expect(rect.right, lessThan(t.getRect(draw).left));
    await t.drag(pad, const Offset(24, 8));
    await t.pumpAndSettle();
    await t.ensureVisible(find.byType(SwitchListTile));
    await t.pumpAndSettle();
    expect(t.getRect(pad), rect);
    t.view.physicalSize = const Size(360, 740);
    await t.pumpAndSettle();
    await t.ensureVisible(find.text('พิมพ์'));
    await t.tap(find.text('พิมพ์'));
    await t.pumpAndSettle();
    expect(find.text('summer'), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
