import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../domain/entities/category.dart';
import '../controllers/category_controller.dart';
import '../widgets/category_card.dart';
import '../widgets/category_form_dialog.dart';
import '../widgets/category_state_views.dart';

/// Protected Categories CRUD screen (`/categories`) using reactive [Obx] states.
class CategoriesPage extends GetView<CategoryController> {
  const CategoriesPage({super.key});

  Future<void> _confirmDelete(Category category) async {
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('تأكيد الحذف'),
        content: Text('هل تريد حذف القسم "${category.name}"؟'),
        actions: [
          TextButton(
            onPressed: () => Get.back<bool>(result: false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Get.back<bool>(result: true),
            style: FilledButton.styleFrom(
              minimumSize: const Size(88, 40),
              backgroundColor: Colors.red.shade700,
            ),
            child: const Text('حذف'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await controller.deleteCategory(category);
    }
  }

  Future<void> _confirmLogout() async {
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('تسجيل الخروج'),
        content: const Text('هل أنت متأكد من رغبتك في تسجيل الخروج؟'),
        actions: [
          TextButton(
            onPressed: () => Get.back<bool>(result: false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Get.back<bool>(result: true),
            style: FilledButton.styleFrom(minimumSize: const Size(88, 40)),
            child: const Text('خروج'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await controller.logout();
    }
  }

  @override
  Widget build(BuildContext context) {
    final email = controller.userEmail;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('إدارة الأقسام'),
            if (email != null)
              Text(
                email,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'تحديث',
            onPressed: () => controller.fetchCategories(isRefresh: true),
            icon: const Icon(Icons.refresh_rounded),
          ),
          IconButton(
            tooltip: 'تسجيل الخروج',
            onPressed: _confirmLogout,
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => CategoryFormDialog.show(),
        icon: const Icon(Icons.add),
        label: const Text('قسم جديد'),
      ),
      body: Obx(() {
        if (controller.isLoading.value && controller.categories.isEmpty) {
          return const CategoryLoadingView();
        }

        if (controller.errorMessage.value != null &&
            controller.categories.isEmpty) {
          return RefreshIndicator(
            onRefresh: () => controller.fetchCategories(isRefresh: true),
            child: CategoryErrorView(
              message: controller.errorMessage.value!,
              onRetry: () => controller.fetchCategories(),
            ),
          );
        }

        if (controller.categories.isEmpty) {
          return RefreshIndicator(
            onRefresh: () => controller.fetchCategories(isRefresh: true),
            child: CategoryEmptyView(
              onAddPressed: () => CategoryFormDialog.show(),
            ),
          );
        }

        return Column(
          children: [
            if (controller.isMutating.value) const LinearProgressIndicator(),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () => controller.fetchCategories(isRefresh: true),
                child: ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
                  itemCount: controller.categories.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final category = controller.categories[index];
                    return CategoryCard(
                      category: category,
                      onEdit: () =>
                          CategoryFormDialog.show(category: category),
                      onDelete: () => _confirmDelete(category),
                    );
                  },
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}
