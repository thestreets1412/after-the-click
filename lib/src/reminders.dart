import 'dart:async';

import 'package:flutter/services.dart';

import 'domain.dart';
import 'language.dart';

/// Android reminders are optional. A tap is only a navigation hint; the
/// destination must always reload the roll and enforce the current state.
class Reminders {
  Reminders() {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'tap' && call.arguments is String) {
        _taps.add(call.arguments as String);
      }
    });
  }

  static const _channel = MethodChannel('after_the_click/reminders');
  final _taps = StreamController<String>.broadcast();

  Stream<String> get taps => _taps.stream;

  Future<String?> initialRoll() => _channel.invokeMethod<String>('initialRoll');

  Future<bool> enabled() async =>
      await _channel.invokeMethod<bool>('enabled') ?? false;

  Future<bool> setEnabled(bool value) async =>
      await _channel.invokeMethod<bool>('setEnabled', value) ?? false;

  Future<void> sync(List<Roll> rolls) => _channel.invokeMethod<void>('sync', {
    // Reserved metadata key, outside the 32-digit roll ID namespace.
    if (isEnglish) '_english': 1,
    for (final roll in rolls)
      if (roll.state == RollState.developing)
        roll.id: (roll.readyAtUtc!.microsecondsSinceEpoch + 999) ~/ 1000,
  });

  void dispose() {
    _channel.setMethodCallHandler(null);
    unawaited(_taps.close());
  }
}
