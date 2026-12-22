import 'dart:async';

import 'package:after_the_click/src/camera_app.dart';
import 'package:after_the_click/src/camera_device.dart';
import 'package:after_the_click/src/domain.dart';
import 'package:after_the_click/src/lab.dart';
import 'package:clock/clock.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

class _Device implements CameraDevice, FocusDevice, LensControls {
  @override
  bool frontFacing = false;
  @override
  bool canSwitch = true;
  @override
  bool get flashAvailable => !frontFacing;
  @override
  String flashMode = 'off';

  @override
  Future<void> switchLens() async {
    frontFacing = !frontFacing;
    flashMode = 'off';
  }

  @override
  Future<void> setFlash(String mode) async {
    if (!flashAvailable) throw StateError('Flash unavailable');
    flashMode = mode;
  }

  @override
  bool manualFocus = false;
  Offset? spot;
  double? position;
  @override
  Future<void> focusAt(Offset? point) async {
    spot = point;
  }

  @override
  Future<void> focusLens(double? value) async {
    position = value;
  }

  bool denied = false;
  Completer<void>? permission;
  int starts = 0, stops = 0, shots = 0;
  late final gate = Completer<Uint8List>();

  @override
  Future<void> start() async {
    starts++;
    await permission?.future;
    if (denied) throw const CameraPermissionDenied();
  }

  @override
  Future<void> stop() async {
    stops++;
  }

  @override
  Future<void> openSettings() async {
    denied = false;
  }

  @override
  Widget preview() => const Text('live');

  @override
  Future<Uint8List> takePhoto() async {
    shots++;
    return gate.future;
  }
}

