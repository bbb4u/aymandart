import '../../../../core/errors/api_error_handler.dart';
import '../../../../core/errors/api_exception.dart';
import '../../../../core/network/network_service.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/sync_result.dart';
import '../../domain/entities/sync_status.dart';
import '../../domain/repositories/category_repository.dart';
import '../datasources/category_local_source.dart';
import '../datasources/category_remote_datasource.dart';
import '../models/category_model.dart';

/// Offline-first implementation of [CategoryRepository] supporting Dual Local Storage,
/// 4xx rollback, and two-phase synchronization (Push Pending -> Pull & Merge).
class CategoryRepositoryImpl implements CategoryRepository {
  CategoryRepositoryImpl({
    required CategoryRemoteDataSource remoteDataSource,
    required CategoryLocalSource localSource,
    required NetworkService networkService,
  })  : _remoteDataSource = remoteDataSource,
        _localSource = localSource,
        _networkService = networkService;

  final CategoryRemoteDataSource _remoteDataSource;
  final CategoryLocalSource _localSource;
  final NetworkService _networkService;

  Future<SyncResult>? _activeSyncFuture;

  @override
  Future<List<Category>> getLocalCategories() async {
    return _localSource.getAllCategories(includePendingDelete: false);
  }

  @override
  Future<List<Category>> getAllLocalCategories() async {
    return _localSource.getAllCategories(includePendingDelete: true);
  }

  @override
  Future<Category> createCategory({required String name}) async {
    final now = DateTime.now().toUtc();
    final pendingModel = CategoryModel(
      localId: CategoryModel.generateLocalId(),
      serverId: null,
      name: name.trim(),
      createAt: now,
      syncStatus: SyncStatus.pendingCreate,
      updatedAt: now,
    );

    // Save locally first (Offline-First)
    await _localSource.upsertCategory(pendingModel);

    if (!_networkService.isOnline.value) {
      return pendingModel;
    }

    try {
      final created = await _remoteDataSource.createCategory(pendingModel);
      await _localSource.deleteByLocalId(pendingModel.localId);

      final syncedModel = CategoryModel(
        localId: created.serverId != null
            ? CategoryModel.serverLocalId(created.serverId!)
            : pendingModel.localId,
        serverId: created.serverId,
        name: created.name,
        createAt: created.createAt ?? pendingModel.createAt,
        syncStatus: SyncStatus.synced,
        updatedAt: DateTime.now().toUtc(),
      );
      await _localSource.upsertCategory(syncedModel);
      return syncedModel;
    } catch (error) {
      final apiException = ApiErrorHandler.handle(error);
      if (_isClientRejection4xx(apiException)) {
        // Rollback local creation when rejected by server (4xx)
        await _localSource.deleteByLocalId(pendingModel.localId);
        throw apiException;
      }
      // Keep pendingCreate for automatic sync when connection stabilizes
      return pendingModel;
    }
  }

  @override
  Future<Category> updateCategory({
    required Category category,
    required String newName,
  }) async {
    final previousModel = CategoryModel.fromEntity(category);
    final isUnpushedCreate =
        category.serverId == null ||
        category.syncStatus == SyncStatus.pendingCreate;

    final pendingModel = CategoryModel(
      localId: category.localId,
      serverId: category.serverId,
      name: newName.trim(),
      createAt: category.createAt,
      syncStatus:
          isUnpushedCreate ? SyncStatus.pendingCreate : SyncStatus.pendingUpdate,
      previousName: isUnpushedCreate
          ? null
          : (category.previousName ?? category.name),
      updatedAt: DateTime.now().toUtc(),
    );

    // Save locally first (Offline-First)
    await _localSource.upsertCategory(pendingModel);

    if (!_networkService.isOnline.value || isUnpushedCreate) {
      return pendingModel;
    }

    try {
      final updated = await _remoteDataSource.updateCategory(pendingModel);
      final syncedModel = CategoryModel(
        localId: updated.serverId != null
            ? CategoryModel.serverLocalId(updated.serverId!)
            : pendingModel.localId,
        serverId: updated.serverId ?? pendingModel.serverId,
        name: updated.name,
        createAt: updated.createAt ?? pendingModel.createAt,
        syncStatus: SyncStatus.synced,
        previousName: null,
        updatedAt: DateTime.now().toUtc(),
      );
      await _localSource.upsertCategory(syncedModel);
      return syncedModel;
    } catch (error) {
      final apiException = ApiErrorHandler.handle(error);
      if (_isClientRejection4xx(apiException)) {
        // Rollback to snapshot before update on 4xx rejection
        await _localSource.upsertCategory(previousModel);
        throw apiException;
      }
      return pendingModel;
    }
  }

