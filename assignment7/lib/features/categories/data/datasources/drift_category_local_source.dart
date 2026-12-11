import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../domain/entities/sync_status.dart';
import '../models/category_model.dart';
import 'category_local_source.dart';

/// Drift (SQLite) implementation of [CategoryLocalSource].
class DriftCategoryLocalSource implements CategoryLocalSource {
  const DriftCategoryLocalSource(this._db);

  final AppDatabase _db;

  @override
  Future<List<CategoryModel>> getAllCategories({
    bool includePendingDelete = false,
  }) async {
    final query = _db.select(_db.localCategories)
      ..orderBy([
        (tbl) => OrderingTerm(
              expression: tbl.createAt,
              mode: OrderingMode.asc,
            ),
      ]);

    if (!includePendingDelete) {
      query.where(
        (tbl) => tbl.syncStatus.equals(SyncStatus.pendingDelete.storageKey).not(),
      );
    }

    final rows = await query.get();
    return rows.map(_mapRowToModel).toList();
  }

  @override
  Future<List<CategoryModel>> getPendingCategories() async {
    final query = _db.select(_db.localCategories)
      ..where(
        (tbl) => tbl.syncStatus.equals(SyncStatus.synced.storageKey).not(),
      )
      ..orderBy([
        (tbl) => OrderingTerm(
              expression: tbl.updatedAt,
              mode: OrderingMode.asc,
            ),
      ]);

    final rows = await query.get();
    return rows.map(_mapRowToModel).toList();
  }

  @override
  Future<CategoryModel?> getByLocalId(String localId) async {
    final query = _db.select(_db.localCategories)
      ..where((tbl) => tbl.localId.equals(localId));
    final row = await query.getSingleOrNull();
    return row == null ? null : _mapRowToModel(row);
  }

  @override
  Future<void> upsertCategory(CategoryModel category) async {
    await _db.into(_db.localCategories).insertOnConflictUpdate(
          _mapModelToCompanion(category),
        );
  }

  @override
  Future<void> upsertAll(List<CategoryModel> categories) async {
    if (categories.isEmpty) return;
    await _db.batch((batch) {
      batch.insertAllOnConflictUpdate(
        _db.localCategories,
        categories.map(_mapModelToCompanion).toList(),
      );
    });
  }

  @override
  Future<void> deleteByLocalId(String localId) async {
    await (_db.delete(_db.localCategories)
          ..where((tbl) => tbl.localId.equals(localId)))
        .go();
  }

  @override
  Future<void> deleteByLocalIds(List<String> localIds) async {
    if (localIds.isEmpty) return;
    await (_db.delete(_db.localCategories)
          ..where((tbl) => tbl.localId.isIn(localIds)))
        .go();
  }

  @override
  Future<void> clearAll() async {
    await _db.delete(_db.localCategories).go();
  }

  CategoryModel _mapRowToModel(LocalCategory row) {
    return CategoryModel(
      localId: row.localId,
      serverId: row.serverId,
      name: row.name,
      createAt: row.createAt,
      syncStatus: SyncStatusX.fromStorageKey(row.syncStatus),
      previousName: row.previousName,
      updatedAt: row.updatedAt,
    );
  }

  LocalCategoriesCompanion _mapModelToCompanion(CategoryModel model) {
    return LocalCategoriesCompanion(
      localId: Value(model.localId),
      serverId: Value(model.serverId),
      name: Value(model.name),
      createAt: Value(model.createAt),
      syncStatus: Value(model.syncStatus.storageKey),
      previousName: Value(model.previousName),
      updatedAt: Value(model.updatedAt),
    );
  }
}
