import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as path;
import 'package:synchronized/synchronized.dart';

bool get isEnglish => language.value == 'en';
final language = ValueNotifier<String>('th');

String tr(String thai, String english) => isEnglish ? english : thai;

/// Independent of rolls and film stock. New installs can resume the tour
/// after an interrupted first launch. Existing M4 libraries start at the camera.
class StudioPreferences {
  StudioPreferences._(this._file, this.showWelcome);

  final File _file;
  final _writes = Lock();
  bool showWelcome;
  bool cameraSound = true;
  bool vibration = true;
  bool grid = false;
  String stamp = 'off';

  static Future<StudioPreferences> load(Directory root) async {
    final file = File(path.join(root.path, 'studio.settings'));
    final saved = await file.exists() ? await file.readAsLines() : <String>[];
    language.value = saved.firstOrNull == 'en' ? 'en' : 'th';
    final fresh = saved.isEmpty
        ? !await File(path.join(root.path, 'lab.sqlite')).exists()
        : saved.length > 1 && saved[1] == 'welcome';
    final preferences = StudioPreferences._(file, fresh);
    preferences.cameraSound = !saved.contains('silent');
    preferences.vibration = !saved.contains('no-haptics');
    preferences.grid = saved.contains('grid');
    preferences.stamp = saved.contains('be')
        ? 'be'
        : saved.contains('ce')
        ? 'ce'
        : 'off';
    if (saved.isEmpty && fresh) {
      await root.create(recursive: true);
      await preferences.save();
    }
    return preferences;
  }

  Future<void> save() => _writes.synchronized(() async {
    final temporary = File('${_file.path}.tmp');
    await temporary.writeAsString(
      [
        language.value,
        showWelcome ? 'welcome' : 'camera',
        if (!cameraSound) 'silent',
        if (!vibration) 'no-haptics',
        if (grid) 'grid',
        if (stamp != 'off') stamp,
      ].join('\n'),
      flush: true,
    );
    await temporary.rename(_file.path);
  });
}
