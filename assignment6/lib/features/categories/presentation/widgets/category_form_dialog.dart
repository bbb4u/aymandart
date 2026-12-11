import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../domain/entities/category.dart';
import '../controllers/category_controller.dart';

/// Shared dialog for creating a new category or editing an existing one.
class CategoryFormDialog extends StatefulWidget {
  const CategoryFormDialog({
    super.key,
    this.existingCategory,
  });

  final Category? existingCategory;

  static Future<void> show({Category? category}) {
    return Get.dialog<void>(
      CategoryFormDialog(existingCategory: category),
      barrierDismissible: false,
    );
  }

  @override
  State<CategoryFormDialog> createState() => _CategoryFormDialogState();
}

class _CategoryFormDialogState extends State<CategoryFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  final CategoryController _controller = Get.find<CategoryController>();

  bool get _isEditing => widget.existingCategory != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.existingCategory?.name ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final name = _nameController.text;
    final success = _isEditing
        ? await _controller.updateCategory(widget.existingCategory!, name)
        : await _controller.addCategory(name);

    if (success && mounted) {
      Get.back<void>();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(_isEditing ? 'تعديل اسم القسم' : 'إضافة قسم جديد'),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _nameController,
          autofocus: true,
          maxLength: 100,
          textInputAction: TextInputAction.done,
          onFieldSubmitted: (_) => _submit(),
          decoration: const InputDecoration(
            labelText: 'اسم القسم',
            hintText: 'مثال: الإلكترونيات',
          ),
          validator: (value) {
            final trimmed = value?.trim() ?? '';
            if (trimmed.isEmpty) {
              return 'يرجى إدخال اسم القسم';
            }
            if (trimmed.length > 100) {
              return 'الحد الأقصى لاسم القسم 100 حرف';
            }
            return null;
          },
        ),
      ),
      actions: [
        Obx(
          () => TextButton(
            onPressed:
                _controller.isMutating.value ? null : () => Get.back<void>(),
            child: const Text('إلغاء'),
          ),
        ),
        Obx(
          () => FilledButton(
            onPressed: _controller.isMutating.value ? null : _submit,
            style: FilledButton.styleFrom(
              minimumSize: const Size(96, 42),
            ),
            child: _controller.isMutating.value
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : Text(_isEditing ? 'حفظ' : 'إضافة'),
          ),
        ),
      ],
    );
  }
}
