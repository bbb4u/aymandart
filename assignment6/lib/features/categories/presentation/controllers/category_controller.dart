import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/errors/api_exception.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/storage/token_storage_service.dart';
import '../../domain/entities/category.dart';
import '../../domain/repositories/category_repository.dart';

/// GetX controller managing reactive CRUD state for Categories.
class CategoryController extends GetxController {
  CategoryController({
    required CategoryRepository categoryRepository,
    required TokenStorageService tokenStorage,
  })  : _categoryRepository = categoryRepository,
        _tokenStorage = tokenStorage;

  final CategoryRepository _categoryRepository;
  final TokenStorageService _tokenStorage;

  final categories = <Category>[].obs;
  final isLoading = false.obs;
  final isMutating = false.obs;
  final errorMessage = RxnString();

  String? get userEmail => _tokenStorage.userEmail;

  @override
  void onInit() {
    super.onInit();
    fetchCategories();
  }

  Future<void> fetchCategories({bool isRefresh = false}) async {
    if (!isRefresh && categories.isEmpty) {
      isLoading.value = true;
    }
    errorMessage.value = null;

    try {
      final result = await _categoryRepository.getCategories();
      categories.assignAll(result);
    } on ApiException catch (e) {
      errorMessage.value = e.message;
      if (isRefresh && categories.isNotEmpty) {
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

  Future<bool> addCategory(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty || isMutating.value) return false;

    isMutating.value = true;
    try {
      final created = await _categoryRepository.createCategory(name: trimmed);
      categories.add(created);
      _showSnackbar(
        title: 'تمت الإضافة',
        message: 'تم إضافة القسم "${created.name}" بنجاح.',
        isError: false,
      );
      return true;
    } on ApiException catch (e) {
      _showSnackbar(
        title: 'فشل إضافة القسم',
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
      final index = categories.indexWhere((item) => item.id == category.id);
      if (index != -1) {
        categories[index] = updated;
      }
      _showSnackbar(
        title: 'تم التحديث',
        message: 'تم تعديل القسم إلى "${updated.name}".',
        isError: false,
      );
      return true;
    } on ApiException catch (e) {
      _showSnackbar(
        title: 'فشل تعديل القسم',
        message: e.message,
        isError: true,
      );
      return false;
    } finally {
      isMutating.value = false;
    }
  }

  Future<void> deleteCategory(Category category) async {
    if (isMutating.value) return;

    isMutating.value = true;
    try {
      await _categoryRepository.deleteCategory(category.id);
      categories.removeWhere((item) => item.id == category.id);
      _showSnackbar(
        title: 'تم الحذف',
        message: 'تم حذف القسم "${category.name}".',
        isError: false,
      );
    } on ApiException catch (e) {
      _showSnackbar(
        title: 'فشل حذف القسم',
        message: e.message,
        isError: true,
      );
    } finally {
      isMutating.value = false;
    }
  }

  Future<void> logout() async {
    await _tokenStorage.clearSession();
    Get.offAllNamed(AppRoutes.login);
  }

  void _showSnackbar({
    required String title,
    required String message,
    required bool isError,
  }) {
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
      backgroundColor: isError ? Colors.red.shade700 : Colors.green.shade700,
      colorText: Colors.white,
      duration: const Duration(seconds: 3),
    );
  }
}
