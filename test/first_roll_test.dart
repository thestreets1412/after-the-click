import 'dart:io';

import 'package:after_the_click/after_the_click.dart';
import 'package:after_the_click/src/camera_app.dart';
import 'package:after_the_click/src/camera_device.dart';
import 'package:after_the_click/src/language.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test(
    'M7 remembers camera options alongside existing language and tour',
    () async {
      final root = await Directory.systemTemp.createTemp('camera-options-');
      addTearDown(() async {
        language.value = 'th';
        await root.delete(recursive: true);
      });
      await File('${root.path}/studio.settings').writeAsString('en\ncamera');
      final prefs = await StudioPreferences.load(root);
      expect(prefs.stamp, 'off');
      expect(prefs.cameraSound, isTrue);
      expect(prefs.vibration, isTrue);
      expect(prefs.grid, isFalse);
      prefs
        ..stamp = 'be'
        ..cameraSound = false
        ..vibration = false
        ..grid = true;
      await prefs.save();
      final saved = await StudioPreferences.load(root);
      expect(language.value, 'en');
      expect(saved.showWelcome, isFalse);
      expect(saved.stamp, 'be');
      expect(saved.cameraSound, isFalse);
      expect(saved.vibration, isFalse);
      expect(saved.grid, isTrue);
    },
  );

  testWidgets(
    'Sample envelope, language and first launch are independent of real rolls',
    (t) async {
      late Directory root;
      late LocalLab lab;
      late StudioPreferences prefs;
      await t.runAsync(() async {
        root = await Directory.systemTemp.createTemp('first-roll-');
        prefs = await StudioPreferences.load(root);
        lab = await LocalLab.open(root);
      });
      addTearDown(() async {
        language.value = 'th';
        await lab.close();
        await root.delete(recursive: true);
      });
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(360, 740);
      addTearDown(t.view.reset);
      await t.pumpWidget(
        CameraApp(camera: MobileCameraDevice(), lab: lab, preferences: prefs),
      );
      await t.pumpAndSettle();
      Future<void> tap(Finder f) async {
        await t.ensureVisible(f);
        await t.pumpAndSettle();
        await t.tap(f);
        await t.pump(const Duration(milliseconds: 30));
        for (
          var i = 0;
          i < 100 && find.byType(LinearProgressIndicator).evaluate().isNotEmpty;
          i++
        ) {
          await t.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 25)),
          );
          await t.pump(const Duration(milliseconds: 30));
        }
        await t.pumpAndSettle();
      }

      await tap(find.text('English'));
      expect(isEnglish, isTrue);
      for (final action in [
        'open',
        'flip',
        'flip',
        'negative',
        'album',
        'sample-1',
        'finish',
      ]) {
        await tap(find.byKey(Key('welcome-$action')));
      }
      expect(find.byTooltip('Settings & guide'), findsOneWidget);
      final settings = File('${root.path}/studio.settings');
      for (var i = 0; i < 100; i++) {
        await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await t.pump(const Duration(milliseconds: 30));
        try {
          if (settings.readAsStringSync() == 'en\ncamera') break;
        } on PathAccessException catch (e) {
          // Windows can briefly lock the target during the atomic rename.
          if (!Platform.isWindows || e.osError?.errorCode != 32) rethrow;
        }
      }
      expect(settings.readAsStringSync(), 'en\ncamera');
      await t.runAsync(() async {
        expect((await StudioPreferences.load(root)).showWelcome, isFalse);
        expect(isEnglish, isTrue);
        expect(await lab.rolls(), isEmpty);
        expect((await lab.inventory()).stock, 2);
      });
      await t.pumpWidget(const SizedBox.shrink());
    },
  );
  test('Existing M4 library opens straight at the camera', () async {
    final root = await Directory.systemTemp.createTemp('m4-tour-');
    try {
      final lab = await LocalLab.open(root);
      await lab.close();
      expect((await StudioPreferences.load(root)).showWelcome, isFalse);
    } finally {
      await root.delete(recursive: true);
    }
  });
}
