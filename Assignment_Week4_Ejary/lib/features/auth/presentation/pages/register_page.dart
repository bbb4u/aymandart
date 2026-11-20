import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_strings.dart';
import '../../domain/entities/user_entity.dart';
import '../controllers/auth_controller.dart';

class RegisterPage extends GetView<AuthController> {
  const RegisterPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.register.tr),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppDimensions.p24),
          child: Form(
            key: controller.registerFormKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  AppStrings.register.tr,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 6),
                Text(
                  'انضم إلى شبكة إيجاري المعتمدة لتوثيق العقود والوحدات',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 24),
                // Role Selector
                Text(
                  AppStrings.userRole.tr,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Obx(
                  () => Row(
                    children: [
                      Expanded(
                        child: ChoiceChip(
                          label: Center(child: Text(AppStrings.tenant.tr)),
                          selected: controller.selectedRole.value == UserRole.tenant,
                          onSelected: (_) => controller.setRole(UserRole.tenant),
                          selectedColor: AppColors.primarySoft,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ChoiceChip(
                          label: Center(child: Text(AppStrings.landlord.tr)),
                          selected: controller.selectedRole.value == UserRole.landlord,
                          onSelected: (_) => controller.setRole(UserRole.landlord),
                          selectedColor: AppColors.primarySoft,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: controller.fullNameController,
                  decoration: InputDecoration(
                    labelText: AppStrings.fullName.tr,
                    prefixIcon: const Icon(Icons.person_outline),
                  ),
                  validator: (val) =>
                      val == null || val.trim().isEmpty ? 'يرجى إدخال الاسم' : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: controller.nationalIdController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: AppStrings.nationalId.tr,
                    prefixIcon: const Icon(Icons.badge_outlined),
                  ),
                  validator: (val) => val == null || val.trim().length < 10
                      ? 'رقم الهوية يجب أن يكون 10 أرقام'
                      : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: controller.phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(
                    labelText: AppStrings.phone.tr,
                    prefixIcon: const Icon(Icons.phone_outlined),
                  ),
                  validator: (val) => val == null || val.trim().isEmpty
                      ? 'يرجى إدخال رقم الجوال'
                      : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: controller.emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    labelText: AppStrings.email.tr,
                    prefixIcon: const Icon(Icons.email_outlined),
                  ),
                  validator: (val) =>
                      val == null || !val.contains('@') ? 'بريد غير صحيح' : null,
                ),
                const SizedBox(height: 14),
                Obx(
                  () => TextFormField(
                    controller: controller.passwordController,
                    obscureText: !controller.isPasswordVisible.value,
                    decoration: InputDecoration(
                      labelText: AppStrings.password.tr,
                      prefixIcon: const Icon(Icons.lock_outline),
                      suffixIcon: IconButton(
                        icon: Icon(
                          controller.isPasswordVisible.value
                              ? Icons.visibility
                              : Icons.visibility_off,
                        ),
                        onPressed: controller.togglePasswordVisibility,
                      ),
                    ),
                    validator: (val) => val == null || val.length < 6
                        ? 'كلمة المرور يجب أن لا تقل عن 6 أحرف'
                        : null,
                  ),
                ),
                const SizedBox(height: 24),
                Obx(
                  () => ElevatedButton(
                    onPressed:
                        controller.isLoading.value ? null : controller.register,
                    child: controller.isLoading.value
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : Text(AppStrings.register.tr),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
