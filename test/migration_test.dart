import 'dart:io';

import 'package:after_the_click/after_the_click.dart';
import 'package:after_the_click/src/files.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as image;
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';

void main() {
  test(
    'v1 rehearsal: upgrade a closed SQLite copy and reopen without remigrating',
    () async {
      final root = await Directory.systemTemp.createTemp('upgrade-');
      addTearDown(() => root.delete(recursive: true));
      final snapshot = File(p.join(root.path, 'baseline.sqlite'));
      final db = sqlite3.open(snapshot.path);
      final bytes = AssetFiles.normalize(
        image.encodePng(image.Image(width: 3, height: 2)),
      );
      final files = AssetFiles(root);
      const ids = [
        '00000000000000000000000000000001',
        '00000000000000000000000000000002',
        '00000000000000000000000000000003',
        '00000000000000000000000000000004',
      ];
      try {
        db.execute('PRAGMA foreign_keys = ON');
        db.execute(await File('test/fixtures/v1.sql').readAsString());
        for (final id in ids) {
          await files.stage(id, bytes);
          await files.publish(id, bytes.length, AssetFiles.digest(bytes));
          db.execute('INSERT INTO assets VALUES (?,?,?,?,?)', [
            id,
            'assets/$id.png',
            bytes.length,
            AssetFiles.digest(bytes),
            ids.indexOf(id) > 1 ? 'source' : 'render',
          ]);
        }
        db.execute("""
        INSERT INTO albums VALUES ('album','ทดลอง',2);
        INSERT INTO rolls VALUES ('ongoing','shooting',NULL,NULL);
        INSERT INTO rolls VALUES ('wait','developing',0,172800000000);
        INSERT INTO rolls VALUES ('yes','opened',0,172800000000),('no','opened',0,172800000000);
        INSERT INTO frames VALUES ('y','yes',1,'${ids.last}'), ('n','no',1,NULL),('w','wait',1,'${ids[2]}');
        INSERT INTO envelopes VALUES ('yes',172800000000,172800000001),('no',172800000000,172800000002);
        INSERT INTO negatives VALUES ('yes',1);
        INSERT INTO operations VALUES ('open:yes','open','yes','done','[]'),('open:no','open','no','done','[]');
        INSERT INTO prints VALUES ('a','y','${ids.first}',NULL,'album','ท้องฟ้า','initial','open:yes');
        INSERT INTO prints VALUES ('b','n','${ids[1]}','no',NULL,'','initial','open:no');
      """);
        expect(db.select('PRAGMA foreign_key_check'), isEmpty);
      } finally {
        db.close();
      }
      final file = await snapshot.copy(p.join(root.path, 'lab.sqlite'));
      for (var pass = 0; pass < 2; pass++) {
        final lab = await LocalLab.open(
          root,
          clock: Clock.fixed(DateTime.utc(1970, 1, 2)),
        );
        try {
          expect(await lab.rolls(), hasLength(4));
          expect((await lab.roll('ongoing')).state, RollState.shooting);
          expect((await lab.roll('wait')).readyAtUtc, DateTime.utc(1970, 1, 3));
          expect((await lab.prints('yes')).single.note, 'ท้องฟ้า');
          expect((await lab.prints('yes')).single.albumId, 'album');
          expect(await lab.canReprint('yes'), isTrue);
          expect(await lab.canReprint('no'), isFalse);
          expect(await lab.readPrint('a'), orderedEquals(bytes));
          expect(await lab.readPrint('b'), orderedEquals(bytes));
        } finally {
          await lab.close();
        }
      }
      final old = sqlite3.open(snapshot.path);
      final next = sqlite3.open(file.path);
      try {
        expect(old.userVersion, 1);
        expect(next.userVersion, 6);
        expect(
          next.select("SELECT label FROM rolls WHERE id='yes'").single['label'],
          '',
        );
        expect(
          next
              .select("SELECT design FROM prints WHERE id='a'")
              .single['design'],
          '',
        );
        expect(
          next.select('SELECT cover_id FROM albums').single['cover_id'],
          isNull,
        );
        expect(
          next.select(
            "SELECT name FROM sqlite_master WHERE name='print_asset'",
          ),
          hasLength(1),
        );
        for (final table in [
          'rolls',
          'frames',
          'prints',
          'assets',
          'operations',
          'envelopes',
          'negatives',
        ]) {
          final columns = old
              .select('PRAGMA table_info($table)')
              .map((r) => r['name'])
              .join(',');
          expect(
            next
                .select('SELECT $columns FROM $table ORDER BY rowid')
                .map((r) => r.values.toList())
                .toList(),
            old
                .select('SELECT * FROM $table ORDER BY rowid')
                .map((r) => r.values.toList())
                .toList(),
          );
        }
        expect(
          next.select('PRAGMA integrity_check').single.values.single,
          'ok',
        );
        expect(next.select('PRAGMA foreign_key_check'), isEmpty);
      } finally {
        old.close();
        next.close();
      }
    },
  );
}
