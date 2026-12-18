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
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      if (from < 1 || from > 3 || to != 4) {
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
        await m.createTable(supplies);
        await m.createTable(transferKeys);
        await m.createTable(transfers);
        await customStatement(
          "CREATE UNIQUE INDEX outgoing_item ON transfers(item) WHERE phase='sending'",
        );
        if ((await customSelect('PRAGMA foreign_key_check').get()).isNotEmpty) {
          throw StateError('Invalid references in migration');
        }
        // Keep the version and DDL atomic even if the process exits here.
        await customStatement('PRAGMA user_version = 4');
      });
    },
  );
}
