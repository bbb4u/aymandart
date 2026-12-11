import 'package:dio/dio.dart';

import '../../../../core/constants/api_constants.dart';
import '../../domain/entities/category.dart';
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

  Future<CategoryModel> createCategory({required String name}) async {
    final payload = CategoryModel(
      id: 0,
      name: name,
      createAt: DateTime.now().toUtc(),
    );

    final response = await _dio.post<dynamic>(
      ApiConstants.categories,
      data: payload.toCreateJson(),
    );

    if (response.data is Map) {
      final map = (response.data as Map)
          .map((k, v) => MapEntry(k.toString(), v));
      return CategoryModel.fromJson(map);
    }

    return payload;
  }

  Future<CategoryModel> updateCategory({
    required Category category,
    required String newName,
  }) async {
    final updated = CategoryModel(
      id: category.id,
      name: newName.trim(),
      createAt: category.createAt ?? DateTime.now().toUtc(),
    );

    final response = await _dio.put<dynamic>(
      ApiConstants.categoryById(category.id),
      data: updated.toUpdateJson(),
    );

    if (response.data is Map) {
      final map = (response.data as Map)
          .map((k, v) => MapEntry(k.toString(), v));
      return CategoryModel.fromJson(map);
    }

    return updated;
  }

  Future<void> deleteCategory(int id) async {
    await _dio.delete<void>(ApiConstants.categoryById(id));
  }
}
