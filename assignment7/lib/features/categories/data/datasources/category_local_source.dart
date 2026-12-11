import '../models/category_model.dart';

/// Abstract local storage contract implemented by Drift (SQLite) and Hive (NoSQL).
abstract class CategoryLocalSource {
  /// Returns cached categories; excludes `pendingDelete` unless [includePendingDelete] is true.
  Future<List<CategoryModel>> getAllCategories({
    bool includePendingDelete = false,
  });

  /// Returns categories waiting to be synchronized with the server.
  Future<List<CategoryModel>> getPendingCategories();

  /// Looks up a single local record by its [localId].
  Future<CategoryModel?> getByLocalId(String localId);

  /// Inserts or updates a single category record locally.
  Future<void> upsertCategory(CategoryModel category);

  /// Inserts or updates multiple category records in a single batch/transaction.
  Future<void> upsertAll(List<CategoryModel> categories);

  /// Removes a single category record from local storage by [localId].
  Future<void> deleteByLocalId(String localId);

  /// Removes multiple category records from local storage by [localIds].
  Future<void> deleteByLocalIds(List<String> localIds);

  /// Clears all locally cached categories (used on logout or full reset).
  Future<void> clearAll();
}
