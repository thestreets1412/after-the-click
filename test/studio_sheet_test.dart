import 'package:after_the_click/src/export_print.dart';
import 'package:after_the_click/src/seven_date.dart';
import 'package:after_the_click/src/shooting_controls.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> launch(WidgetTester t, Widget child) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(320, 600);
    addTearDown(t.view.reset);
    await t.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(1.25)),
          child: child!,
        ),
        home: Scaffold(body: Center(child: child)),
      ),
    );
  }

  testWidgets(
    'Date tray shows both era samples and commits only on selection',
    (t) async {
      String? selected;
      await launch(
        t,
        ShootingControls(
          seconds: 0,
          grid: false,
          flash: 'off',
          front: false,
          stamp: 'off',
          enabled: true,
          onTimer: (_) {},
          onFlash: (_) {},
          onSwitch: () {},
          onGrid: () {},
          onStamp: (v) => selected = v,
        ),
      );
      await t.tap(find.byTooltip('ตราวันที่'));
      await t.pumpAndSettle();
      final examples = t
          .widgetList<SevenDate>(find.byType(SevenDate))
          .map((s) => s.text)
          .toList();
      expect(examples, hasLength(2));
      expect(examples.first, isNot(examples.last));
      expect(selected, isNull);
      await t.ensureVisible(find.text('พ.ศ.'));
      await t.tap(find.text('พ.ศ.'));
      await t.pumpAndSettle();
      expect(selected, 'be');
    },
  );

  testWidgets('PNG sheet guards private options and returns chosen format', (
    t,
  ) async {
    var hasNotes = false;
    PrintExport? result;
    await launch(
      t,
      Builder(
        builder: (context) => TextButton(
          onPressed: () async {
            result = await chooseExport(context, hasNotes: hasNotes);
          },
          child: const Text('PNG'),
        ),
      ),
    );
    await t.tap(find.text('PNG'));
    await t.pumpAndSettle();
    expect(find.text('รวมข้อความส่วนตัว'), findsNothing);
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(result, isNull);
    hasNotes = true;
    await t.tap(find.text('PNG'));
    await t.pumpAndSettle();
    expect(find.text('รวมข้อความส่วนตัว'), findsOneWidget);
    final both = find.text('หน้าและหลังวางคู่กัน');
    await t.ensureVisible(both);
    await t.pumpAndSettle();
    await t.tap(both);
    await t.pumpAndSettle();
    expect(result, PrintExport.both);
  });
}
