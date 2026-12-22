import 'dart:io';

import 'package:after_the_click/after_the_click.dart';
import 'package:after_the_click/src/contact_sheet.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
    'Contact sheet circles frames and retries only unfinished prints',
    (t) async {
      late Directory root;
      late LocalLab lab;
      late Roll roll;
      var now = DateTime.utc(2026, 1, 1);
      await t.runAsync(() async {
        root = await Directory.systemTemp.createTemp('contact-sheet-');
        lab = await LocalLab.open(root, clock: Clock(() => now));
        final id = (await lab.startRoll()).id;
        for (var i = 1; i <= 3; i++) {
          await lab.capture(
            id,
            'shot$i',
            img.encodePng(img.Image(width: 3, height: 2)),
          );
        }
        await lab.submit(id);
        now = now.add(const Duration(hours: 48));
        await lab.claim(id);
        await lab.openEnvelope(id);
        roll = await lab.roll(id);
      });
      addTearDown(() async {
        await lab.close();
        await root.delete(recursive: true);
      });
      final attempts = <int>[];
      await t.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => Navigator.of(context).push<int>(
                  MaterialPageRoute(
                    builder: (_) => ContactSheet(
                      lab: lab,
                      roll: roll,
                      reprint: (frame) async {
                        attempts.add(frame);
                        if (attempts.length == 2) {
                          throw StateError('temporary failure');
                        }
                      },
                    ),
                  ),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );
      await t.tap(find.text('open'));
      await t.pump();
      for (
        var i = 0;
        i < 120 && find.byType(Image).evaluate().length < 3;
        i++
      ) {
        await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 25)),
        );
        await t.pump(const Duration(milliseconds: 100));
      }
      await t.pump(const Duration(milliseconds: 500));
      expect(find.byType(Image), findsNWidgets(3));
      for (final i in [3, 2, 1, 2]) {
        await t.tap(find.byKey(ValueKey('proof-$i')));
        await t.pump();
      }
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(720, 320);
      addTearDown(t.view.reset);
      await t.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.text('อัดเพิ่ม 2 ใบ'),
        ),
        findsOneWidget,
      );
      await t.tap(find.text('อัดเพิ่ม 2 ใบ'));
      await t.pump();
      await t.pump(const Duration(milliseconds: 500));
      expect(attempts, [1, 3]);
      await t.tap(find.text('อัดเพิ่ม 1 ใบ'));
      await t.pumpAndSettle();
      expect(attempts, [1, 3, 3]);
      expect(find.text('open'), findsOneWidget);
    },
  );
}
