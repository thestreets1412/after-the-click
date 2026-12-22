import 'dart:io';
import 'dart:typed_data';

import 'package:after_the_click/src/camera_app.dart';
import 'package:after_the_click/src/camera_device.dart';
import 'package:after_the_click/src/film.dart';
import 'package:after_the_click/src/lab.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';

class _Camera implements CameraDevice {
  int shots = 0;
  @override
  Future<void> start() async {}
  @override
  Future<void> stop() async {}
  @override
  Future<void> openSettings() async {}
  @override
  Widget preview() => const Text('preview');
  @override
  Future<Uint8List> takePhoto() async {
    shots++;
    return img.encodePng(img.Image(width: 3, height: 3));
  }
}

void main() {
  for (final special in [false, true]) {
    testWidgets('M11 camera collection and film controls (special $special)', (
      t,
    ) async {
      final camera = _Camera();
      late LocalLab lab;
      await t.runAsync(() async {
        final dir = await Directory.systemTemp.createTemp('m11-camera-');
        lab = await LocalLab.open(dir);
        addTearDown(() async {
          await lab.close();
          await dir.delete(recursive: true);
        });
        if (special) {
          await lab.unlockBangkok();
          await lab.selectCollection(pocket90: true, nextBangkok: true);
        }
      });
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(390, 844);
      addTearDown(t.view.reset);
      Future<void> until(Finder f) async {
        for (var i = 0; i < 240 && f.evaluate().isEmpty; i++) {
          await t.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 25)),
          );
          await t.pump(const Duration(milliseconds: 40));
        }
        expect(f, findsOneWidget);
      }

      Future<void> tap(Finder f) async {
        await until(f);
        await t.ensureVisible(f);
        await t.tap(f);
        await t.pump();
      }

      await t.pumpWidget(CameraApp(camera: camera, lab: lab));
      await until(find.text('เริ่มม้วนใหม่'));
      if (special) {
        expect(find.textContaining('Bangkok 1998'), findsOneWidget);
      }
      await tap(find.text('เริ่มม้วนใหม่'));
      await until(find.text('preview'));
      if (special) {
        expect(find.text('Pocket 90'), findsOneWidget);
        expect(find.text(Film.bangkok.name), findsOneWidget);
        final button = t.widget<TextButton>(
          find.ancestor(
            of: find.text('ตลอดม้วน'),
            matching: find.byType(TextButton),
          ),
        );
        expect(button.onPressed, isNull);
        await tap(find.byTooltip('ถ่ายรูป'));
        await until(find.text('1/12'));
        await until(find.textContaining('ขึ้นฟิล์มอัตโนมัติ'));
        expect(find.byTooltip('ขึ้นฟิล์ม'), findsNothing);
        expect(find.byTooltip('ถ่ายรูป'), findsOneWidget);
        expect(camera.shots, 1);
      } else {
        await tap(find.text('โทนฟิล์ม'));
        await t.pumpAndSettle();
        for (final film in Film.standard) {
          expect(find.text(film.name), findsWidgets);
        }
        expect(find.text(Film.bangkok.name), findsNothing);
        expect(find.text('Pocket 90'), findsNothing);
      }
      await t.pumpWidget(const SizedBox.shrink());
    });
  }
}
