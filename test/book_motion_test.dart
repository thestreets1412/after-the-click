import 'dart:io';

import 'package:after_the_click/src/lab.dart';
import 'package:after_the_click/src/memory_book.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  for (final reduced in [false, true]) {
    testWidgets('Book turns with drag and arrows, reduced motion $reduced', (
      t,
    ) async {
      late LocalLab lab;
      late AlbumInfo album;
      await t.runAsync(() async {
        final root = await Directory.systemTemp.createTemp('book-motion-');
        lab = await LocalLab.open(root);
        addTearDown(() async {
          await lab.close();
          await root.delete(recursive: true);
        });
        final id = await lab.createAlbum('บ้าน');
        await lab.saveBook(id, [
          for (final caption in ['เช้า', 'เย็น'])
            (layout: BookLayout.single, printIds: <String>[], caption: caption),
        ]);
        album = (await lab.albums()).single;
      });
      await t.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(disableAnimations: reduced),
            child: MemoryBook(lab: lab, album: album),
          ),
        ),
      );
      for (var i = 0; i < 180 && find.text('เช้า').evaluate().isEmpty; i++) {
        await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await t.pump(const Duration(milliseconds: 30));
      }
      expect(find.text('เช้า'), findsOneWidget);
      final spread = find.byKey(const ValueKey('book-spread'));
      final gesture = await t.startGesture(t.getCenter(spread));
      await gesture.moveBy(const Offset(-30, 0));
      await gesture.moveBy(const Offset(-150, 0));
      await t.pump();
      expect(find.text('เช้า'), findsOneWidget);
      expect(find.text('เย็น'), reduced ? findsNothing : findsOneWidget);
      await gesture.up();
      await t.pumpAndSettle();
      expect(find.text('หน้า 2 / 2'), findsOneWidget);
      expect(find.text('เช้า'), findsNothing);
      await t.tap(find.byTooltip('หน้าก่อน'));
      await t.pump();
      await t.pump(const Duration(milliseconds: 100));
      expect(find.text('เช้า'), findsOneWidget);
      expect(find.text('เย็น'), reduced ? findsNothing : findsOneWidget);
      await t.pumpAndSettle();
      expect(find.text('หน้า 1 / 2'), findsOneWidget);
      expect(find.text('เย็น'), findsNothing);
      await t.pumpWidget(const SizedBox.shrink());
    });
  }
}
