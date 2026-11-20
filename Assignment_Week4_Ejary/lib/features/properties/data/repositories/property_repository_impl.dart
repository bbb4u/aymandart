import '../../domain/entities/property_entity.dart';
import '../../domain/repositories/property_repository.dart';
import '../datasources/property_local_datasource.dart';

/// PropertyRepositoryImpl bridges the Domain layer with the Data Source layer.
class PropertyRepositoryImpl implements PropertyRepository {
  final PropertyLocalDataSource _dataSource;

  PropertyRepositoryImpl(this._dataSource);

  @override
  Future<List<PropertyEntity>> getProperties({
    String? category,
    String? searchQuery,
    String? city,
  }) async {
    final list = await _dataSource.getProperties();

    return list.where((prop) {
      final matchesCategory = category == null ||
          category.isEmpty ||
          category == 'all' ||
          prop.category.toLowerCase() == category.toLowerCase();

      final matchesQuery = searchQuery == null ||
          searchQuery.isEmpty ||
          prop.title.toLowerCase().contains(searchQuery.toLowerCase()) ||
          prop.district.toLowerCase().contains(searchQuery.toLowerCase()) ||
          prop.city.toLowerCase().contains(searchQuery.toLowerCase());

      final matchesCity = city == null ||
          city.isEmpty ||
          city == 'all' ||
          prop.city.toLowerCase() == city.toLowerCase();

      return matchesCategory && matchesQuery && matchesCity;
    }).toList();
  }

  @override
  Future<PropertyEntity?> getPropertyById(String id) async {
    return _dataSource.getPropertyById(id);
  }

  @override
  Future<List<PropertyEntity>> getFeaturedProperties() async {
    final list = await _dataSource.getProperties();
    return list.where((p) => p.rating >= 4.85).toList();
  }

  @override
  Future<List<PropertyEntity>> getFavorites() async {
    final favoriteIds = await _dataSource.getFavoriteIds();
    final allProperties = await _dataSource.getProperties();
    return allProperties
        .where((p) => favoriteIds.contains(p.id))
        .map((p) => p.copyWith(isFavorite: true))
        .toList();
  }

  @override
  Future<bool> toggleFavorite(String propertyId) async {
    return _dataSource.toggleFavorite(propertyId);
  }

  @override
  Future<bool> isFavorite(String propertyId) async {
    return _dataSource.isFavorite(propertyId);
  }
}
