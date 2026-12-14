import 'package:after_the_click/src/domain.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final start = DateTime.utc(2026, 2, 1, 10);
  final due = DateTime.utc(2026, 2, 3, 10);
  final submitted = Clock.fixed(start);
  final deadline = Clock.fixed(due);
  final before = Clock.fixed(due.subtract(const Duration(seconds: 1)));
  final after = Clock.fixed(due.add(const Duration(days: 5)));
  final empty = Roll(id: 'roll', state: RollState.shooting, count: 0);
  final three = empty.capture().capture().capture();

  test('M0-01: three frames survive a day, cancel, submit, claim and open', () {
    final resumed = three.refresh(submitted);
    expect(resumed.count, 3);
    expect(resumed.visible, isFalse);
    // Cancelling confirmation sends no command. Shooting is still possible.
    expect(resumed.capture().count, 4);
    expect(resumed.count, 3);
    final lab = resumed.submit(submitted);
    expect(lab.submittedAtUtc, start);
    expect(lab.readyAtUtc, due);
    expect(lab.refresh(before), same(lab));
    final ready = lab.refresh(deadline);
    expect(ready.state, RollState.ready);
    expect(ready.open, throwsStateError);
    final sealed = ready.claim();
    expect(sealed.state, RollState.sealed);
    for (final roll in [three, lab, ready, sealed]) {
      expect(roll.visible, isFalse);
    }
    final opened = sealed.open();
    expect(opened.visible, isTrue);
    expect(opened.state, RollState.opened);
    expect(opened.id, three.id);
    expect(opened.count, 3);
    expect(opened.submittedAtUtc, start);
    expect(opened.readyAtUtc, due);
  });

  test('A02: only the twelfth exposure closes the shutter', () {
    var roll = empty;
    for (var i = 1; i <= 12; i++) {
      expect(roll.state, RollState.shooting);
      roll = roll.capture();
      expect(roll.count, i);
    }
    expect(roll.state, RollState.full);
    expect(roll.capture, throwsStateError);
    expect(roll.refresh(after), same(roll));
    expect(roll.readyAtUtc, isNull);
    expect(roll.claim, throwsStateError);
    expect(roll.open, throwsStateError);
  });

  test('A03: empty and unsubmitted rolls cannot be collected or opened', () {
    expect(() => empty.submit(submitted), throwsStateError);
    for (final roll in [empty, three]) {
      expect(roll.claim, throwsStateError);
      expect(roll.open, throwsStateError);
    }
  });

  for (final n in [1, 3, 11, 12]) {
    test('A03: submit $n frames only once and reject further captures', () {
      var roll = empty;
      for (var i = 0; i < n; i++) {
        roll = roll.capture();
      }
      final lab = roll.submit(submitted);
      expect(lab.count, n);
      expect(lab.state, RollState.developing);
      expect(
        lab.submit(Clock.fixed(start.add(const Duration(seconds: 1)))),
        same(lab),
      );
      expect(lab.readyAtUtc, due);
      expect(lab.capture, throwsStateError);
      expect(lab.claim, throwsStateError);
      expect(lab.open, throwsStateError);
    });
  }

  test('A04: UTC deadline keeps subsecond precision and ignores offsets', () {
    final instant = DateTime.parse('2026-02-01T17:00:00.123456+07:00');
    final lab = three.submit(Clock.fixed(instant.toLocal()));
    expect(lab.submittedAtUtc!.isUtc, isTrue);
    expect(lab.readyAtUtc!.isUtc, isTrue);
    expect(lab.readyAtUtc, DateTime.utc(2026, 2, 3, 10, 0, 0, 123, 456));
    final early = Clock.fixed(
      DateTime.parse('2026-02-03T05:00:00.123455-05:00'),
    );
    expect(lab.refresh(early), same(lab));
    final exact = Clock.fixed(
      DateTime.parse('2026-02-03T05:00:00.123456-05:00'),
    );
    expect(lab.refresh(exact).state, RollState.ready);
  });

  test(
    'A04: late refresh, clock rollback and retries cannot regress state',
    () {
      final ready = three.submit(submitted).refresh(after);
      final sealed = ready.claim();
      final opened = sealed.open();
      for (final roll in [ready, sealed, opened]) {
        expect(roll.refresh(before), same(roll));
        expect(roll.refresh(after), same(roll));
        expect(roll.submit(after), same(roll));
        expect(roll.capture, throwsStateError);
      }
      expect(sealed.claim(), same(sealed));
      expect(opened.claim(), same(opened));
      expect(opened.open(), same(opened));
    },
  );

  test('invalid stored counts or inconsistent lab timestamps fail closed', () {
    Roll load(RollState state, int count, [DateTime? sent, DateTime? ready]) =>
        Roll(
          id: 'roll',
          state: state,
          count: count,
          submittedAtUtc: sent,
          readyAtUtc: ready,
        );
    expect(() => load(RollState.shooting, -1), throwsStateError);
    expect(() => load(RollState.shooting, 12), throwsStateError);
    expect(() => load(RollState.full, 11), throwsStateError);
    expect(() => load(RollState.full, 12, start, due), throwsStateError);
    expect(() => load(RollState.shooting, 3, start), throwsStateError);
    expect(() => load(RollState.developing, 0, start, due), throwsStateError);
    expect(() => load(RollState.developing, 1, start), throwsStateError);
    expect(() => load(RollState.ready, 1, null, due), throwsStateError);
    expect(() => load(RollState.sealed, 13, start, due), throwsStateError);
    expect(() => load(RollState.opened, 1, start, start), throwsStateError);
  });
}
