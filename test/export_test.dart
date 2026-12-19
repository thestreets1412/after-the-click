import 'package:after_the_click/src/export_print.dart';
import 'package:after_the_click/src/print_back.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

void main() {
  testWidgets(
    'Front exports omit private notes, backs retain them and stories are 9:16',
    (tester) async {
      await tester.runAsync(() async {
        final png = img.encodePng(img.Image(width: 8, height: 6));
        final design = BackDesign();
        expect(
          await renderExport(PrintExport.original, png, 'note', design),
          png,
        );
        final story = img.decodePng(
          await renderExport(PrintExport.story, png, 'note', design),
        )!;
        expect((story.width, story.height), (1080, 1920));
        final back = await renderExport(PrintExport.back, png, 'note', design);
        expect(
          back,
          isNot(equals(await renderExport(PrintExport.back, png, '', design))),
        );
        final both = img.decodePng(
          await renderExport(PrintExport.both, png, 'note', design),
        )!;
        expect(both.width, greaterThan(img.decodePng(back)!.width));
      });
    },
  );
}
