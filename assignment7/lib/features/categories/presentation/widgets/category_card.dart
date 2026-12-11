import 'package:flutter/material.dart';

import '../../domain/entities/category.dart';
import '../../domain/entities/sync_status.dart';

/// Card displaying a [Category] with its synchronization status badge (Green/Yellow/Blue).
class CategoryCard extends StatelessWidget {
  const CategoryCard({
    super.key,
    required this.category,
    required this.onEdit,
    required this.onDelete,
  });

  final Category category;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final createdLabel = _formatDate(category.createAt);
    final badge = _badgeConfig(category.syncStatus);

    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: theme.colorScheme.primaryContainer,
              foregroundColor: theme.colorScheme.onPrimaryContainer,
              child: Text(
                category.serverId != null ? '#${category.serverId}' : 'محلي',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          category.name.isEmpty ? 'قسم بدون اسم' : category.name,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      _StatusBadge(config: badge),
                    ],
                  ),
                  if (createdLabel != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      'تاريخ الإنشاء: $createdLabel',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            IconButton(
              tooltip: 'تعديل القسم',
              icon: Icon(
                Icons.edit_outlined,
                color: theme.colorScheme.primary,
              ),
              onPressed: onEdit,
            ),
            IconButton(
              tooltip: 'خيارات الحذف',
              icon: Icon(
                Icons.delete_outline,
                color: theme.colorScheme.error,
              ),
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }

  _BadgeConfig _badgeConfig(SyncStatus status) {
    switch (status) {
      case SyncStatus.synced:
        return _BadgeConfig(
          label: 'متزامن',
          icon: Icons.cloud_done_outlined,
          foreground: Colors.green.shade800,
          background: Colors.green.shade50,
          border: Colors.green.shade300,
        );
      case SyncStatus.pendingCreate:
        return _BadgeConfig(
          label: 'بانتظار الإضافة',
          icon: Icons.cloud_upload_outlined,
          foreground: Colors.amber.shade900,
          background: Colors.amber.shade50,
          border: Colors.amber.shade400,
        );
      case SyncStatus.pendingUpdate:
        return _BadgeConfig(
          label: 'بانتظار التعديل',
          icon: Icons.sync_outlined,
          foreground: Colors.blue.shade800,
          background: Colors.blue.shade50,
          border: Colors.blue.shade300,
        );
      case SyncStatus.pendingDelete:
        return _BadgeConfig(
          label: 'بانتظار الحذف',
          icon: Icons.delete_sweep_outlined,
          foreground: Colors.red.shade800,
          background: Colors.red.shade50,
          border: Colors.red.shade300,
        );
    }
  }

  String? _formatDate(DateTime? date) {
    if (date == null) return null;
    final local = date.toLocal();
    final year = local.year.toString().padLeft(4, '0');
    final month = local.month.toString().padLeft(2, '0');
    final day = local.day.toString().padLeft(2, '0');
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '$year-$month-$day $hour:$minute';
  }
}

class _BadgeConfig {
  const _BadgeConfig({
    required this.label,
    required this.icon,
    required this.foreground,
    required this.background,
    required this.border,
  });

  final String label;
  final IconData icon;
  final Color foreground;
  final Color background;
  final Color border;
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.config});

  final _BadgeConfig config;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: config.background,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: config.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(config.icon, size: 13, color: config.foreground),
          const SizedBox(width: 4),
          Text(
            config.label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: config.foreground,
            ),
          ),
        ],
      ),
    );
  }
}
