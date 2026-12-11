import '../entities/category.dart';

/// Contract for full CRUD operations on Categories.
abstract class CategoryRepository {
  Future<List<Category>> getCategories();

  Future<Category> createCategory({required String name});

  Future<Category> updateCategory({
    required Category category,
    required String newName,
  });

  Future<void> deleteCategory(int id);
}
