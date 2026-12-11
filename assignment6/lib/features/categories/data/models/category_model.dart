import '../../domain/entities/category.dart';

/// Data model mapping JSON payloads for `/api/Categories`.
class CategoryModel extends Category {
  const CategoryModel({
    required super.id,
    required super.name,
    super.createAt,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    final rawDate = json['createAt'] as String?;
    return CategoryModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: (json['name'] as String?) ?? '',
      createAt: rawDate != null ? DateTime.tryParse(rawDate) : null,
    );
  }

  Map<String, dynamic> toCreateJson() {
    return <String, dynamic>{
      'name': name.trim(),
      'createAt': (createAt ?? DateTime.now().toUtc()).toIso8601String(),
    };
  }

  Map<String, dynamic> toUpdateJson() {
    return <String, dynamic>{
      'id': id,
      'name': name.trim(),
      'createAt': (createAt ?? DateTime.now().toUtc()).toIso8601String(),
    };
  }
}
