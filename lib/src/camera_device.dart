import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:synchronized/synchronized.dart';

abstract interface class CameraDevice {
  Future<void> start();
  Future<void> stop();
  Future<Uint8List> takePhoto();
  Widget preview();
  Future<void> openSettings();
}

class CameraPermissionDenied implements Exception {
  const CameraPermissionDenied();
}

/// The screen starts the camera only while foregrounded and on the camera tab.
/// Serialize release with initialization (including permission dialogs) and
/// image reads so that a resume cannot race a previous controller's disposal.
final class AndroidCameraDevice implements CameraDevice {
  static const _host = MethodChannel('after_the_click/host');
  final _lock = Lock();
  CameraController? _controller;

  @override
  Future<void> start() => _lock.synchronized(() async {
    final current = _controller;
    if (current != null && !current.value.hasError) return;
    _controller = null;
    await current?.dispose();

    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) throw StateError('No camera available');
      final camera = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );
      final controller = CameraController(
        camera,
        // Provisional preset until M2 measurements on the target devices.
        ResolutionPreset.high,
        enableAudio: false,
      );
      try {
        await controller.initialize();
        _controller = controller;
      } catch (_) {
        await controller.dispose();
        rethrow;
      }
    } on CameraException catch (e) {
      if (_permissionDenied(e)) throw const CameraPermissionDenied();
      rethrow;
    }
  });

  static bool _permissionDenied(CameraException error) =>
      error.code == 'CameraAccessDenied' ||
      error.code == 'CameraAccessDeniedWithoutPrompt' ||
      error.code == 'CameraAccessRestricted';

  @override
  Future<void> stop() => _lock.synchronized(() async {
    final controller = _controller;
    _controller = null;
    await controller?.dispose();
  });

  @override
  Widget preview() {
    final controller = _controller;
    return controller == null
        ? const SizedBox.shrink()
        : CameraPreview(controller);
  }

  @override
  Future<Uint8List> takePhoto() async {
    // Never queue a second shutter tap or a capture during a lifecycle change.
    if (_lock.locked) throw StateError('Camera busy');
    return _lock.synchronized(() async {
      final controller = _controller;
      if (controller == null || controller.value.hasError) {
        throw StateError('Camera unavailable');
      }
      try {
        final shot = await controller.takePicture();
        try {
          return await shot.readAsBytes();
        } finally {
          // CameraX writes the original JPEG in the app cache. LocalLab
          // receives bytes only and publishes its own metadata-free image.
          await File(shot.path).delete();
        }
      } catch (e) {
        // CameraX can create a temporary JPEG before reporting a failed shot.
        // Keep the capture lock until the host has cleared these leftovers.
        await _host.invokeMethod<String>('prepareStorage');
        if (e is CameraException && _permissionDenied(e)) {
          throw const CameraPermissionDenied();
        }
        rethrow;
      }
    });
  }

  @override
  Future<void> openSettings() => _host.invokeMethod<void>('openSettings');
}
