import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'tables.dart';

part 'app_database.g.dart';

/// The app's local SQLite database, stored in the app support folder.
@DriftDatabase(tables: [CountryRows, ChannelRows, StreamRows, SyncInfoRows])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  /// For tests, for example `AppDatabase.forTesting(NativeDatabase.memory())`.
  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 1;
}

QueryExecutor _openConnection() {
  return LazyDatabase(() async {
    final folder = await getApplicationSupportDirectory();
    final file = File(p.join(folder.path, 'kaycast.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
