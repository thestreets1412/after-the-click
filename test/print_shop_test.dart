import 'dart:typed_data';

import 'package:after_the_click/src/print_shop.dart';
import 'package:after_the_click/src/print_back.dart';
import 'package:after_the_click/src/export_print.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';

void main() {
  final portrait = img.encodePng(img.Image(width: 4, height: 6));
  final landscape = img.encodePng(img.Image(width: 6, height: 4));
  final design = BackDesign()..strokes.add([0xff223322, 6, 8, 9, 70, 72]);
  (int, int) size(Uint8List bytes) {
    final header = ByteData.sublistView(bytes);
    return (header.getUint32(16), header.getUint32(20));
  }

  testWidgets('M10 border preserves orientation and omits all private layers', (
    t,
  ) async {
    await t.runAsync(() async {
      for (final input in [portrait, landscape]) {
        final output = await renderPaper(
          input,
          style: PaperStyle.border,
          note: 'Secret',
          design: design,
          includeInk: true,
          includeNote: true,
        );
        expect(size(output), input == portrait ? (1200, 1800) : (1800, 1200));
        final image = img.decodePng(output)!;
        expect(image.getPixel(0, 0).r, 255);
        expect(image.getPixel(image.width ~/ 2, image.height ~/ 2).r, 0);
      }
    });
  });

  testWidgets(
    'M10 postcard defaults to a blank back and opts in independently',
    (t) async {
      await t.runAsync(() async {
        Future<Uint8List> render({bool ink = false, bool note = false}) =>
            renderPaper(
              portrait,
              style: PaperStyle.postcard,
              note: 'Secret',
              design: design,
              includeInk: ink,
              includeNote: note,
            );
        final blank = await renderPaper(
          portrait,
          style: PaperStyle.postcard,
          note: '',
          design: BackDesign(),
        );
        expect(size(blank), (1800, 1200));
        expect(await render(), equals(blank));
        final ink = await render(ink: true);
        final note = await render(note: true);
        expect(ink, isNot(equals(blank)));
        expect(note, isNot(equals(blank)));
        expect(note, isNot(equals(ink)));
        expect(await render(ink: true, note: true), isNot(equals(ink)));
        await expectLater(
          renderPaper(
            portrait,
            style: PaperStyle.postcard,
            note: 'long\n' * 100,
            design: design,
            includeNote: true,
          ),
          throwsA(isA<NoteTooLong>()),
        );
      });
    },
  );

  testWidgets('M10 switching paper clears consent and stale proof', (t) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(320, 700);
    addTearDown(t.view.reset);
    await t.pumpWidget(
      MaterialApp(
        home: PrintShop(png: portrait, note: 'Secret', design: design),
      ),
    );
    await t.tap(find.text('โปสการ์ด'));
    await t.pump();
    expect(
      t
          .widgetList<SwitchListTile>(find.byType(SwitchListTile))
          .map((s) => s.value),
      [false, false],
    );
    await t.tap(find.text('ใส่ข้อความหลังรูป'));
    await t.pump();
    expect(
      t.widgetList<SwitchListTile>(find.byType(SwitchListTile)).first.value,
      isTrue,
    );
    await t.tap(find.text('4×6 ขอบขาว'));
    await t.pump();
    expect(find.byType(SwitchListTile), findsNothing);
    expect(find.byType(Image), findsNothing);
    await t.tap(find.text('โปสการ์ด'));
    await t.pump();
    expect(
      t
          .widgetList<SwitchListTile>(find.byType(SwitchListTile))
          .map((s) => s.value),
      [false, false],
    );
    await t.pumpWidget(const SizedBox.shrink());
  });
}
