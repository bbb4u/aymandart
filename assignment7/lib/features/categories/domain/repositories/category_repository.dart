import '../entities/category.dart';
import '../entities/sync_result.dart';

/// Offline-first contract for Categories CRUD and two-phase synchronization.
abstract class CategoryRepository {
  /// Returns active local categories (excludes `pendingDelete`).
  Future<List<Category>> getLocalCategories();

  /// Returns all local categories including `pendingDelete` for stats calculation.
  Future<List<Category>> getAllLocalCategories();

  /// Saves locally first as `pendingCreate`, then pushes to server if online (with 4xx rollback).
  Future<Category> createCategory({required String name});

  /// Saves locally first as `pendingUpdate` (or `pendingCreate` if unpushed), then pushes if online (with 4xx rollback).
  Future<Category> updateCategory({
    required Category category,
    required String newName,
  });

  /// Removes the item from local storage only without deleting from the server.
  Future<void> deleteLocalOnly(Category category);

  /// Marks as `pendingDelete` locally first, then deletes on server if online (with 4xx rollback).
  Future<void> deletePermanently(Category category);

  /// Two-phase sync: Phase 1 Push Pending, Phase 2 Pull & Merge.
  Future<SyncResult> sync();
}
