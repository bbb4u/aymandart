import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../domain/entities/category.dart';

/// Choice returned by [DeleteCategoryDialog].
enum DeleteActionChoice {
  localOnly,
  permanent,
}

/// Dual-delete confirmation dialog letting the user choose between
/// local-only removal and permanent server-synced deletion.
class DeleteCategoryDialog extends StatelessWidget {
  const DeleteCategoryDialog({
    super.key,
    required this.category,
  });

  final Category category;

  static Future<DeleteActionChoice?> show(Category category) {
    return Get.dialog<DeleteActionChoice>(
      DeleteCategoryDialog(category: category),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AlertDialog(
      title: const Text('خيارات حذف القسم'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'اختر طريقة حذف القسم "${category.name}":',
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          _OptionTile(
            icon: Icons.phonelink_erase_rounded,
            color: Colors.orange.shade800,
            title: 'إزالة من الهاتف فقط',
            subtitle: 'يحذف السجل محلياً فقط دون المساس بالخادم.',
            onTap: () => Get.back(result: DeleteActionChoice.localOnly),
          ),
          const SizedBox(height: 8),
          _OptionTile(
            icon: Icons.delete_forever_rounded,
            color: theme.colorScheme.error,
            title: 'حذف نهائي',
            subtitle:
                'يحذف القسم محلياً ومن الخادم (أو يُجدول للحذف عند عودة الاتصال).',
            onTap: () => Get.back(result: DeleteActionChoice.permanent),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Get.back<DeleteActionChoice>(),
          child: const Text('إلغاء'),
        ),
      ],
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color.withAlpha(18),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Icon(icon, color: color),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
