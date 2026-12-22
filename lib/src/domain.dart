import 'package:clock/clock.dart';

enum RollState { shooting, full, developing, ready, sealed, opened }

/// A snapshot of one roll. [count] is the number of committed exposures,
/// independent of how many prints or negatives are still kept.
final class Roll {
  Roll({
    required this.id,
    required this.state,
    required this.count,
    this.quickDevelopment = false,
    this.bangkok = false,
    this.label = '',
    DateTime? openAtUtc,
    this.letter = '',
    DateTime? submittedAtUtc,
    DateTime? readyAtUtc,
  }) : openAtUtc = openAtUtc?.toUtc(),
       submittedAtUtc = submittedAtUtc?.toUtc(),
       storedDeadline = readyAtUtc?.toUtc() {
    if (openAtUtc != null &&
        (submittedAtUtc == null || !openAtUtc.isAfter(submittedAtUtc))) {
      throw StateError('Invalid envelope date');
    }
    final validCount = switch (state) {
      RollState.shooting => count >= 0 && count < exposures,
      RollState.full => count == exposures,
      _ => count > 0 && count <= exposures,
    };
    if (!validCount) throw StateError('Invalid exposure count for roll state');
    if (state == RollState.shooting || state == RollState.full) {
      if (submittedAtUtc != null || readyAtUtc != null) {
        throw StateError('Unsubmitted roll has lab timestamps');
      }
    } else if (submittedAtUtc == null ||
        readyAtUtc == null ||
        readyAtUtc.difference(submittedAtUtc) != developmentTime) {
      throw StateError('Invalid lab timestamps');
    }
  }

  static const exposures = 12;
  static const developmentTime = Duration(hours: 48);

  final String id;
  final String label;
  final RollState state;
  final int count;
  final DateTime? submittedAtUtc;
  final DateTime? openAtUtc;
  final String letter;
  // SQLite keeps the original 48-hour timestamp across build switches.
  final DateTime? storedDeadline;
  final bool quickDevelopment;
  final bool bangkok;
  static const quickTime = Duration(minutes: 2);
  DateTime? get readyAtUtc {
    final developed = quickDevelopment
        ? submittedAtUtc?.add(quickTime)
        : storedDeadline;
    final requested = openAtUtc;
    return requested != null && requested.isAfter(developed!)
        ? requested
        : developed;
  }

  bool get visible => state == RollState.opened;

  Roll capture() {
    if (state != RollState.shooting) {
      throw StateError('Roll cannot accept another exposure');
    }
    final next = count + 1;
    return Roll(
      quickDevelopment: quickDevelopment,
      bangkok: bangkok,
      label: label,
      id: id,
      state: next == exposures ? RollState.full : RollState.shooting,
      count: next,
    );
  }

  Roll submit(Clock clock) {
    if (submittedAtUtc != null) return this;
    if (count == 0) throw StateError('Cannot submit an empty roll');
    final submitted = clock.now().toUtc();
    return Roll(
      quickDevelopment: quickDevelopment,
      bangkok: bangkok,
      label: label,
      id: id,
      state: RollState.developing,
      count: count,
      submittedAtUtc: submitted,
      readyAtUtc: submitted.add(developmentTime),
    );
  }

  Roll refresh(Clock clock) {
    if (state != RollState.developing || clock.now().isBefore(readyAtUtc!)) {
      return this;
    }
    return _advance(RollState.ready);
  }

  /// The caller must reserve a negative slot in the same transaction.
  Roll claim() => switch (state) {
    RollState.ready => _advance(RollState.sealed),
    RollState.sealed || RollState.opened => this,
    _ => throw StateError('Envelope is not ready for collection'),
  };

  /// Commit this transition only alongside a complete set of prints.
  Roll open() => switch (state) {
    RollState.sealed => _advance(RollState.opened),
    RollState.opened => this,
    _ => throw StateError('Collect the envelope before opening it'),
  };

  Roll _advance(RollState next) => Roll(
    id: id,
    state: next,
    count: count,
    submittedAtUtc: submittedAtUtc,
    readyAtUtc: storedDeadline,
    openAtUtc: openAtUtc,
    letter: letter,
    quickDevelopment: quickDevelopment,
    bangkok: bangkok,
    label: label,
  );
}
