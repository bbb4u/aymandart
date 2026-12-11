/// Domain entity representing a Category.
class Category {
  const Category({
    required this.id,
    required this.name,
    this.createAt,
  });

  final int id;
  final String name;
  final DateTime? createAt;

  Category copyWith({
    int? id,
    String? name,
    DateTime? createAt,
  }) {
    return Category(
      id: id ?? this.id,
      name: name ?? this.name,
      createAt: createAt ?? this.createAt,
    );
  }
}