  @override
  Future<void> deleteLocalOnly(Category category) async {
    await _localSource.deleteByLocalId(category.localId);
  }

  @override
  Future<void> deletePermanently(Category category) async {
    if (category.serverId == null ||
        category.syncStatus == SyncStatus.pendingCreate) {
      await _localSource.deleteByLocalId(category.localId);
      return;
    }

    final previousModel = CategoryModel.fromEntity(category);
    final pendingDeleteModel = CategoryModel.fromEntity(
      category.copyWith(
        syncStatus: SyncStatus.pendingDelete,
        updatedAt: DateTime.now().toUtc(),
      ),
    );

    // Mark pendingDelete locally first
    await _localSource.upsertCategory(pendingDeleteModel);

    if (!_networkService.isOnline.value) {
      return;
    }

    try {
      await _remoteDataSource.deleteCategory(category.serverId!);
      await _localSource.deleteByLocalId(category.localId);
    } catch (error) {
      final apiException = ApiErrorHandler.handle(error);
      if (apiException.statusCode == 404) {
        await _localSource.deleteByLocalId(category.localId);
        return;
      }
      if (_isClientRejection4xx(apiException)) {
        // Rollback deletion mark on 4xx rejection
        await _localSource.upsertCategory(previousModel);
        throw apiException;
      }
    }
  }

  @override
  Future<SyncResult> sync() {
    if (_activeSyncFuture != null) {
      return _activeSyncFuture!;
    }
    final future = _executeTwoPhaseSync();
    _activeSyncFuture = future;
    return future.whenComplete(() {
      _activeSyncFuture = null;
    });
  }

