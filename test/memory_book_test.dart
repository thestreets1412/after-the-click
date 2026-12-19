import 'dart:io';

import 'package:after_the_click/src/albums_page.dart';
import 'package:after_the_click/src/domain.dart';
import 'package:after_the_click/src/lab.dart';
import 'package:after_the_click/src/memory_book.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
    'M10 book edits a spread, saves a caption and survives removing prints',
    (t) async {
      late LocalLab lab;
      late AlbumInfo album;
      late List<String> ids;
      await t.runAsync(() async {
        final dir = await Directory.systemTemp.createTemp('book-editor-');
        var now = DateTime.utc(2026);
        lab = await LocalLab.open(dir, clock: Clock(() => now));
        addTearDown(() async {
          await lab.close();
          await dir.delete(recursive: true);
        });
        final id = await lab.createAlbum('ทะเล');
        final roll = (await lab.startRoll()).id;
        for (var i = 0; i < 3; i++) {
          await lab.capture(
            roll,
            'frame-$i',
            img.encodePng(img.Image(width: 6, height: 4)),
          );
        }
        await lab.submit(roll);
        now = now.add(Roll.developmentTime);
        await lab.claim(roll);
        await lab.openEnvelope(roll);
        ids = (await lab.prints(roll)).map((p) => p.id).toList();
        for (final print in ids) {
          await lab.move(print, id);
        }
        album = (await lab.albums()).single;
      });
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(320, 740);
      addTearDown(t.view.reset);
      Future<void> waitFor(Finder f) async {
        for (var i = 0; i < 180 && f.evaluate().isEmpty; i++) {
          await t.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 20)),
          );
          await t.pump(const Duration(milliseconds: 40));
        }
        expect(f, findsOneWidget);
        await t.pump(const Duration(milliseconds: 500));
      }

      Future<void> tap(Finder f) async {
        await waitFor(f);
        await t.ensureVisible(f);
        await t.tap(f);
        await t.pump();
        await t.pump(const Duration(milliseconds: 500));
      }

      Future<void> launch() => t.pumpWidget(
        MaterialApp(
          home: MemoryBook(lab: lab, album: album),
        ),
      );
      await t.pumpWidget(MaterialApp(home: AlbumsPage(lab: lab)));
      await tap(find.text(album.title));
      await tap(find.text('สมุดภาพ'));
      await tap(find.text('จัดหน้านี้'));
      await tap(find.byKey(const ValueKey('layout-trio')));
      await tap(find.byKey(const ValueKey('book-slot-0')));
      await tap(find.byKey(ValueKey('book-choice-${ids[1]}')));
      await t.enterText(find.byType(TextFormField), 'วันนั้นที่ทะเล');
      await tap(find.text('บันทึก'));
      await waitFor(find.text('วันนั้นที่ทะเล'));
      await tap(find.byTooltip('หน้าถัดไป'));
      expect(find.text('หน้า 2 / 2'), findsOneWidget);
      // Let the image read release LocalLab's lock in the widget test zone
      // before running the next database operation outside fake time.
      await waitFor(find.byType(Image));
      await t.pumpWidget(const SizedBox.shrink());
      await t.runAsync(() async {
        final first = (await lab.bookPages(album.id)).first;
        expect(first.layout, BookLayout.trio);
        expect(first.printIds, [ids[1], ids[0]]);
        await lab.move(ids[0], null);
        await lab.discardPrint(ids[1]);
      });
      await launch();
      await waitFor(find.text('วันนั้นที่ทะเล'));
      expect(find.byType(Image), findsNothing);
      await t.pumpWidget(const SizedBox.shrink());
    },
  );
}
