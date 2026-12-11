import 'package:flutter_categories_clean_app/features/categories/data/models/category_model.dart';
import 'package:flutter_categories_clean_app/features/categories/domain/entities/sync_status.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CategoryModel', () {
    test('parses valid remote JSON payload with synced status', () {
      final model = CategoryModel.fromJson(<String, dynamic>{
        'id': 7,
        'name': 'Electronics',
        'createAt': '2026-12-11T10:00:00Z',
      });

      expect(model.serverId, 7);
      expect(model.localId, 'srv_7');
      expect(model.name, 'Electronics');
      expect(model.syncStatus, SyncStatus.synced);
      expect(model.createAt, DateTime.utc(2026, 12, 11, 10, 0, 0));
    });

    test('round-trips local JSON preserving SyncStatus and previousName', () {
      final model = CategoryModel(
        localId: 'srv_5',
        serverId: 5,
        name: 'Updated Books',
        previousName: 'Books',
        syncStatus: SyncStatus.pendingUpdate,
        createAt: DateTime.utc(2026, 12, 11, 12, 0, 0),
        updatedAt: DateTime.utc(2026, 12, 11, 13, 0, 0),
      );

      final restored = CategoryModel.fromLocalJson(model.toLocalJson());

      expect(restored.localId, 'srv_5');
      expect(restored.serverId, 5);
      expect(restored.name, 'Updated Books');
      expect(restored.previousName, 'Books');
      expect(restored.syncStatus, SyncStatus.pendingUpdate);
    });

    test('serializes update payload with serverId and trimmed name', () {
      final model = CategoryModel(
        localId: 'srv_5',
        serverId: 5,
        name: '  Books  ',
        createAt: DateTime.utc(2026, 12, 11, 12, 0, 0),
      );

      final json = model.toUpdateJson();

      expect(json['id'], 5);
      expect(json['name'], 'Books');
      expect(json['createAt'], '2026-12-11T12:00:00.000Z');
    });
  });
}