  Future<SyncResult> _executeTwoPhaseSync() async {
    if (!_networkService.isOnline.value) {
      return const SyncResult(hadNetworkError: true);
    }

    var pushedCount = 0;
    var pulledCount = 0;
    var rolledBackCount = 0;
    final rollbackErrors = <String>[];
    var hadNetworkError = false;

    // ------------------------------------------------------------------
    // Phase 1: Push Pending (pendingCreate, pendingUpdate, pendingDelete)
    // ------------------------------------------------------------------
    final pendingItems = await _localSource.getPendingCategories();
    for (final item in pendingItems) {
      switch (item.syncStatus) {
        case SyncStatus.synced:
          break;

        case SyncStatus.pendingCreate:
          try {
            final created = await _remoteDataSource.createCategory(item);
            await _localSource.deleteByLocalId(item.localId);
            final synced = CategoryModel(
              localId: created.serverId != null
                  ? CategoryModel.serverLocalId(created.serverId!)
                  : item.localId,
              serverId: created.serverId,
              name: created.name,
              createAt: created.createAt ?? item.createAt,
              syncStatus: SyncStatus.synced,
              updatedAt: DateTime.now().toUtc(),
            );
            await _localSource.upsertCategory(synced);
            pushedCount++;
          } catch (error) {
            final apiErr = ApiErrorHandler.handle(error);
            if (_isClientRejection4xx(apiErr)) {
              await _localSource.deleteByLocalId(item.localId);
              rolledBackCount++;
              rollbackErrors.add('إضافة "${item.name}": ${apiErr.message}');
            } else {
              hadNetworkError = true;
            }
          }

        case SyncStatus.pendingUpdate:
          if (item.serverId == null) continue;
          try {
            final updated = await _remoteDataSource.updateCategory(item);
            final synced = CategoryModel(
              localId: item.localId,
              serverId: updated.serverId ?? item.serverId,
              name: updated.name,
              createAt: updated.createAt ?? item.createAt,
              syncStatus: SyncStatus.synced,
              previousName: null,
              updatedAt: DateTime.now().toUtc(),
            );
            await _localSource.upsertCategory(synced);
            pushedCount++;
          } catch (error) {
            final apiErr = ApiErrorHandler.handle(error);
            if (apiErr.statusCode == 404) {
              await _localSource.deleteByLocalId(item.localId);
              rolledBackCount++;
              rollbackErrors.add('القسم "${item.name}" لم يعد موجوداً على الخادم.');
            } else if (_isClientRejection4xx(apiErr)) {
              final rolledBack = CategoryModel.fromEntity(
                item.copyWith(
                  name: item.previousName ?? item.name,
                  syncStatus: SyncStatus.synced,
                  clearPreviousName: true,
                  updatedAt: DateTime.now().toUtc(),
                ),
              );
              await _localSource.upsertCategory(rolledBack);
              rolledBackCount++;
              rollbackErrors.add('تعديل "${item.name}": ${apiErr.message}');
            } else {
              hadNetworkError = true;
            }
          }

        case SyncStatus.pendingDelete:
          if (item.serverId == null) {
            await _localSource.deleteByLocalId(item.localId);
            continue;
          }
          try {
            await _remoteDataSource.deleteCategory(item.serverId!);
            await _localSource.deleteByLocalId(item.localId);
            pushedCount++;
          } catch (error) {
            final apiErr = ApiErrorHandler.handle(error);
            if (apiErr.statusCode == 404) {
              await _localSource.deleteByLocalId(item.localId);
              pushedCount++;
            } else if (_isClientRejection4xx(apiErr)) {
              final restored = CategoryModel.fromEntity(
                item.copyWith(
                  syncStatus: SyncStatus.synced,
                  updatedAt: DateTime.now().toUtc(),
                ),
              );
              await _localSource.upsertCategory(restored);
              rolledBackCount++;
              rollbackErrors.add('حذف "${item.name}": ${apiErr.message}');
            } else {
              hadNetworkError = true;
            }
          }
      }
    }

    // ------------------------------------------------------------------
    // Phase 2: Pull & Merge from Remote API
    // ------------------------------------------------------------------
    try {
      final serverItems = await _remoteDataSource.getCategories();
      final remainingLocal = await _localSource.getAllCategories(
        includePendingDelete: true,
      );

      final pendingServerIds = <int>{};
      for (final local in remainingLocal) {
        if (local.syncStatus != SyncStatus.synced && local.serverId != null) {
          pendingServerIds.add(local.serverId!);
        }
      }

      final serverIds =
          serverItems.map((e) => e.serverId).whereType<int>().toSet();

      // Remove locally synced records that were deleted remotely
      final staleLocalIds = remainingLocal
          .where(
            (local) =>
                local.syncStatus == SyncStatus.synced &&
                local.serverId != null &&
                !serverIds.contains(local.serverId),
          )
          .map((local) => local.localId)
          .toList();

      if (staleLocalIds.isNotEmpty) {
        await _localSource.deleteByLocalIds(staleLocalIds);
      }

      // Merge remote items without clobbering still-pending local edits/deletes
      final toUpsert = <CategoryModel>[];
      for (final remote in serverItems) {
        final sid = remote.serverId;
        if (sid != null && pendingServerIds.contains(sid)) {
          continue;
        }
        toUpsert.add(
          CategoryModel(
            localId: sid != null
                ? CategoryModel.serverLocalId(sid)
                : remote.localId,
            serverId: sid,
            name: remote.name,
            createAt: remote.createAt,
            syncStatus: SyncStatus.synced,
            previousName: null,
            updatedAt: DateTime.now().toUtc(),
          ),
        );
      }

      await _localSource.upsertAll(toUpsert);
      pulledCount = toUpsert.length;
    } catch (error) {
      hadNetworkError = true;
      if (pushedCount == 0 && rolledBackCount == 0) {
        throw ApiErrorHandler.handle(error);
      }
    }

    return SyncResult(
      pushedCount: pushedCount,
      pulledCount: pulledCount,
      rolledBackCount: rolledBackCount,
      rollbackErrors: rollbackErrors,
      hadNetworkError: hadNetworkError,
    );
  }

  bool _isClientRejection4xx(ApiException exception) {
    final code = exception.statusCode;
    return code != null && code >= 400 && code < 500 && code != 401;
  }
}
