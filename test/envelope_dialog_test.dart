import 'package:after_the_click/src/envelope_dialog.dart';
import 'package:after_the_click/src/language.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late DateTime now;
  EnvelopeOrder? result;

  setUp(() {
    now = DateTime(2026, 1, 27, 17, 45);
    language.value = 'en';
    result = null;
  });
  tearDown(() => language.value = 'th');

  Future<void> open(WidgetTester t) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(390, 844);
    addTearDown(t.view.reset);
    await t.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                result = await showDialog<EnvelopeOrder>(
                  context: context,
                  builder: (_) => EnvelopeDialog(
                    count: 5,
                    delay: '2 minutes',
                    time: Clock(() => now),
                  ),
                );
              },
              child: const Text('Start'),
            ),
          ),
        ),
      ),
    );
    await t.tap(find.text('Start'));
    await t.pumpAndSettle();
    expect(find.textContaining('7 unused frames'), findsOneWidget);
    await t.tap(find.byKey(const Key('schedule-envelope')));
    await t.pumpAndSettle();
  }

  testWidgets('M8 sends a local calendar date as UTC with a trimmed letter', (
    t,
  ) async {
    await open(t);
    expect(find.textContaining('device clock'), findsOneWidget);
    await t.enterText(
      find.byKey(const Key('letter-to-self')),
      '   Dear me\nสวัสดี   ',
    );
    await t.pumpAndSettle();
    await t.tap(find.text('Send to lab'));
    await t.pumpAndSettle();
    expect(result!.letter, 'Dear me\nสวัสดี');
    expect(result!.openAtUtc, DateTime(2026, 2, 3, 9).toUtc());
    expect(result!.openAtUtc!.isUtc, isTrue);
  });

  testWidgets(
    'M8 expired date cannot submit and switching off omits the draft',
    (t) async {
      await open(t);
      await t.enterText(find.byKey(const Key('letter-to-self')), 'draft');
      now = DateTime(2026, 2, 4);
      await t.tap(find.text('Send to lab'));
      await t.pumpAndSettle();
      expect(find.textContaining('future date and time'), findsOneWidget);
      expect(result, isNull);
      final toggle = find.byKey(const Key('schedule-envelope'));
      await t.ensureVisible(toggle);
      await t.pumpAndSettle();
      await t.tap(toggle);
      await t.pumpAndSettle();
      await t.tap(find.text('Send to lab'));
      await t.pumpAndSettle();
      expect(result!.openAtUtc, isNull);
      expect(result!.letter, isEmpty);
    },
  );
}
