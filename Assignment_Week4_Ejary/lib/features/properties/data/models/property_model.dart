import '../../domain/entities/property_entity.dart';

/// PropertyModel implements JSON serialization for PropertyEntity.
class PropertyModel extends PropertyEntity {
  const PropertyModel({
    required super.id,
    required super.title,
    required super.description,
    required super.category,
    required super.price,
    required super.pricePeriod,
    required super.city,
    required super.district,
    required super.address,
    required super.bedrooms,
    required super.bathrooms,
    required super.area,
    required super.images,
    required super.amenities,
    required super.isVerified,
    required super.rating,
    required super.reviewsCount,
    super.isFavorite,
    required super.landlordName,
    required super.landlordPhone,
    required super.landlordAvatar,
  });

  factory PropertyModel.fromJson(Map<String, dynamic> json) {
    return PropertyModel(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      category: json['category'] as String? ?? 'apartment',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      pricePeriod: json['pricePeriod'] as String? ?? 'monthly',
      city: json['city'] as String? ?? '',
      district: json['district'] as String? ?? '',
      address: json['address'] as String? ?? '',
      bedrooms: json['bedrooms'] as int? ?? 0,
      bathrooms: json['bathrooms'] as int? ?? 0,
      area: (json['area'] as num?)?.toDouble() ?? 0.0,
      images: (json['images'] as List?)?.map((e) => e.toString()).toList() ?? [],
      amenities:
          (json['amenities'] as List?)?.map((e) => e.toString()).toList() ?? [],
      isVerified: json['isVerified'] as bool? ?? false,
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      reviewsCount: json['reviewsCount'] as int? ?? 0,
      isFavorite: json['isFavorite'] as bool? ?? false,
      landlordName: json['landlordName'] as String? ?? '',
      landlordPhone: json['landlordPhone'] as String? ?? '',
      landlordAvatar: json['landlordAvatar'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category,
      'price': price,
      'pricePeriod': pricePeriod,
      'city': city,
      'district': district,
      'address': address,
      'bedrooms': bedrooms,
      'bathrooms': bathrooms,
      'area': area,
      'images': images,
      'amenities': amenities,
      'isVerified': isVerified,
      'rating': rating,
      'reviewsCount': reviewsCount,
      'isFavorite': isFavorite,
      'landlordName': landlordName,
      'landlordPhone': landlordPhone,
      'landlordAvatar': landlordAvatar,
    };
  }

  factory PropertyModel.fromEntity(PropertyEntity entity) {
    return PropertyModel(
      id: entity.id,
      title: entity.title,
      description: entity.description,
      category: entity.category,
      price: entity.price,
      pricePeriod: entity.pricePeriod,
      city: entity.city,
      district: entity.district,
      address: entity.address,
      bedrooms: entity.bedrooms,
      bathrooms: entity.bathrooms,
      area: entity.area,
      images: entity.images,
      amenities: entity.amenities,
      isVerified: entity.isVerified,
      rating: entity.rating,
      reviewsCount: entity.reviewsCount,
      isFavorite: entity.isFavorite,
      landlordName: entity.landlordName,
      landlordPhone: entity.landlordPhone,
      landlordAvatar: entity.landlordAvatar,
    );
  }
}
