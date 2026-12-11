import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/errors/api_exception.dart';
import '../../../../core/network/network_service.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/storage/token_storage_service.dart';
import '../../data/datasources/category_local_source.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/sync_status.dart';
import '../../domain/repositories/category_repository.dart';

/// GetX controller managing Offline-First CRUD, dual-storage stats, and auto-sync.
class CategoryController extends GetxController {
  CategoryController({
    required CategoryRepository categoryRepository,
    required CategoryLocalSource localSource,
    required TokenStorageService tokenStorage,
    required NetworkService networkService,
    required this.isUsingHive,
  })  : _categoryRepository = categoryRepository,
        _localSource = localSource,
        _tokenStorage = tokenStorage,
        _network = networkService;

  final CategoryRepository _categoryRepository;
  final CategoryLocalSource _localSource;
  final TokenStorageService _tokenStorage;
  final NetworkService _network;

  /// Indicates whether Hive (true) or Drift (false) is active.
  final bool isUsingHive;

  final categories = <Category>[].obs;
  final allStoredCategories = <Category>[].obs;

  final isLoading = false.obs;
  final isSyncing = false.obs;
  final isMutating = false.obs;
  final errorMessage = RxnString();

  Worker? _connectivityWorker;

  String? get userEmail => _tokenStorage.userEmail;
  bool get isOnline => _network.isOnline.value;

  int get syncedCount => allStoredCategories
      .where((c) => c.syncStatus == SyncStatus.synced)
      .length;

  int get pendingCreateCount => allStoredCategories
      .where((c) => c.syncStatus == SyncStatus.pendingCreate)
      .length;

  int get pendingUpdateCount => allStoredCategories
      .where((c) => c.syncStatus == SyncStatus.pendingUpdate)
      .length;

  int get pendingDeleteCount => allStoredCategories
      .where((c) => c.syncStatus == SyncStatus.pendingDelete)
      .length;

  int get pendingTotalCount =>
      pendingCreateCount + pendingUpdateCount + pendingDeleteCount;

  @override
  void onInit() {
    super.onInit();
    _connectivityWorker = ever<bool>(_network.isOnline, (online) {
      if (online) {
        syncCategories(silent: false);
      }
    });
    fetchCategories();
  }

  @override
  void onClose() {
    _connectivityWorker?.dispose();
    super.onClose();
  }

  Future<void> _reloadFromLocal() async {
    final active = await _categoryRepository.getLocalCategories();
    final all = await _categoryRepository.getAllLocalCategories();
    categories.assignAll(active);
    allStoredCategories.assignAll(all);
  }

  Future<void> fetchCategories({bool isRefresh = false}) async {
    if (!isRefresh && categories.isEmpty) {
      isLoading.value = true;
    }
    errorMessage.value = null;

    try {
      await _reloadFromLocal();

      if (_network.isOnline.value) {
        await syncCategories(silent: !isRefresh);
      } else if (isRefresh) {
        _showSnackbar(
          title: 'وضع عدم الاتصال',
          message: 'تم عرض البيانات المخزنة محلياً.',
          isError: false,
          backgroundColor: Colors.orange.shade700,
        );
      }
    } on ApiException catch (e) {
      if (categories.isEmpty) {
        errorMessage.value = e.message;
      } else {
        _showSnackbar(
          title: 'تعذر التحديث',
          message: e.message,
          isError: true,
        );
      }
    } finally {
      isLoading.value = false;
    }
  }

  /// Executes two-phase sync: Phase 1 Push Pending, Phase 2 Pull & Merge.
  Future<void> syncCategories({bool silent = false}) async {
    if (isSyncing.value) return;
    if (!_network.isOnline.value) {
      if (!silent) {
        _showSnackbar(
          title: 'لا يوجد اتصال بالإنترنت',
          message: 'ستبدأ المزامنة تلقائياً فور عودة الاتصال.',
          isError: false,
          backgroundColor: Colors.orange.shade700,
        );
      }
      return;
    }

    isSyncing.value = true;
    try {
      final result = await _categoryRepository.sync();
      await _reloadFromLocal();

      if (result.hasRollbacks) {
        _showSnackbar(
          title: 'تم التراجع عن تغييرات مرفوضة (${result.rolledBackCount})',
          message: result.rollbackErrors.join('\n'),
          isError: true,
        );
      } else if (!silent && result.pushedCount > 0) {
        _showSnackbar(
          title: 'اكتملت المزامنة',
          message: 'تمت مزامنة ${result.pushedCount} عملية مع الخادم بنجاح.',
          isError: false,
        );
      }
    } on ApiException catch (e) {
      if (categories.isEmpty) {
        errorMessage.value = e.message;
      } else if (!silent) {
        _showSnackbar(
          title: 'تعذر إتمام المزامنة',
          message: e.message,
          isError: true,
        );
      }
    } finally {
      isSyncing.value = false;
    }
  }

