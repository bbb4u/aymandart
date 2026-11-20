import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/services/auth_service.dart';
import '../../../../routes/app_routes.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';

/// AuthController manages login, registration, and form state reactively.
class AuthController extends GetxController {
  final AuthRepository _authRepository = Get.find<AuthRepository>();
  final AuthService _authService = Get.find<AuthService>();

  final GlobalKey<FormState> loginFormKey = GlobalKey<FormState>();
  final GlobalKey<FormState> registerFormKey = GlobalKey<FormState>();

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController fullNameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController nationalIdController = TextEditingController();

  final RxBool isPasswordVisible = false.obs;
  final RxBool isLoading = false.obs;
  final Rx<UserRole> selectedRole = UserRole.tenant.obs;

  void togglePasswordVisibility() {
    isPasswordVisible.value = !isPasswordVisible.value;
  }

  void setRole(UserRole role) {
    selectedRole.value = role;
  }

  void quickFillTenant() {
    emailController.text = 'tenant.ayman@ejary.sa';
    passwordController.text = '123456';
  }

  void quickFillLandlord() {
    emailController.text = 'landlord.khaled@ejary.sa';
    passwordController.text = '123456';
  }

  Future<void> login() async {
    if (!loginFormKey.currentState!.validate()) return;

    try {
      isLoading.value = true;
      final user = await _authRepository.login(
        email: emailController.text.trim(),
        password: passwordController.text,
      );

      await _authService.setSession(user, 'demo_token_${user.id}');

      Get.snackbar(
        AppStrings.success.tr,
        AppStrings.loginSuccess.tr,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.shade700,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
      );

      Get.offAllNamed(AppRoutes.mainNav);
    } catch (e) {
      Get.snackbar(
        AppStrings.errorOccurred.tr,
        e.toString().replaceAll('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade700,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> register() async {
    if (!registerFormKey.currentState!.validate()) return;

    try {
      isLoading.value = true;
      final user = await _authRepository.register(
        fullName: fullNameController.text.trim(),
        email: emailController.text.trim(),
        phone: phoneController.text.trim(),
        nationalId: nationalIdController.text.trim(),
        password: passwordController.text,
        role: selectedRole.value,
      );

      await _authService.setSession(user, 'demo_token_${user.id}');

      Get.snackbar(
        AppStrings.success.tr,
        AppStrings.registerSuccess.tr,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.shade700,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
      );

      Get.offAllNamed(AppRoutes.mainNav);
    } catch (e) {
      Get.snackbar(
        AppStrings.errorOccurred.tr,
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade700,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
      );
    } finally {
      isLoading.value = false;
    }
  }

  void continueAsGuest() {
    Get.offAllNamed(AppRoutes.mainNav);
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    fullNameController.dispose();
    phoneController.dispose();
    nationalIdController.dispose();
    super.onClose();
  }
}
