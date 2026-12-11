import 'package:hive/hive.dart';

import '../../domain/entities/sync_status.dart';
import '../models/category_model.dart';
import 'category_local_source.dart';

/// Hive (NoSQL) implementation of [CategoryLocalSource].
class HiveCategoryLocalSource implements CategoryLocalSource {
  const HiveCategoryLocalSource(this._box);

  final Box<dynamic> _box;

  @override
  Future<List<CategoryModel>> getAllCategories({
    bool includePendingDelete = false,
  }) async {
    final items = _readAllModels().where(
      (item) =>
          includePendingDelete || item.syncStatus != SyncStatus.pendingDelete,
    ).toList();

    items.sort((a, b) {
      final aDate = a.createAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      final bDate = b.createAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      return aDate.compareTo(bDate);
    });

    return items;
  }

  @override
  Future<List<CategoryModel>> getPendingCategories() async {
    final items = _readAllModels()
        .where((item) => item.syncStatus != SyncStatus.synced)
        .toList();

    items.sort((a, b) {
      final aDate = a.updatedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      final bDate = b.updatedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      return aDate.compareTo(bDate);
    });

    return items;
  }

  @override
  Future<CategoryModel?> getByLocalId(String localId) async {
    final raw = _box.get(localId);
    if (raw is Map) {
      return CategoryModel.fromLocalJson(
        raw.map((k, v) => MapEntry(k.toString(), v)),
      );
    }
    return null;
  }

  @override
  Future<void> upsertCategory(CategoryModel category) async {
    await _box.put(category.localId, category.toLocalJson());
  }

  @override
  Future<void> upsertAll(List<CategoryModel> categories) async {
    if (categories.isEmpty) return;
    final entries = <String, Map<String, dynamic>>{
      for (final item in categories) item.localId: item.toLocalJson(),
    };
    await _box.putAll(entries);
  }

  @override
  Future<void> deleteByLocalId(String localId) async {
    await _box.delete(localId);
  }

  @override
  Future<void> deleteByLocalIds(List<String> localIds) async {
    if (localIds.isEmpty) return;
    await _box.deleteAll(localIds);
  }

  @override
  Future<void> clearAll() async {
    await _box.clear();
  }

  List<CategoryModel> _readAllModels() {
    final models = <CategoryModel>[];
    for (final raw in _box.values) {
      if (raw is Map) {
        models.add(
          CategoryModel.fromLocalJson(
            raw.map((k, v) => MapEntry(k.toString(), v)),
          ),
        );
      }
    }
    return models;
  }
}
