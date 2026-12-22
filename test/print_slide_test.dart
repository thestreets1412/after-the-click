import 'package:after_the_click/src/print_back.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
    'Print slide follows page direction and respects reduced motion',
    (t) async {
      Future<void> show(int i, {bool reduced = false}) => t.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(disableAnimations: reduced),
            child: Center(
              child: PrintSlide(
                index: i,
                child: SizedBox(
                  width: 200,
                  height: 200,
                  child: Text('print $i'),
                ),
              ),
            ),
          ),
        ),
      );
      await show(0);
      final resting = t.getTopLeft(find.text('print 0')).dx;
      await show(1);
      await t.pump(const Duration(milliseconds: 90));
      expect(t.getTopLeft(find.text('print 0')).dx, lessThan(resting));
      expect(t.getTopLeft(find.text('print 1')).dx, greaterThan(resting));
      await t.pumpAndSettle();
      expect(find.text('print 0'), findsNothing);
      await show(0);
      await t.pump(const Duration(milliseconds: 90));
      expect(t.getTopLeft(find.text('print 0')).dx, lessThan(resting));
      expect(t.getTopLeft(find.text('print 1')).dx, greaterThan(resting));
      await t.pumpAndSettle();
      await show(1, reduced: true);
      expect(find.text('print 0'), findsNothing);
      expect(t.getTopLeft(find.text('print 1')).dx, resting);
    },
  );

  testWidgets(
    'Full screen hides controls on tap and restores them on a second single tap',
    (t) async {
      await t.pumpWidget(
        const MaterialApp(
          home: FullPrint(
            front: ColoredBox(color: Colors.white),
            back: Text('note'),
            showBack: false,
            index: 0,
            count: 1,
            frame: 1,
          ),
        ),
      );
      expect(find.text('1 / 1'), findsOneWidget);
      await t.tap(find.byType(InteractiveViewer));
      await t.pump(const Duration(milliseconds: 400));
      await t.pumpAndSettle();
      expect(find.byIcon(Icons.close), findsNothing);
      await t.tap(find.byType(InteractiveViewer));
      await t.pump(const Duration(milliseconds: 400));
      await t.pumpAndSettle();
      expect(find.byIcon(Icons.close), findsOneWidget);
    },
  );
}
