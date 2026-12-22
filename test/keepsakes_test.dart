import 'dart:io';

import 'package:after_the_click/after_the_click.dart';
import 'package:after_the_click/src/negative_strip.dart';
import 'package:after_the_click/src/print_back.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  late Directory root;
  late LocalLab lab;
  late String id;
  late DateTime now;
  Future<LocalLab> open() => LocalLab.open(root, clock: Clock(() => now));
  setUp(() async {
    root = await Directory.systemTemp.createTemp('keepsakes-');
    now = DateTime.utc(2026);
    lab = await open();
    id = (await lab.startRoll()).id;
    for (var i = 1; i <= 2; i++) {
      await lab.capture(
        id,
        'shot-$i',
        img.encodePng(
          img.Image(width: 3, height: 2)..setPixelRgb(0, 0, i, 0, 0),
        ),
      );
    }
    await lab.submit(id);
  });
  tearDown(() async {
    await lab.close();
    await root.delete(recursive: true);
  });

  Future<void> develop() async {
    now = now.add(Roll.developmentTime);
    await lab.claim(id);
    await lab.openEnvelope(id);
  }

  test(
    'v2 upgrade preserves pending deadlines and adds blank metadata',
    () async {
      final before = await lab.roll(id);
      await lab.close();
      final db = sqlite3.open('${root.path}/lab.sqlite');
      db.execute(
        'DROP TABLE camera_cabinet; DROP TABLE bangkok_rolls; DROP TABLE bangkok_covers; DROP TABLE book_slots; DROP TABLE book_pages; ALTER TABLE rolls DROP COLUMN open_at_us',
      );
      db.execute('ALTER TABLE rolls DROP COLUMN letter');
      db.execute('ALTER TABLE albums DROP COLUMN memory_excluded');
      db.execute('ALTER TABLE rolls DROP COLUMN label');
      db.execute('ALTER TABLE prints DROP COLUMN design');
      db.execute(
        'DROP TABLE supplies; DROP TABLE transfers; DROP TABLE transfer_keys;',
      );
      db.userVersion = 2;
      db.close();
      lab = await open();
      final r = await lab.roll(id);
      expect(r.readyAtUtc, before.readyAtUtc);
      expect(r.label, isEmpty);
      await develop();
      expect(await lab.printDesign((await lab.prints(id)).first.id), isEmpty);
    },
  );

  test(
    'strip requires both an opened envelope and retained negative',
    () async {
      await lab.nameRoll(id, '  บ้านยาย  ');
      await expectLater(lab.negativeFrame(id, 1), throwsStateError);
      now = now.add(Roll.developmentTime);
      await lab.claim(id);
      await expectLater(lab.negativeFrame(id, 1), throwsStateError);
      await lab.openEnvelope(id);
      final first = (await lab.prints(id)).first;
      await lab.discardPrint(first.id);
      expect(
        img.decodePng(await lab.negativeFrame(id, 1))!.getPixel(0, 0).r,
        1,
      );
      await lab.close();
      lab = await open();
      expect((await lab.roll(id)).label, 'บ้านยาย');
      await lab.discardNegative(id);
      await expectLater(lab.negativeFrame(id, 1), throwsStateError);
    },
  );

  test('album confirmation protects moved prints and shared assets', () async {
    await develop();
    final a = await lab.createAlbum('A');
    await lab.renameAlbum(a, '  ทริป  ');
    expect((await lab.albums()).single.title, 'ทริป');
    final prints = await lab.prints(id);
    final p = prints.first.id, q = prints.last.id;
    await lab.reprint(id, 1, 'extra');
    final copy = (await lab.prints(id))
        .firstWhere((e) => e.ordinal == 1 && e.id != p);
    await lab.saveBack(q, 'คิดถึง', BackDesign().encode());
    await lab.move(q, a);
    await lab.move(q, null);
    await lab.move(p, a);
    await expectLater(lab.discardAlbum(a, {q}), throwsStateError);
    expect((await lab.albumPrints(a)).single.print.id, p);
    await lab.discardAlbum(a, {p});
    await lab.close();
    lab = await open();
    expect(await lab.albums(), isEmpty);
    await expectLater(lab.readPrint(p), throwsStateError);
    expect(await lab.readPrint(copy.id), isNotEmpty);
    expect(await lab.printDesign(copy.id), isEmpty);
    expect(await lab.printDesign(q), isNotEmpty);
    expect(await lab.canReprint(id), isTrue);
  });

  testWidgets('strip unrolls and can swipe and step back', (t) async {
    await t.runAsync(develop);
    final roll = await t.runAsync(() => lab.roll(id));
    await t.pumpWidget(
      MaterialApp(
        home: NegativeStrip(lab: lab, roll: roll!, number: 1),
      ),
    );
    Future<void> finish() async {
      for (var i = 0; i < 55; i++) {
        await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 30)),
        );
        await t.pump(const Duration(milliseconds: 100));
        if (i > 9 &&
            find.byType(CircularProgressIndicator).evaluate().isEmpty) {
          break;
        }
      }
    }

    await finish();
    expect(find.textContaining('1 / 2'), findsOneWidget);
    await t.drag(find.byType(PageView), const Offset(-450, 0));
    await finish();
    expect(find.textContaining('2 / 2'), findsOneWidget);
    await t.tap(find.byTooltip('เฟรมก่อนหน้า'));
    await finish();
    expect(find.textContaining('1 / 2'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('handwriting, eraser, redo, font and alignment persist', (
    t,
  ) async {
    await t.runAsync(develop);
    final prints = await t.runAsync(() => lab.prints(id));
    final print = prints!.first;
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(390, 844);
    addTearDown(t.view.reset);
    await t.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (ctx) => TextButton(
            onPressed: () => Navigator.push<void>(
              ctx,
              MaterialPageRoute(
                builder: (_) =>
                    BackEditor(lab: lab, print: print, initial: BackDesign()),
              ),
            ),
            child: const Text('edit'),
          ),
        ),
      ),
    );
    Future<void> tap(Finder f) async {
      await t.ensureVisible(f);
      await t.tap(f);
      await t.pumpAndSettle();
    }

    await tap(find.text('edit'));
    await t.enterText(find.byType(TextField), 'วันฝนตก');
    await tap(find.text('กข Charm'));
    for (final action in ['ตัวหนา', 'ตัวเอียง', 'ชิดขวา', 'เพิ่มขนาด']) {
      await tap(find.byTooltip(action));
    }
    await tap(find.text('ลายมือ'));
    final pad = find.byKey(const ValueKey('writing-pad'));
    await tap(find.byTooltip('น้ำเงิน'));
    await t.drag(pad, const Offset(60, 30));
    await tap(find.byTooltip('ยางลบ'));
    await t.drag(pad, const Offset(10, 15), kind: PointerDeviceKind.stylus);
    await tap(find.byTooltip('ย้อนกลับหนึ่งเส้น'));
    await tap(find.byTooltip('ทำซ้ำ'));
    await t.tap(find.text('บันทึก'));
    for (
      var i = 0;
      i < 40 && find.byType(BackEditor).evaluate().isNotEmpty;
      i++
    ) {
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 30)),
      );
      await t.pump(const Duration(milliseconds: 100));
    }
    expect(find.byType(BackEditor), findsNothing);
    await t.runAsync(() async {
      final design = BackDesign.decode(await lab.printDesign(print.id));
      expect(design.strokes, hasLength(2));
      expect(design.strokes.last.first, 0);
      expect(design.font, 'Charm');
      expect(design.bold && design.italic, isTrue);
      expect(design.size, 21);
      expect(design.align, TextAlign.right);
      expect((await lab.prints(id)).first.note, 'วันฝนตก');
    });
    await t.pumpAndSettle();
  });
}
