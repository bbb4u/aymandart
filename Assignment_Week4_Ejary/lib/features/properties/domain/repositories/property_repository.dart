import '../entities/property_entity.dart';

/// PropertyRepository is the domain interface defining property data interactions.
abstract class PropertyRepository {
  Future<List<PropertyEntity>> getProperties({
    String? category,
    String? searchQuery,
    String? city,
  });

  Future<PropertyEntity?> getPropertyById(String id);

  Future<List<PropertyEntity>> getFeaturedProperties();

  Future<List<PropertyEntity>> getFavorites();

  Future<bool> toggleFavorite(String propertyId);

  Future<bool> isFavorite(String propertyId);
}
