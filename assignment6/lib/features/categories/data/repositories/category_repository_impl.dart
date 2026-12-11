import '../../../../core/errors/api_error_handler.dart';
import '../../domain/entities/category.dart';
import '../../domain/repositories/category_repository.dart';
import '../datasources/category_remote_datasource.dart';

/// Implementation of [CategoryRepository] delegating to [CategoryRemoteDataSource].
class CategoryRepositoryImpl implements CategoryRepository {
  const CategoryRepositoryImpl(this._remoteDataSource);

  final CategoryRemoteDataSource _remoteDataSource;

  @override
  Future<List<Category>> getCategories() async {
    try {
      return await _remoteDataSource.getCategories();
    } catch (error) {
      throw ApiErrorHandler.handle(error);
    }
  }

  @override
  Future<Category> createCategory({required String name}) async {
    try {
      return await _remoteDataSource.createCategory(name: name);
    } catch (error) {
      throw ApiErrorHandler.handle(error);
    }
  }

  @override
  Future<Category> updateCategory({
    required Category category,
    required String newName,
  }) async {
    try {
      return await _remoteDataSource.updateCategory(
        category: category,
        newName: newName,
      );
    } catch (error) {
      throw ApiErrorHandler.handle(error);
    }
  }

  @override
  Future<void> deleteCategory(int id) async {
    try {
      await _remoteDataSource.deleteCategory(id);
    } catch (error) {
      throw ApiErrorHandler.handle(error);
    }
  }
}
