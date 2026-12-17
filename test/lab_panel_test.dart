import 'dart:io';

import 'package:after_the_click/after_the_click.dart';
import 'package:after_the_click/src/camera_app.dart';
import 'package:after_the_click/src/camera_device.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('A04/A05/A09 cold reminder, offline claim and retry opening', (
    t,
  ) async {
    late Directory root;
    late LocalLab lab;
    late String id;
    var now = DateTime.utc(2026, 12, 1);
    var free = 1000000;
    await t.runAsync(() async {
      root = await Directory.systemTemp.createTemp('m3-lab-');
      lab = await LocalLab.open(
        root,
        clock: Clock(() => now),
        availableBytes: () async => free,
      );
      id = (await lab.startRoll()).id;
      await lab.capture(
        id,
        'shot',
        img.encodePng(img.Image(width: 4, height: 3)),
      );
      await lab.submit(id);
    });
    const channel = MethodChannel('after_the_click/reminders');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    final calls = <String>[];
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call.method);
      if (call.method == 'initialRoll') return id;
      if (call.method == 'sync') throw PlatformException(code: 'disabled');
      return false;
    });
    addTearDown(() async {
      messenger.setMockMethodCallHandler(channel, null);
      await lab.close();
      await root.delete(recursive: true);
    });
    Future<void> wait(Finder target) async {
      for (var i = 0; i < 150; i++) {
        await t.pump(const Duration(milliseconds: 30));
        if (target.evaluate().isNotEmpty) {
          await t.pump(const Duration(milliseconds: 350));
          return;
        }
        await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 25)),
        );
      }
      expect(target, findsOneWidget);
    }

    Future<void> press(String text) async {
      final f = find.text(text);
      await wait(f);
      await t.ensureVisible(f);
      await t.tap(f);
      await t.pump();
    }

    await t.pumpWidget(CameraApp(camera: AndroidCameraDevice(), lab: lab));
    await wait(find.textContaining('กำลังล้าง'));
    expect(calls, isNot(contains('setEnabled')));
    expect(find.text('รับซอง'), findsNothing);
    expect(find.text('เปิดซอง'), findsNothing);
    now = now.add(const Duration(hours: 48));
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await t.pump();
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await press('รับซอง');
    await wait(find.text('กล่องเนกาทีฟ 1/10 ม้วน'));
    expect(find.byType(Image), findsNothing);
    free = 0;
    await press('เปิดซอง');
    await wait(find.textContaining('กรุณาตรวจพื้นที่ว่าง'));
    await t.runAsync(() async {
      expect((await lab.roll(id)).state, RollState.sealed);
      expect(await lab.negativeRolls(), {id});
    });
    free = 1000000;
    await t.pump(const Duration(seconds: 5));
    await press('เปิดซอง');
    await wait(find.text('พลิกด้านหลัง'));
    await t.runAsync(() async {
      expect((await lab.prints(id)), hasLength(1));
      expect((await lab.roll(id)).state, RollState.opened);
    });
    await t.pumpWidget(const SizedBox.shrink());
  });
}