void main() {
  late _Device camera;
  late List<Roll> rolls;
  late List<String> tokens;
  late List<Uint8List> images;
  late bool noSpace;
  late bool lostReply;
  late CameraStore store;
  final shutter = find.byTooltip('ถ่ายรูป');
  setUp(() {
    camera = _Device();
    rolls = [];
    tokens = [];
    images = [];
    noSpace = lostReply = false;
    store = (
      rolls: () async => rolls.toList(),
      start: () async {
        final roll = Roll(
          id: '${rolls.length}',
          state: RollState.shooting,
          count: 0,
        );
        rolls.add(roll);
        return roll;
      },
      capture: (id, token, bytes) async {
        tokens.add(token);
        images.add(bytes);
        if (noSpace) throw StateError('full');
        rolls.last = rolls.last.capture();
        if (lostReply) throw StateError('interrupted');
      },
      status: (token) async =>
          lostReply && tokens.contains(token) ? OperationStatus.done : null,
      submit: (id) async {
        rolls.last = rolls.last.submit(Clock.fixed(DateTime.utc(2026)));
      },
    );
  });

  Future<void> launch(WidgetTester t) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(390, 844);
    addTearDown(t.view.reset);
    await t.pumpWidget(CameraApp.withStore(camera: camera, store: store));
    await t.pumpAndSettle();
  }

  Future<void> tap(WidgetTester t, String label) async {
    final button = find.text(label);
    await t.ensureVisible(button);
    await t.tap(button);
    await t.pumpAndSettle();
  }

  Future<void> tapTab(WidgetTester t, int index) async {
    await t.tap(find.byKey(ValueKey('nav-$index')));
    await t.pumpAndSettle();
  }

  Future<void> background(WidgetTester t) async {
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await t.pump();
    expect(find.text('live'), findsNothing);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await t.pumpAndSettle();
  }

  testWidgets('M7 volume shutter ignores repeats and open menus', (t) async {
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await launch(t);
    await tap(t, 'เริ่มม้วนใหม่');
    Future<void> press() async {
      await t.binding.defaultBinaryMessenger.handlePlatformMessage(
        'after_the_click/shutter',
        const StandardMethodCodec().encodeMethodCall(const MethodCall('press')),
        (_) {},
      );
      await t.pump();
    }

    await t.tap(find.byTooltip('ตั้งเวลา'));
    await t.pumpAndSettle();
    await press();
    expect(camera.shots, 0);
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    await press();
    await press();
    expect(camera.shots, 1);
    camera.gate.complete(Uint8List(1));
    await t.pumpAndSettle();
    await press();
    expect(camera.shots, 1);
    expect(rolls.single.count, 1);
  });

  Future<void> startTimer(WidgetTester t) async {
    await launch(t);
    await tap(t, 'เริ่มม้วนใหม่');
    await t.tap(find.byTooltip('ตั้งเวลา'));
    await t.pumpAndSettle();
    await tap(t, '3 วินาที');
    await t.tap(shutter);
    await t.pump(const Duration(seconds: 1));
    expect(camera.shots, 0);
  }

  testWidgets('M7 cancelling the self-timer leaves the roll untouched', (
    t,
  ) async {
    await startTimer(t);
    await t.tap(find.byTooltip('ยกเลิกตั้งเวลา'));
    await t.pump(const Duration(seconds: 4));
    expect(camera.shots, 0);
    expect(rolls.single.count, 0);
    expect(shutter, findsOneWidget);
  });

  testWidgets('M7 leaving the foreground cancels the countdown', (t) async {
    await startTimer(t);
    await background(t);
    await t.pump(const Duration(seconds: 4));
    expect(camera.shots, 0);
    expect(rolls.single.count, 0);
    expect(shutter, findsOneWidget);
  });

  testWidgets('M7 rotating during countdown captures only one frame', (
    t,
  ) async {
    await startTimer(t);
    t.view.physicalSize = const Size(844, 390);
    await t.pump();
    await t.pump(const Duration(seconds: 2));
    expect(camera.shots, 1);
    t.view.physicalSize = const Size(390, 844);
    await t.pump();
    camera.gate.complete(Uint8List(1));
    await t.pumpAndSettle();
    await t.pump(const Duration(seconds: 4));
    expect(camera.shots, 1);
    expect(tokens, hasLength(1));
    expect(rolls.single.count, 1);
  });

  testWidgets('M7 camera switch hides unsupported flash and preserves film', (
    t,
  ) async {
    await launch(t);
    await tap(t, 'เริ่มม้วนใหม่');
    await t.tap(find.byTooltip('แฟลช'));
    await t.pumpAndSettle();
    await tap(t, 'อัตโนมัติ');
    expect(camera.flashMode, 'auto');
    await t.tap(find.byTooltip('ใช้กล้องหน้า'));
    await t.pumpAndSettle();
    expect(camera.frontFacing, isTrue);
    expect(find.byTooltip('แฟลช'), findsNothing);
    expect(shutter.hitTestable(), findsOneWidget);
    await t.tap(find.byTooltip('ใช้กล้องหลัง'));
    await t.pumpAndSettle();
    expect(camera.frontFacing, isFalse);
    expect(find.byTooltip('แฟลช'), findsOneWidget);
    expect(camera.shots, 0);
    expect(rolls.single.count, 0);
  });

  testWidgets('A01 warning, denial, lab, settings and resume', (t) async {
    camera.denied = true;
    await launch(t);
    expect(find.textContaining('ถอนแอป'), findsOneWidget);
    expect(camera.starts, 0);
    await tap(t, 'เริ่มม้วนใหม่');
    expect(shutter, findsNothing);
    await tapTab(t, 1);
    expect(find.text('ยังไม่มีม้วนที่ส่งล้าง'), findsOneWidget);
    await tapTab(t, 2);
    await tap(t, 'เปิดกล้อง');
    await tap(t, 'เปิดการตั้งค่า');
    await background(t);
    expect(shutter, findsOneWidget);
    await background(t);
    expect(camera.stops, greaterThanOrEqualTo(2));
    expect(find.text('live'), findsOneWidget);
    expect(rolls.single.count, 0);
  });

  testWidgets('landscape keeps the film controls beside the scene', (t) async {
    await launch(t);
    t.view.physicalSize = const Size(640, 320);
    await t.pumpAndSettle();
    final load = find.text('เริ่มม้วนใหม่');
    expect(
      t.getCenter(load).dx,
      greaterThan(t.getCenter(find.text('After the Click')).dx),
    );
    await tap(t, 'เริ่มม้วนใหม่');
    expect(find.text('Original').hitTestable(), findsOneWidget);
    await t.tap(find.byTooltip('เพิ่มความสว่าง'));
    await t.pump();
    expect(find.text('EV +1'), findsOneWidget);
    await tap(t, 'Original');
    await tap(t, 'Noir');
    t.view.physicalSize = const Size(390, 844);
    await t.pumpAndSettle();
    expect(find.text('Noir'), findsOneWidget);
    expect(camera.starts, 1);
  });

  testWidgets('A01 landscape shutter is visible beside preview', (t) async {
    await launch(t);
    await tap(t, 'เริ่มม้วนใหม่');
    t.view.physicalSize = const Size(640, 320);
    await t.pumpAndSettle();
    expect(shutter.hitTestable(), findsOneWidget);
    expect(
      t.getCenter(shutter).dx,
      greaterThan(t.getCenter(find.text('live')).dx),
    );
    expect(find.text('0/12'), findsOneWidget);
  });

  for (final denied in [true, false]) {
    testWidgets('A01 resume before permission completes, denied=$denied', (
      t,
    ) async {
      camera.denied = denied;
      camera.permission = Completer<void>();
      await launch(t);
      await t.tap(find.text('เริ่มม้วนใหม่'));
      await t.pump();
      expect(camera.starts, 1);
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await t.pump();
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await t.pump();
      expect(shutter, findsNothing);
      expect(camera.starts, 1);
      camera.permission!.complete();
      await t.pumpAndSettle();
      expect(camera.stops, 1);
      expect(camera.starts, denied ? 1 : 2);
      expect(shutter, denied ? findsNothing : findsOneWidget);
      expect(
        find.text('เปิดการตั้งค่า'),
        denied ? findsOneWidget : findsNothing,
      );
      expect(rolls.single.count, 0);
    });
  }

  testWidgets('A02 resume at 11, two taps, one commit, no preview on full', (
    t,
  ) async {
    rolls.add(Roll(id: 'a', state: RollState.shooting, count: 11));
    await launch(t);
    await tap(t, 'ถ่ายต่อ');
    await t.tap(shutter);
    await t.tap(shutter);
    expect(camera.shots, 1);
    expect(find.text('11/12'), findsOneWidget);
    camera.gate.complete(Uint8List(1));
    await t.pumpAndSettle();
    expect(find.text('12/12'), findsOneWidget);
    expect(shutter, findsNothing);
    expect(find.text('live'), findsNothing);
    expect(tokens, hasLength(1));
  });

  testWidgets('A03 cancel, confirm partial roll and start next', (t) async {
    rolls.add(Roll(id: 'a', state: RollState.shooting, count: 3));
    await launch(t);
    await tap(t, 'ส่งล้าง');
    expect(find.textContaining('9 ช่องจะใช้ไม่ได้อีก'), findsOneWidget);
    await tap(t, 'ยกเลิก');
    expect(rolls.single.state, RollState.shooting);
    await tap(t, 'ส่งล้าง');
    await tap(t, 'ยืนยันส่งล้าง');
    expect(find.textContaining('กำลังล้าง'), findsOneWidget);
    expect(rolls.single.state, RollState.developing);
    await tapTab(t, 2);
    await tap(t, 'เริ่มม้วนใหม่');
    expect(rolls, hasLength(2));
    expect(rolls.last.count, 0);
  });

  testWidgets('film picker, light and manual winding between frames', (
    t,
  ) async {
    camera.gate.complete(Uint8List(1));
    await launch(t);
    await tap(t, 'เริ่มม้วนใหม่');
    await tap(t, 'Original');
    await tap(t, 'Noir');
    expect(find.text('Noir'), findsOneWidget);
    await t.tap(find.byTooltip('เพิ่มความสว่าง'));
    await t.pump();
    await t.tap(shutter);
    await t.pumpAndSettle();
    expect(shutter, findsNothing);
    expect(find.text('1/12'), findsOneWidget);
    await t.tap(find.byTooltip('ขึ้นฟิล์ม'));
    await t.pumpAndSettle();
    expect(shutter, findsOneWidget);
    expect(camera.shots, 1);
    await t.tap(shutter);
    await t.pumpAndSettle();
    expect(find.text('2/12'), findsOneWidget);
  });

  testWidgets('focus uses viewfinder coordinates and returns to autofocus', (
    t,
  ) async {
    camera.manualFocus = true;
    await launch(t);
    await tap(t, 'เริ่มม้วนใหม่');
    await t.tap(find.text('live'));
    await t.pumpAndSettle();
    expect(camera.spot!.dx, closeTo(.5, .01));
    expect(camera.spot!.dy, closeTo(.5, .01));
    await tap(t, 'AF  /  MF');
    expect(camera.position, .5);
    t.view.physicalSize = const Size(540, 300);
    await t.pumpAndSettle();
    expect(find.text('กลับ AF').hitTestable(), findsOneWidget);
    await tap(t, 'กลับ AF');
    expect(camera.position, isNull);
  });
  for (final committed in [false, true]) {
    testWidgets('A08/A09 retry with same image, committed=$committed', (
      t,
    ) async {
      noSpace = !committed;
      lostReply = committed;
      camera.gate.complete(Uint8List(1));
      await launch(t);
      await tap(t, 'เริ่มม้วนใหม่');
      final beforeFailure = camera.stops;
      await t.tap(shutter);
      await t.pumpAndSettle();
      expect(camera.stops, beforeFailure + 1);
      expect(find.text('live'), findsNothing);
      await background(t);
      noSpace = false;
      await tap(t, 'ลองบันทึกอีกครั้ง');
      expect(find.text('1/12'), findsOneWidget);
      expect(tokens, hasLength(committed ? 1 : 2));
      expect(tokens.toSet(), hasLength(1));
      expect(images.last, same(images.first));
      expect(camera.shots, 1);
    });
  }
}
