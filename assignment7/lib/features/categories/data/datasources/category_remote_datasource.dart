import 'package:dio/dio.dart';

import '../../../../core/constants/api_constants.dart';
import '../models/category_model.dart';

/// Remote data source communicating with `/api/Categories` endpoints.
class CategoryRemoteDataSource {
  const CategoryRemoteDataSource(this._dio);

  final Dio _dio;

  Future<List<CategoryModel>> getCategories() async {
    final response = await _dio.get<List<dynamic>>(ApiConstants.categories);
    final rawList = response.data ?? const [];

    return rawList
        .whereType<Map>()
        .map(
          (item) => CategoryModel.fromJson(
            item.map((k, v) => MapEntry(k.toString(), v)),
          ),
        )
        .toList();
  }

  Future<CategoryModel> createCategory(CategoryModel localCategory) async {
    final response = await _dio.post<dynamic>(
      ApiConstants.categories,
      data: localCategory.toCreateJson(),
    );

    if (response.data is Map) {
      final map = (response.data as Map)
          .map((k, v) => MapEntry(k.toString(), v));
      return CategoryModel.fromJson(map);
    }

    return localCategory;
  }

  Future<CategoryModel> updateCategory(CategoryModel category) async {
    final serverId = category.serverId;
    if (serverId == null) {
      throw StateError('Cannot update a category without a serverId.');
    }

    final response = await _dio.put<dynamic>(
      ApiConstants.categoryById(serverId),
      data: category.toUpdateJson(),
    );

    if (response.data is Map) {
      final map = (response.data as Map)
          .map((k, v) => MapEntry(k.toString(), v));
      return CategoryModel.fromJson(map);
    }

    return CategoryModel.fromEntity(category);
  }

  Future<void> deleteCategory(int serverId) async {
    await _dio.delete<void>(ApiConstants.categoryById(serverId));
  }
}
