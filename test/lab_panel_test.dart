import 'dart:io';

import 'package:after_the_click/after_the_click.dart';
import 'package:after_the_click/src/camera_app.dart';
import 'package:after_the_click/src/camera_device.dart';
import 'package:after_the_click/src/transfer_page.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';

Future<void> waitForContent(WidgetTester t, Finder target) async {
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

void main() {
  testWidgets(
    'one bottom bar connects all five sections without consuming film',
    (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(320, 700);
      addTearDown(t.view.reset);
      late Directory root;
      late LocalLab lab;
      await t.runAsync(() async {
        root = await Directory.systemTemp.createTemp('nav-test-');
        lab = await LocalLab.open(root);
      });
      const channel = MethodChannel('after_the_click/reminders');
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(
        channel,
        (call) async => call.method == 'enabled' ? false : null,
      );
      addTearDown(() async {
        messenger.setMockMethodCallHandler(channel, null);
        await lab.close();
        await root.delete(recursive: true);
      });
      Finder tab(int i) => find.byKey(ValueKey('nav-$i'));
      Future<void> checkBar() async {
        for (
          var i = 0;
          i < 100 && t.widget<InkWell>(tab(2)).onTap == null;
          i++
        ) {
          await t.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 25)),
          );
          await t.pump();
        }
        expect(t.widget<InkWell>(tab(2)).onTap, isNotNull);
        final y = t.getCenter(tab(2)).dy;
        expect(y, greaterThan(600));
        for (var i = 0; i < 5; i++) {
          expect(tab(i).hitTestable(), findsOneWidget);
          expect(t.getCenter(tab(i)).dy, closeTo(y, 1));
          expect(t.getSize(tab(i)).shortestSide, greaterThanOrEqualTo(48));
        }
      }

      await t.pumpWidget(CameraApp(camera: MobileCameraDevice(), lab: lab));
      await waitForContent(t, find.text('วันนี้อยากเก็บอะไรไว้'));
      await checkBar();
      for (final (index, label) in [
        (0, 'กระเป๋าฟิล์ม'),
        (1, 'ยังไม่มีม้วนที่ส่งล้าง'),
        (2, 'วันนี้อยากเก็บอะไรไว้'),
        (3, 'สร้างอัลบั้ม'),
        (4, 'เปิดรับรูป'),
      ]) {
        await t.tap(tab(index));
        await waitForContent(t, find.text(label));
        await checkBar();
      }
      // Simulate an active Bluetooth session without opening a radio.
      final receiver = t.widget<TransferPage>(find.byType(TransferPage));
      receiver.onConnection!(true);
      await t.tap(tab(1));
      await t.pump();
      expect(find.byType(TransferPage), findsOneWidget);
      expect(find.textContaining('ปิดการเชื่อมต่อก่อน'), findsOneWidget);
      receiver.onConnection!(false);
      await t.binding.handlePopRoute();
      await waitForContent(t, find.text('วันนี้อยากเก็บอะไรไว้'));
      await checkBar();
      await t.pumpWidget(const SizedBox.shrink());
      await t.runAsync(() async {
        expect(await lab.rolls(), isEmpty);
        expect((await lab.inventory()).stock, 2);
      });
    },
  );

  for (final scheduled in [false, true]) {
    testWidgets(
      'A04/A05/A09 cold reminder, offline claim and retry opening (scheduled $scheduled)',
      (t) async {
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
          await lab.submit(
            id,
            openAtUtc: scheduled ? now.add(const Duration(days: 5)) : null,
            letter: scheduled ? 'สวัสดีวันใหม่' : '',
          );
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
        Future<void> press(String text) async {
          final f = find.text(text);
          await waitForContent(t, f);
          await t.ensureVisible(f);
          await t.tap(f);
          await t.pump();
        }

        await t.pumpWidget(CameraApp(camera: MobileCameraDevice(), lab: lab));
        await waitForContent(
          t,
          find.textContaining(scheduled ? 'ฝากไว้ถึง' : 'กำลังล้าง'),
        );
        expect(calls, isNot(contains('setEnabled')));
        expect(find.text('รับซอง'), findsNothing);
        expect(find.text('เปิดซอง'), findsNothing);
        now = now.add(Duration(days: scheduled ? 5 : 2));
        t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
        await t.pump();
        t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
        await press('รับซอง');
        await waitForContent(t, find.text('กล่องเนกาทีฟ 1/10 ม้วน'));
        expect(find.byType(Image), findsNothing);
        expect(find.text('สวัสดีวันใหม่'), findsNothing);
        free = 0;
        await press('เปิดซอง');
        await waitForContent(t, find.textContaining('กรุณาตรวจพื้นที่ว่าง'));
        await t.runAsync(() async {
          expect((await lab.roll(id)).state, RollState.sealed);
          expect(await lab.negativeRolls(), {id});
        });
        free = 1000000;
        await t.pump(const Duration(seconds: 5));
        await press('เปิดซอง');
        if (scheduled) {
          await waitForContent(t, find.text('สวัสดีวันใหม่'));
          await press('อ่านจบแล้ว');
        }
        await waitForContent(t, find.text('พลิกด้านหลัง'));
        await t.runAsync(() async {
          expect((await lab.prints(id)), hasLength(1));
          expect((await lab.roll(id)).state, RollState.opened);
        });
        await t.pumpWidget(const SizedBox.shrink());
      },
    );
  }
}
