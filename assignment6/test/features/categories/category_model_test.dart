import 'package:flutter_categories_clean_app/features/categories/data/models/category_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CategoryModel', () {
    test('parses valid JSON payload correctly', () {
      final model = CategoryModel.fromJson(<String, dynamic>{
        'id': 7,
        'name': 'Electronics',
        'createAt': '2026-12-11T10:00:00Z',
      });

      expect(model.id, 7);
      expect(model.name, 'Electronics');
      expect(model.createAt, DateTime.utc(2026, 12, 11, 10, 0, 0));
    });

    test('serializes update payload with id and trimmed name', () {
      final model = CategoryModel(
        id: 5,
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
