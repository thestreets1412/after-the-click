// Exercise a process exit with mixed M3 data on disk. Uses synthetic images
// in a fresh temporary directory. No application storage path is accepted.
import 'dart:convert';
import 'dart:io';

import 'package:after_the_click/after_the_click.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;

final fixtureTime = DateTime.utc(2026, 12, 17, 10, 15, 2, 123, 456);
const albumTitle = 'การเดินทาง';
const printNote = 'เช้าที่สถานี • ครั้งแรก';

Future<void> seedM4(Directory root, DateTime now) async {
  final fixtureTime = now.toUtc();
  now = fixtureTime.subtract(const Duration(hours: 49));
  final lab = await LocalLab.open(
    root,
    clock: Clock(() => now),
    startingFilm: 6,
  );
  try {
    var serial = 0;
    Future<String> shoot(int count, {bool submit = true}) async {
      final id = (await lab.startRoll()).id;
      for (var i = 0; i < count; i++) {
        serial++;
        final frame = img.Image(width: 3, height: 2)
          ..setPixelRgb(0, 0, serial, 87, 52);
        await lab.capture(id, 'frame-$serial', img.encodePng(frame));
      }
      if (submit) await lab.submit(id);
      return id;
    }

    final kept = await shoot(2);
    final discarded = await shoot(1);
    final sealed = await shoot(1);
    await shoot(1); // Ready but unclaimed at update time.
    now = fixtureTime.subtract(const Duration(minutes: 30));
    for (final id in [kept, discarded, sealed]) {
      await lab.claim(id);
    }
    await lab.openEnvelope(kept);
    await lab.openEnvelope(discarded);
    final album = await lab.createAlbum(albumTitle, capacity: 2);
    for (final id in [kept, discarded]) {
      final original = (await lab.prints(id)).first;
      await lab.writeNote(original.id, printNote);
      await lab.move(original.id, album);
    }
    await lab.reprint(kept, 1, 'copy-1');
    await lab.discardNegative(discarded);
    await shoot(1); // Still developing.
    await shoot(3, submit: false);
    await lab.rolls();
  } finally {
    await lab.close();
  }
}

Future<String> _snapshot(LocalLab lab) async {
  final rolls = await lab.rolls();
  final album = (await lab.albums()).single;
  return jsonEncode([
    album.id,
    album.title,
    album.count,
    album.capacity,
    for (final r in rolls)
      [
        r.id,
        r.state.name,
        r.count,
        r.submittedAtUtc?.microsecondsSinceEpoch,
        r.readyAtUtc?.microsecondsSinceEpoch,
        await lab.canReprint(r.id),
        if (r.visible)
          for (final print in await lab.prints(r.id))
            [
              print.id,
              print.albumId,
              print.ordinal,
              print.note,
              base64Encode(await lab.readPrint(print.id)),
            ],
      ],
    (await lab.negativeRolls()).toList()..sort(),
  ]);
}

Future<void> main(List<String> args) async {
  if (args.isNotEmpty) {
    final root = Directory(args.single);
    if (!p.basename(root.path).startsWith('m4-store-') ||
        await root.parent.resolveSymbolicLinks() !=
            await Directory.systemTemp.resolveSymbolicLinks() ||
        await FileSystemEntity.type(root.path, followLinks: false) !=
            FileSystemEntityType.directory ||
        !await root.list().isEmpty) {
      throw ArgumentError('Expected a fresh temporary fixture directory');
    }
    await seedM4(root, fixtureTime);
    final lab = await LocalLab.open(root, clock: Clock.fixed(fixtureTime));
    stdout.writeln(await _snapshot(lab));
    await stdout.flush();
    exit(77); // Leave the active database and lease open.
  }
  final root = await Directory.systemTemp.createTemp('m4-store-');
  try {
    final child = await Process.run(Platform.resolvedExecutable, [
      'run',
      'tool/m4_fixture.dart',
      root.path,
    ], stdoutEncoding: utf8);
    if (child.exitCode != 77) throw StateError('Seed failed: ${child.stderr}');
    for (var pass = 1; pass <= 2; pass++) {
      final lab = await LocalLab.open(root, clock: Clock.fixed(fixtureTime));
      try {
        if ((child.stdout as String).trim() != await _snapshot(lab)) {
          throw StateError('Storage snapshot changed on reopen $pass');
        }
        stdout.writeln(
          'reopen=$pass rolls=${(await lab.rolls()).length} snapshot=matched',
        );
      } finally {
        await lab.close();
      }
    }
  } finally {
    await root.delete(recursive: true);
  }
}
