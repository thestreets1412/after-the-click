import 'dart:io';

import 'package:flutter/foundation.dart' show kDebugMode;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'after_the_click.dart';
import 'src/camera_app.dart';
import 'src/camera_device.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const LabStartup());
}

const _host = MethodChannel('after_the_click/host');

Future<LocalLab> _openLab() async {
  final root = await _host.invokeMethod<String>('prepareStorage');
  if (root == null || root.isEmpty) throw StateError('Storage unavailable');
  return LocalLab.open(
    Directory(root),
    quickDevelopment: kDebugMode,
    availableBytes: () async =>
        (await _host.invokeMethod<int>('availableBytes'))!,
  );
}

class LabStartup extends StatefulWidget {
  const LabStartup({super.key});

  @override
  State<LabStartup> createState() => _LabStartupState();
}

class _LabStartupState extends State<LabStartup> {
  final _camera = MobileCameraDevice();
  late Future<LocalLab> _opening = _openLab();

  @override
  Widget build(BuildContext context) => FutureBuilder<LocalLab>(
    future: _opening,
    builder: (context, snapshot) {
      if (snapshot.hasData) {
        return CameraApp(camera: _camera, lab: snapshot.requireData);
      }
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData.dark(),
        home: Scaffold(
          backgroundColor: const Color(0xff191916),
          body: Center(
            child: snapshot.hasError
                ? Padding(
                    padding: const EdgeInsets.all(28),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'เปิดที่เก็บรูปไม่ได้ กรุณาตรวจพื้นที่ว่างแล้วลองอีกครั้ง',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 20),
                        FilledButton(
                          onPressed: () => setState(() {
                            _opening = _openLab();
                          }),
                          child: const Text('ลองอีกครั้ง'),
                        ),
                      ],
                    ),
                  )
                : const CircularProgressIndicator(),
          ),
        ),
      );
    },
  );
}
