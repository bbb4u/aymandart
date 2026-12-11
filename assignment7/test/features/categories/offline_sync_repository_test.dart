import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter_categories_clean_app/core/network/network_service.dart';
import 'package:flutter_categories_clean_app/features/categories/data/datasources/category_local_source.dart';
import 'package:flutter_categories_clean_app/features/categories/data/datasources/category_remote_datasource.dart';
import 'package:flutter_categories_clean_app/features/categories/data/models/category_model.dart';
import 'package:flutter_categories_clean_app/features/categories/data/repositories/category_repository_impl.dart';
import 'package:flutter_categories_clean_app/features/categories/domain/entities/sync_status.dart';
import 'package:flutter_test/flutter_test.dart';

class _InMemoryLocalSource implements CategoryLocalSource {
  final Map<String, CategoryModel> _store = {};

  @override
  Future<void> clearAll() async => _store.clear();

  @override
  Future<void> deleteByLocalId(String localId) async => _store.remove(localId);

  @override
  Future<void> deleteByLocalIds(List<String> localIds) async {
    for (final id in localIds) {
      _store.remove(id);
    }
  }

  @override
  Future<List<CategoryModel>> getAllCategories({
    bool includePendingDelete = false,
  }) async {
    return _store.values
        .where(
          (e) => includePendingDelete || e.syncStatus != SyncStatus.pendingDelete,
        )
        .toList();
  }

  @override
  Future<CategoryModel?> getByLocalId(String localId) async => _store[localId];

  @override
  Future<List<CategoryModel>> getPendingCategories() async {
    return _store.values
        .where((e) => e.syncStatus != SyncStatus.synced)
        .toList();
  }

  @override
  Future<void> upsertAll(List<CategoryModel> categories) async {
    for (final item in categories) {
      _store[item.localId] = item;
    }
  }

  @override
  Future<void> upsertCategory(CategoryModel category) async {
    _store[category.localId] = category;
  }
}

class _FakeRemoteDataSource extends CategoryRemoteDataSource {
  _FakeRemoteDataSource() : super(Dio());

  List<CategoryModel> serverItems = [];
  int nextServerId = 100;
  DioException? nextError;

  @override
  Future<List<CategoryModel>> getCategories() async {
    if (nextError != null) throw nextError!;
    return List.of(serverItems);
  }

  @override
  Future<CategoryModel> createCategory(CategoryModel localCategory) async {
    if (nextError != null) throw nextError!;
    final created = CategoryModel(
      localId: CategoryModel.serverLocalId(nextServerId),
      serverId: nextServerId++,
      name: localCategory.name,
      createAt: localCategory.createAt,
      syncStatus: SyncStatus.synced,
    );
    serverItems.add(created);
    return created;
  }

  @override
  Future<CategoryModel> updateCategory(CategoryModel category) async {
    if (nextError != null) throw nextError!;
    final idx = serverItems.indexWhere((e) => e.serverId == category.serverId);
    final updated = CategoryModel.fromEntity(
      category.copyWith(syncStatus: SyncStatus.synced, clearPreviousName: true),
    );
    if (idx != -1) {
      serverItems[idx] = updated;
    }
    return updated;
  }

  @override
  Future<void> deleteCategory(int serverId) async {
    if (nextError != null) throw nextError!;
    serverItems.removeWhere((e) => e.serverId == serverId);
  }
}

class _FakeNetworkService extends NetworkService {
  _FakeNetworkService() : super(connectivity: Connectivity());
}

void main() {
  group('CategoryRepositoryImpl Offline-First', () {
    late _InMemoryLocalSource localSource;
    late _FakeRemoteDataSource remoteSource;
    late _FakeNetworkService networkService;
    late CategoryRepositoryImpl repository;

    setUp(() {
      localSource = _InMemoryLocalSource();
      remoteSource = _FakeRemoteDataSource();
      networkService = _FakeNetworkService();
      repository = CategoryRepositoryImpl(
        remoteDataSource: remoteSource,
        localSource: localSource,
        networkService: networkService,
      );
    });

    test('creates locally as pendingCreate when offline and syncs later', () async {
      networkService.isOnline.value = false;

      final created = await repository.createCategory(name: 'Offline Tech');
      expect(created.syncStatus, SyncStatus.pendingCreate);
      expect(created.serverId, isNull);

      networkService.isOnline.value = true;
      final syncResult = await repository.sync();

      expect(syncResult.pushedCount, 1);
      final locals = await repository.getLocalCategories();
      expect(locals.length, 1);
      expect(locals.first.syncStatus, SyncStatus.synced);
      expect(locals.first.serverId, 100);
    });

    test('rolls back local update when server rejects with 400', () async {
      networkService.isOnline.value = true;
      final initial = await repository.createCategory(name: 'Valid Name');

      remoteSource.nextError = DioException(
        requestOptions: RequestOptions(path: '/api/Categories/${initial.serverId}'),
        type: DioExceptionType.badResponse,
        response: Response<Map<String, dynamic>>(
          requestOptions: RequestOptions(path: '/api/Categories/${initial.serverId}'),
          statusCode: 400,
          data: <String, dynamic>{'title': 'Invalid name', 'status': 400},
        ),
      );

      await expectLater(
        () => repository.updateCategory(category: initial, newName: 'Bad'),
        throwsException,
      );

      final locals = await repository.getLocalCategories();
      expect(locals.single.name, 'Valid Name');
      expect(locals.single.syncStatus, SyncStatus.synced);
    });

    test('deleteLocalOnly removes only from local storage', () async {
      networkService.isOnline.value = true;
      final created = await repository.createCategory(name: 'Keep On Server');

      await repository.deleteLocalOnly(created);

      expect(await repository.getLocalCategories(), isEmpty);
      expect(remoteSource.serverItems.length, 1);
    });
  });
}
