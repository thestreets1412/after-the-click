import 'package:after_the_click/src/studio_bar.dart';
import 'package:after_the_click/src/studio_panels.dart';
import 'package:after_the_click/src/studio_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('Moving the navigation rail preserves the active form', (
    t,
  ) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(360, 740);
    addTearDown(t.view.reset);
    StudioTab? picked;
    await t.pumpWidget(
      MaterialApp(
        theme: studioTheme(),
        home: StudioScaffold(
          bar: StudioBar(
            tab: StudioTab.receive,
            hasLibrary: true,
            onSelect: (tab) => picked = tab,
          ),
          child: const StudioPanels(
            summary: [Text('Summary')],
            actions: [TextField()],
          ),
        ),
      ),
    );
    final first = find.byKey(const ValueKey('nav-0'));
    final last = find.byKey(const ValueKey('nav-4'));
    expect(t.getCenter(first).dy, t.getCenter(last).dy);
    final field = find.byType(TextField);
    await t.enterText(field, 'Draft');
    t.view.physicalSize = const Size(740, 360);
    await t.pumpAndSettle();
    expect(find.text('Draft'), findsOneWidget);
    expect(t.getCenter(first).dx, t.getCenter(last).dx);
    expect(
      t.getTopLeft(field).dx,
      greaterThan(t.getTopRight(find.text('Summary')).dx),
    );
    await t.tap(first);
    expect(picked, StudioTab.shop);
    t.view.physicalSize = const Size(568, 270);
    await t.pumpAndSettle();
    await t.ensureVisible(last);
    await t.tap(last);
    expect(picked, StudioTab.receive);
    t.view.physicalSize = const Size(360, 740);
    await t.pumpAndSettle();
    expect(find.text('Draft'), findsOneWidget);
  });
}
