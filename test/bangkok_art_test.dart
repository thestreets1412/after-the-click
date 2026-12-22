import 'dart:io';

import 'package:after_the_click/src/albums_page.dart';
import 'package:after_the_click/src/bangkok_art.dart';
import 'package:after_the_click/src/domain.dart';
import 'package:after_the_click/src/lab.dart';
import 'package:after_the_click/src/lab_panel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late Directory dir;
  late LocalLab lab;
  setUp(() async {
    dir = await Directory.systemTemp.createTemp('bangkok-art-');
    lab = await LocalLab.open(dir);
  });
  tearDown(() async {
    await lab.close();
    await dir.delete(recursive: true);
  });

  testWidgets('M11 album covers preview locked, apply and switch back', (
    t,
  ) async {
    final id = await t.runAsync(() => lab.createAlbum('เจ้าพระยา'));
    Future<void> waitFor(Finder finder) async {
      for (var i = 0; i < 180 && finder.evaluate().isEmpty; i++) {
        await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await t.pump(const Duration(milliseconds: 60));
      }
      await t.pumpAndSettle();
      expect(finder, findsOneWidget);
    }

    Future<void> afterChoice() async {
      // Let the sheet close and the serialized database update finish before
      // looking for cover artwork, which is also present inside the picker.
      await t.pump();
      await t.pump(const Duration(milliseconds: 500));
      for (var i = 0; i < 12; i++) {
        await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await t.pump(const Duration(milliseconds: 60));
      }
    }

    Future<void> choose() async {
      final menu = find.byTooltip('จัดการอัลบั้ม');
      await waitFor(menu);
      await t.tap(menu);
      await t.pumpAndSettle();
      await t.tap(find.text('เลือกปกอัลบั้ม'));
      await waitFor(find.text('ปกเดิม'));
    }

    await t.pumpWidget(MaterialApp(home: AlbumsPage(lab: lab)));
    await choose();
    expect(find.byIcon(Icons.lock_outline), findsOneWidget);
    await t.tap(find.text('ปกเดิม'));
    await afterChoice();
    await waitFor(find.text('เจ้าพระยา'));
    await t.runAsync(lab.unlockBangkok);
    await choose();
    await t.tap(find.text('Bangkok 1998'));
    await afterChoice();
    await waitFor(find.byType(BangkokArt));
    expect(await t.runAsync(lab.bangkokCovers), {id});
    await choose();
    await t.tap(find.text('ปกเดิม'));
    await afterChoice();
    await waitFor(find.text('เจ้าพระยา'));
    expect(find.byType(BangkokArt), findsNothing);
    expect(await t.runAsync(lab.bangkokCovers), isEmpty);
    await t.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
    'M11 sealed themed envelope uses artwork without exposing a photo',
    (t) async {
      final start = DateTime.utc(2026);
      Roll sealed(bool themed) => Roll(
        id: themed ? 'special' : 'classic',
        state: RollState.sealed,
        count: 1,
        submittedAtUtc: start,
        readyAtUtc: start.add(Roll.developmentTime),
        bangkok: themed,
      );
      await t.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: LabPanel(
                lab: lab,
                rolls: [sealed(false), sealed(true)],
                negatives: const {'special', 'classic'},
                target: null,
                enabled: false,
                notificationError: false,
                busy: false,
                onToggle: (_) {},
                refresh: () async {},
              ),
            ),
          ),
        ),
      );
      expect(t.widget<BangkokArt>(find.byType(BangkokArt)).envelope, isTrue);
      expect(find.byType(Image), findsNothing);
      await t.pumpWidget(const SizedBox.shrink());
    },
  );
}
