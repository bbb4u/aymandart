/// PropertyEntity represents a rental property listing in Ejary platform.
class PropertyEntity {
  final String id;
  final String title;
  final String description;
  final String category; // 'apartment', 'villa', 'office', 'chalet', 'studio'
  final double price;
  final String pricePeriod; // 'monthly', 'yearly'
  final String city;
  final String district;
  final String address;
  final int bedrooms;
  final int bathrooms;
  final double area; // in square meters
  final List<String> images;
  final List<String> amenities;
  final bool isVerified;
  final double rating;
  final int reviewsCount;
  final bool isFavorite;
  final String landlordName;
  final String landlordPhone;
  final String landlordAvatar;

  const PropertyEntity({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.price,
    required this.pricePeriod,
    required this.city,
    required this.district,
    required this.address,
    required this.bedrooms,
    required this.bathrooms,
    required this.area,
    required this.images,
    required this.amenities,
    required this.isVerified,
    required this.rating,
    required this.reviewsCount,
    this.isFavorite = false,
    required this.landlordName,
    required this.landlordPhone,
    required this.landlordAvatar,
  });

  PropertyEntity copyWith({
    String? id,
    String? title,
    String? description,
    String? category,
    double? price,
    String? pricePeriod,
    String? city,
    String? district,
    String? address,
    int? bedrooms,
    int? bathrooms,
    double? area,
    List<String>? images,
    List<String>? amenities,
    bool? isVerified,
    double? rating,
    int? reviewsCount,
    bool? isFavorite,
    String? landlordName,
    String? landlordPhone,
    String? landlordAvatar,
  }) {
    return PropertyEntity(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      price: price ?? this.price,
      pricePeriod: pricePeriod ?? this.pricePeriod,
      city: city ?? this.city,
      district: district ?? this.district,
      address: address ?? this.address,
      bedrooms: bedrooms ?? this.bedrooms,
      bathrooms: bathrooms ?? this.bathrooms,
      area: area ?? this.area,
      images: images ?? this.images,
      amenities: amenities ?? this.amenities,
      isVerified: isVerified ?? this.isVerified,
      rating: rating ?? this.rating,
      reviewsCount: reviewsCount ?? this.reviewsCount,
      isFavorite: isFavorite ?? this.isFavorite,
      landlordName: landlordName ?? this.landlordName,
      landlordPhone: landlordPhone ?? this.landlordPhone,
      landlordAvatar: landlordAvatar ?? this.landlordAvatar,
    );
  }
}
