// Run with dart run tool/crash_probe.dart, from the project root.
// A child exits without close/finally; the parent opens the *same* files twice.
import 'dart:io';

import 'package:after_the_click/after_the_click.dart';
import 'package:after_the_click/src/files.dart';
import 'package:image/image.dart' as img;
import 'package:sqlite3/sqlite3.dart';
import 'package:path/path.dart' as p;

void require(bool value, String reason) {
  if (!value) throw StateError(reason);
}

Future<void> child(Directory root, Checkpoint point) async {
  final lab = await LocalLab.open(
    root,
    checkpoint: (step) {
      if (step == point) exit(77);
    },
  );
  final id = (await lab.rolls()).single.id;
  if (point == Checkpoint.beforeCleanup || point == Checkpoint.removed) {
    await lab.discardNegative(id);
  } else {
    await lab.capture(
      id,
      'shutter',
      img.encodePng(img.Image(width: 2, height: 1)),
    );
  }
  throw StateError('Did not reach checkpoint');
}

Future<void> main(List<String> args) async {
  if (args.isNotEmpty) {
    final root = Directory(args.first);
    require(
      args.length == 2 &&
          p.basename(root.path).startsWith('m1-probe-') &&
          await root.parent.resolveSymbolicLinks() ==
              await Directory.systemTemp.resolveSymbolicLinks() &&
          await FileSystemEntity.type(root.path, followLinks: false) ==
              FileSystemEntityType.directory,
      'Only probe temporary test directories',
    );
    if (args.last == 'contend') {
      try {
        final unexpected = await LocalLab.open(root);
        await unexpected.close();
      } on FileSystemException catch (error) {
        if (p.basename(error.path ?? '') != '.owner') rethrow;
        stdout.writeln('owner lock rejected second process');
        return;
      }
      throw StateError('Second writer admitted');
    }
    await child(root, Checkpoint.values.byName(args.last));
    return;
  }
  for (final point in Checkpoint.values) {
    final root = await Directory.systemTemp.createTemp('m1-probe-');
    final deleting =
        point == Checkpoint.beforeCleanup || point == Checkpoint.removed;
    try {
      var now = DateTime.utc(2026, 2);
      final seed = await LocalLab.open(root, clock: Clock(() => now));
      final id = (await seed.startRoll()).id;
      if (point == Checkpoint.journal) {
        final contender = await Process.run(Platform.resolvedExecutable, [
          'run',
          'tool/crash_probe.dart',
          root.path,
          'contend',
        ]);
        require(
          contender.exitCode == 0,
          'Lock probe failed: ${contender.stderr}',
        );
        stdout.write(contender.stdout);
      }
      if (deleting) {
        await seed.capture(
          id,
          'seed',
          img.encodePng(img.Image(width: 2, height: 1)),
        );
        await seed.submit(id);
        now = now.add(const Duration(hours: 48));
        await seed.claim(id);
        await seed.openEnvelope(id);
      }
      await seed.close();
      final result = await Process.run(Platform.resolvedExecutable, [
        'run',
        'tool/crash_probe.dart',
        root.path,
        point.name,
      ]);
      require(
        result.exitCode == 77,
        'Child failed at ${point.name}: ${result.stderr}',
      );
      for (var pass = 1; pass <= 2; pass++) {
        final lab = await LocalLab.open(root);
        final expected = point == Checkpoint.journal ? 0 : 1;
        require((await lab.roll(id)).count == expected, 'Wrong frame count');
        require(!await lab.canReprint(id), 'Unexpected reprint rights');
        if (deleting) {
          await lab.readPrint((await lab.prints(id)).single.id);
        } else {
          require(
            await lab.operationStatus('shutter') ==
                (expected == 1
                    ? OperationStatus.done
                    : OperationStatus.aborted),
            'Wrong operation state',
          );
        }
        await lab.close();
        final db = sqlite3.open(p.join(root.path, 'lab.sqlite'));
        try {
          require(
            db.select('PRAGMA integrity_check').single.values.single == 'ok',
            'SQLite integrity failure',
          );
          require(db.select('PRAGMA foreign_key_check').isEmpty, 'Dangling FK');
          final rows = db.select('SELECT * FROM assets');
          final entries = root
              .listSync(recursive: true)
              .where(
                (f) => f.path.endsWith('.png') || f.path.endsWith('.part'),
              );
          require(!entries.any((f) => f.path.endsWith('.part')), 'Stale stage');
          final files = entries.length;
          require(files == expected && rows.length == expected, 'Wrong assets');
          for (final row in rows) {
            final asset = row['id'] as String;
            require(row['relative_path'] == 'assets/$asset.png', 'Wrong path');
            await AssetFiles(root)
                .read(asset, row['size_bytes'] as int, row['digest'] as String);
          }
          require(
            db.select('SELECT * FROM cleanup').isEmpty,
            'Cleanup not drained',
          );
          stdout.writeln(
            '${point.name} reopen=$pass frames=$expected assets=${rows.length} files=$files rights=false',
          );
        } finally {
          db.close();
        }
      }
    } finally {
      await root.delete(recursive: true);
    }
  }
}