  Future<bool> addCategory(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty || isMutating.value) return false;

    isMutating.value = true;
    try {
      final created = await _categoryRepository.createCategory(name: trimmed);
      await _reloadFromLocal();

      final isPending = created.syncStatus == SyncStatus.pendingCreate;
      _showSnackbar(
        title: isPending ? 'حُفظ محلياً (بانتظار الإضافة)' : 'تمت الإضافة',
        message: isPending
            ? 'تم حفظ "${created.name}" محلياً وسيُرفع عند عودة الاتصال.'
            : 'تم إضافة القسم "${created.name}" ومزامنته.',
        isError: false,
        backgroundColor: isPending ? Colors.amber.shade800 : null,
      );
      return true;
    } on ApiException catch (e) {
      await _reloadFromLocal();
      _showSnackbar(
        title: 'تم التراجع (رفض الخادم)',
        message: e.message,
        isError: true,
      );
      return false;
    } finally {
      isMutating.value = false;
    }
  }

  Future<bool> updateCategory(Category category, String newName) async {
    final trimmed = newName.trim();
    if (trimmed.isEmpty || isMutating.value) return false;

    isMutating.value = true;
    try {
      final updated = await _categoryRepository.updateCategory(
        category: category,
        newName: trimmed,
      );
      await _reloadFromLocal();

      final isPending = updated.syncStatus != SyncStatus.synced;
      _showSnackbar(
        title: isPending ? 'حُفظ التعديل محلياً' : 'تم التحديث',
        message: isPending
            ? 'تم تعديل "${updated.name}" محلياً وسيُزامن عند الاتصال.'
            : 'تم تعديل القسم إلى "${updated.name}" بنجاح.',
        isError: false,
        backgroundColor: isPending ? Colors.blue.shade700 : null,
      );
      return true;
    } on ApiException catch (e) {
      await _reloadFromLocal();
      _showSnackbar(
        title: 'تم التراجع عن التعديل',
        message: e.message,
        isError: true,
      );
      return false;
    } finally {
      isMutating.value = false;
    }
  }

  /// Removes the category from local phone storage only.
  Future<void> deleteLocalOnly(Category category) async {
    if (isMutating.value) return;

    isMutating.value = true;
    try {
      await _categoryRepository.deleteLocalOnly(category);
      await _reloadFromLocal();
      _showSnackbar(
        title: 'تمت الإزالة من الهاتف',
        message: 'تمت إزالة "${category.name}" من التخزين المحلي فقط.',
        isError: false,
        backgroundColor: Colors.blueGrey.shade700,
      );
    } finally {
      isMutating.value = false;
    }
  }

  /// Marks as pendingDelete locally first and deletes from server when online.
  Future<void> deletePermanently(Category category) async {
    if (isMutating.value) return;

    isMutating.value = true;
    try {
      await _categoryRepository.deletePermanently(category);
      await _reloadFromLocal();

      final queuedForSync = !_network.isOnline.value && category.serverId != null;
      _showSnackbar(
        title: queuedForSync ? 'بانتظار الحذف النهائي' : 'تم الحذف النهائي',
        message: queuedForSync
            ? 'تمت إزالة "${category.name}" وسيُحذف من الخادم عند عودة الاتصال.'
            : 'تم حذف القسم "${category.name}" نهائياً.',
        isError: false,
      );
    } on ApiException catch (e) {
      await _reloadFromLocal();
      _showSnackbar(
        title: 'تم التراجع عن الحذف',
        message: e.message,
        isError: true,
      );
    } finally {
      isMutating.value = false;
    }
  }

  Future<void> logout() async {
    await _tokenStorage.clearSession();
    await _localSource.clearAll();
    Get.offAllNamed(AppRoutes.login);
  }

  void _showSnackbar({
    required String title,
    required String message,
    required bool isError,
    Color? backgroundColor,
  }) {
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
      backgroundColor: backgroundColor ??
          (isError ? Colors.red.shade700 : Colors.green.shade700),
      colorText: Colors.white,
      duration: const Duration(seconds: 3),
    );
  }
}
