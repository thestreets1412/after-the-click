import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';

part 'database.g.dart';

@DriftDatabase(include: {'schema.drift'})
class LabDatabase extends _$LabDatabase {
  LabDatabase(File file)
    : super(
        NativeDatabase(
          file,
          setup: (db) {
            db.execute('PRAGMA foreign_keys = ON');
            db.execute('PRAGMA synchronous = FULL');
            db.execute('PRAGMA secure_delete = ON');
          },
        ),
      );

  @override
  int get schemaVersion => 7;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      if (from < 1 || from > 6 || to != 7) {
        throw StateError('Unsupported database version');
      }
      await transaction(() async {
        if (from == 1) {
          await m.addColumn(albums, albums.coverId);
          await customStatement(
            'CREATE INDEX print_asset ON prints (render_id)',
          );
        }
        if (from < 3) {
          await m.addColumn(rolls, rolls.label);
          await m.addColumn(prints, prints.design);
        }
        if (from < 4) {
          await m.createTable(supplies);
          await m.createTable(transferKeys);
          await m.createTable(transfers);
          await customStatement(
            "CREATE UNIQUE INDEX outgoing_item ON transfers(item) WHERE phase='sending'",
          );
        }
        if (from < 5) {
          await m.addColumn(rolls, rolls.openAtUs);
          await m.addColumn(rolls, rolls.letter);
          await m.addColumn(albums, albums.memoryExcluded);
        }
        if (from < 6) {
          await m.createTable(bookPages);
          await m.createTable(bookSlots);
          await customStatement(
            'CREATE INDEX slots_by_print ON book_slots(print_id)',
          );
        }
        await m.createTable(cameraCabinet);
        await m.createTable(bangkokRolls);
        await m.createTable(bangkokCovers);
        if ((await customSelect('PRAGMA foreign_key_check').get()).isNotEmpty) {
          throw StateError('Invalid references in migration');
        }
        // Keep the version and DDL atomic even if the process exits here.
        await customStatement('PRAGMA user_version = 7');
      });
    },
  );
}
