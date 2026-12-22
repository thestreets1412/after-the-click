import 'package:after_the_click/src/welcome.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('sample print keeps its page and side across rotation', (
    t,
  ) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(640, 320);
    addTearDown(t.view.reset);
    await t.pumpWidget(
      MaterialApp(
        home: WelcomePage(english: true, onLanguage: () {}, onDone: () {}),
      ),
    );
    await t.tap(find.byKey(const Key('welcome-open')));
    await t.pumpAndSettle();
    final prints = find.byType(PageView);
    final flip = find.byKey(const Key('welcome-flip'));
    expect(t.getCenter(prints).dx, lessThan(t.getCenter(flip).dx));
    await t.drag(prints, const Offset(-235, 0));
    await t.pumpAndSettle();
    await t.tap(flip);
    await t.pumpAndSettle();
    expect(find.textContaining('By the lake'), findsOneWidget);
    t.view.physicalSize = const Size(360, 720);
    await t.pumpAndSettle();
    expect(find.textContaining('By the lake'), findsOneWidget);
    expect(find.text('Show front'), findsOneWidget);
    expect(t.widget<PageView>(prints).controller!.page, closeTo(1, .01));
  });
}
