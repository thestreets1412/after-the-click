import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Native inputs are optional. A late key event must never capture on another
/// screen, during a countdown, or after the camera has gone into the background.
class ShutterHardware {
  ShutterHardware(this._onPress) {
    _channel.setMethodCallHandler(_handle);
  }

  static const _channel = MethodChannel('after_the_click/shutter');
  final VoidCallback _onPress;
  bool _armed = false;
  bool _disposed = false;

  Future<void> _handle(MethodCall call) async {
    if (call.method == 'press' &&
        _armed &&
        !_disposed &&
        WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed) {
      _onPress();
    }
  }

  Future<void> _send(String command, Object value) async {
    try {
      await _channel.invokeMethod<void>(command, value);
    } on MissingPluginException {
      // Touch controls still work on platforms without a native bridge.
    } on PlatformException {
      // Optional feedback cannot interrupt a pending capture.
    }
  }

  void arm(bool enabled) {
    if (_disposed || enabled == _armed) return;
    _armed = enabled;
    unawaited(_send('arm', enabled));
  }

  void feedback({
    required bool sound,
    required bool vibration,
    required bool wind,
  }) {
    if (_disposed || (!sound && !vibration)) return;
    unawaited(_send('feedback', {
      'sound': sound,
      'vibration': vibration,
      'wind': wind,
    }));
  }

  void dispose() {
    if (_disposed) return;
    arm(false);
    _disposed = true;
    _channel.setMethodCallHandler(null);
  }
}
