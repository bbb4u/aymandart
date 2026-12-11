import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/category_controller.dart';

/// Displays synchronization statistics, active local engine, and manual sync button.
class SyncStatsBar extends GetView<CategoryController> {
  const SyncStatsBar({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Obx(() {
      final totalActive = controller.categories.length;
      final synced = controller.syncedCount;
      final pendingCreate = controller.pendingCreateCount;
      final pendingUpdate = controller.pendingUpdateCount;
      final pendingDelete = controller.pendingDeleteCount;
      final isSyncing = controller.isSyncing.value;

      return Container(
        width: double.infinity,
        margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.storage_rounded,
                  size: 16,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 6),
                Text(
                  controller.isUsingHive
                      ? 'المحرك المحلي: Hive (NoSQL)'
                      : 'المحرك المحلي: Drift (SQLite)',
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const Spacer(),
                FilledButton.tonalIcon(
                  onPressed: isSyncing ? null : () => controller.syncCategories(),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 34),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                  ),
                  icon: isSyncing
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.sync_rounded, size: 17),
                  label: Text(isSyncing ? 'جارٍ المزامنة...' : 'مزامنة'),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                _StatChip(
                  label: 'النشطة',
                  count: totalActive,
                  color: Colors.grey.shade800,
                  background: Colors.grey.shade100,
                ),
                _StatChip(
                  label: 'متزامن',
                  count: synced,
                  color: Colors.green.shade800,
                  background: Colors.green.shade50,
                ),
                _StatChip(
                  label: 'إضافة معلّقة',
                  count: pendingCreate,
                  color: Colors.amber.shade900,
                  background: Colors.amber.shade50,
                ),
                _StatChip(
                  label: 'تعديل معلّق',
                  count: pendingUpdate,
                  color: Colors.blue.shade800,
                  background: Colors.blue.shade50,
                ),
                if (pendingDelete > 0)
                  _StatChip(
                    label: 'حذف معلّق',
                    count: pendingDelete,
                    color: Colors.red.shade800,
                    background: Colors.red.shade50,
                  ),
              ],
            ),
          ],
        ),
      );
    });
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({
    required this.label,
    required this.count,
    required this.color,
    required this.background,
  });

  final String label;
  final int count;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        '$label: $count',
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}
