import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_database.dart';

/// One database for the whole app, closed when the app shuts down.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});
