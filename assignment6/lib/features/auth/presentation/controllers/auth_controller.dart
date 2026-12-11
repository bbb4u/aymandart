import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/errors/api_exception.dart';
import '../../../../core/routes/app_routes.dart';
import '../../domain/repositories/auth_repository.dart';

/// GetX controller managing authentication state and navigation flows.
class AuthController extends GetxController {
  AuthController(this._authRepository);

  final AuthRepository _authRepository;

  final isLoading = false.obs;
  final errorMessage = RxnString();
  final obscurePassword = true.obs;
  final obscureConfirmPassword = true.obs;

  String? get userEmail => _authRepository.currentUserEmail;

  void togglePasswordVisibility() {
    obscurePassword.value = !obscurePassword.value;
  }

  void toggleConfirmPasswordVisibility() {
    obscureConfirmPassword.value = !obscureConfirmPassword.value;
  }

  void clearError() {
    errorMessage.value = null;
  }

  Future<void> login({
    required String email,
    required String password,
  }) async {
    if (isLoading.value) return;

    isLoading.value = true;
    errorMessage.value = null;

    try {
      await _authRepository.login(email: email, password: password);
      Get.offAllNamed(AppRoutes.categories);
    } on ApiException catch (e) {
      errorMessage.value = e.message;
      _showFeedbackSnackbar(
        title: 'فشل تسجيل الدخول',
        message: e.message,
        isError: true,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> register({
    required String email,
    required String password,
  }) async {
    if (isLoading.value) return;

    isLoading.value = true;
    errorMessage.value = null;

    try {
      await _authRepository.register(email: email, password: password);
      _showFeedbackSnackbar(
        title: 'تم إنشاء الحساب بنجاح',
        message: 'يمكنك الآن تسجيل الدخول باستخدام بريدك الإلكتروني.',
        isError: false,
      );
      Get.offNamed(AppRoutes.login, arguments: email.trim());
    } on ApiException catch (e) {
      errorMessage.value = e.message;
      _showFeedbackSnackbar(
        title: 'تعذر إنشاء الحساب',
        message: e.message,
        isError: true,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout() async {
    await _authRepository.logout();
    Get.offAllNamed(AppRoutes.login);
  }

  void _showFeedbackSnackbar({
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
      duration: const Duration(seconds: 4),
    );
  }
}
