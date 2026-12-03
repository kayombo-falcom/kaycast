import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'tables.dart';

part 'app_database.g.dart';

/// The app's local SQLite database, stored in the app support folder.
///
/// Version 2 adds the user's own data (favorites, history, pinned
/// countries, offline channels, settings). Those tables are plain SQL in
/// [libraryTables] and are never touched when the catalog is refreshed.
@DriftDatabase(tables: [CountryRows, ChannelRows, StreamRows, SyncInfoRows])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  /// For tests, for example `AppDatabase.forTesting(NativeDatabase.memory())`.
  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await _createLibraryTables();
        },
        onUpgrade: (m, from, to) async {
          if (from < 2) await _createLibraryTables();
        },
      );

  Future<void> _createLibraryTables() async {
    for (final sql in libraryTables) {
      await customStatement(sql);
    }
  }
}

/// The user's own data. Times are milliseconds since 1970 (UTC).
const List<String> libraryTables = [
  'CREATE TABLE IF NOT EXISTS favorites '
      '(channel_id TEXT NOT NULL PRIMARY KEY, added_at INTEGER NOT NULL)',
  'CREATE TABLE IF NOT EXISTS history '
      '(channel_id TEXT NOT NULL PRIMARY KEY, watched_at INTEGER NOT NULL)',
  'CREATE TABLE IF NOT EXISTS pinned_countries '
      '(code TEXT NOT NULL PRIMARY KEY, pinned_at INTEGER NOT NULL)',
  'CREATE TABLE IF NOT EXISTS offline_channels '
      '(channel_id TEXT NOT NULL PRIMARY KEY, checked_at INTEGER NOT NULL)',
  'CREATE TABLE IF NOT EXISTS settings '
      '(key TEXT NOT NULL PRIMARY KEY, value TEXT NOT NULL)',
];

QueryExecutor _openConnection() {
  return LazyDatabase(() async {
    final folder = await getApplicationSupportDirectory();
    final file = File(p.join(folder.path, 'kaycast.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
