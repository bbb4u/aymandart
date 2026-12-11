import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../constants/storage_keys.dart';

part 'app_database.g.dart';

/// Drift SQLite table storing categories and their offline synchronization state.
class LocalCategories extends Table {
  TextColumn get localId => text()();
  IntColumn get serverId => integer().nullable()();
  TextColumn get name => text()();
  DateTimeColumn get createAt => dateTime().nullable()();
  TextColumn get syncStatus => text()();
  TextColumn get previousName => text().nullable()();
  DateTimeColumn get updatedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {localId};
}

/// Application SQLite database powered by Drift.
@DriftDatabase(tables: [LocalCategories])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
      : super(executor ?? driftDatabase(name: StorageKeys.categoriesDriftDb));

  @override
  int get schemaVersion => 1;
}
