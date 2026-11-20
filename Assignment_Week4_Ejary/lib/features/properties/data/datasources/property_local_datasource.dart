import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/services/storage_service.dart';
import '../models/property_model.dart';

/// PropertyLocalDataSource provides seeded property data and handles favorite caching.
abstract class PropertyLocalDataSource {
  Future<List<PropertyModel>> getProperties();
  Future<PropertyModel?> getPropertyById(String id);
  Future<List<String>> getFavoriteIds();
  Future<bool> toggleFavorite(String propertyId);
  Future<bool> isFavorite(String propertyId);
}

class PropertyLocalDataSourceImpl implements PropertyLocalDataSource {
  final StorageService _storage;

  PropertyLocalDataSourceImpl(this._storage);

  @override
  Future<List<PropertyModel>> getProperties() async {
    // Simulated realistic Ejary platform verified listings
    final favorites = _storage.getFavoriteIds();

    final List<PropertyModel> list = [
      PropertyModel(
        id: 'prop-001',
        title: 'شقة فاخرة مؤثثة بالكامل مع إطلالة بانورامية',
        description:
            'شقة عصرية راقية في أرقى أحياء الرياض، تتميز بتشطيبات ديلوكس حديثة، دخول ذكي، ومطبخ إيطالي مجهز بالكامل بالأجهزة الكهربائية. قريبة من جميع الخدمات والمدارس والمجمعات التجارية.',
        category: 'apartment',
        price: 4500.0,
        pricePeriod: 'monthly',
        city: 'الرياض',
        district: 'حي الملقا',
        address: 'شارع أنس بن مالك، شمال الرياض',
        bedrooms: 3,
        bathrooms: 2,
        area: 165.0,
        images: [
          AppAssets.propertyApartment1,
          AppAssets.propertyApartment2,
          AppAssets.propertyVilla2,
        ],
        amenities: [
          AppStrings.amenityParking,
          AppStrings.amenityAirConditioning,
          AppStrings.amenityElevator,
          AppStrings.amenitySecurity,
          AppStrings.amenityFurnished,
          AppStrings.amenityKitchen,
        ],
        isVerified: true,
        rating: 4.9,
        reviewsCount: 38,
        isFavorite: favorites.contains('prop-001'),
        landlordName: 'شركة الأفق للاستثمار العقاري',
        landlordPhone: '+966501234567',
        landlordAvatar: AppAssets.avatarLandlord1,
      ),
      PropertyModel(
        id: 'prop-002',
        title: 'فيلا مودرن مستقلة بمسبح وحديقة خاصة',
        description:
            'فيلا عائلية فسيحة بتصميم معماري حديث مع مسبح خاص وحديقة خضراء مجهزة بجلسة خارجية وشواية. صالونات استقبال رحبة ومجلس ضيوف منفصل وغرفة خادمة وسائق.',
        category: 'villa',
        price: 135000.0,
        pricePeriod: 'yearly',
        city: 'الرياض',
        district: 'حي النرجس',
        address: 'طريق الملك سلمان بن عبد العزيز',
        bedrooms: 5,
        bathrooms: 6,
        area: 420.0,
        images: [
          AppAssets.propertyVilla1,
          AppAssets.propertyVilla2,
          AppAssets.propertyChalet1,
        ],
        amenities: [
          AppStrings.amenityParking,
          AppStrings.amenityAirConditioning,
          AppStrings.amenityPool,
          AppStrings.amenitySecurity,
          AppStrings.amenityBalcony,
          AppStrings.amenityKitchen,
        ],
        isVerified: true,
        rating: 4.95,
        reviewsCount: 24,
        isFavorite: favorites.contains('prop-002'),
        landlordName: 'المهندس عبدالرحمن التميمي',
        landlordPhone: '+966559876543',
        landlordAvatar: AppAssets.avatarLandlord2,
      ),
      PropertyModel(
        id: 'prop-003',
        title: 'مكتب إداري مؤثث في برج أعمال متكامل',
        description:
            'مكتب تجاري مرخص ومجهز بمكاتب وقاعات اجتماعات متطورة مع شبكة ألياف بصرية فائقة السرعة، استقبال فندقي، وخدمات تنظيف وصيانة دورية شاملة.',
        category: 'office',
        price: 8500.0,
        pricePeriod: 'monthly',
        city: 'جدة',
        district: 'حي الشاطئ',
        address: 'طريق الكورنيش، برج الأعمال التنفيذي',
        bedrooms: 4,
        bathrooms: 2,
        area: 140.0,
        images: [
          AppAssets.propertyOffice1,
          AppAssets.propertyApartment1,
        ],
        amenities: [
          AppStrings.amenityParking,
          AppStrings.amenityAirConditioning,
          AppStrings.amenityElevator,
          AppStrings.amenitySecurity,
        ],
        isVerified: true,
        rating: 4.8,
        reviewsCount: 19,
        isFavorite: favorites.contains('prop-003'),
        landlordName: 'مجموعة المدى للمكاتب التجارية',
        landlordPhone: '+966541122334',
        landlordAvatar: AppAssets.avatarLandlord1,
      ),
      PropertyModel(
        id: 'prop-004',
        title: 'استوديو أنيق ومفروش بالقرب من محطة المترو',
        description:
            'استوديو عملي ومثالي للمهنيين والطلاب بتصميم مفتوح ذكي وإضاءات مريحة وتكييف سبلت وتلفاز سمارت، يشمل الإيجار فواتير المياه والكهرباء والإنترنت.',
        category: 'studio',
        price: 2600.0,
        pricePeriod: 'monthly',
        city: 'الرياض',
        district: 'حي العليا',
        address: 'تقاطع طريق الملك فهد مع العروبة',
        bedrooms: 1,
        bathrooms: 1,
        area: 52.0,
        images: [
          AppAssets.propertyStudio1,
          AppAssets.propertyApartment2,
        ],
        amenities: [
          AppStrings.amenityAirConditioning,
          AppStrings.amenityElevator,
          AppStrings.amenityFurnished,
          AppStrings.amenityKitchen,
        ],
        isVerified: true,
        rating: 4.7,
        reviewsCount: 42,
        isFavorite: favorites.contains('prop-004'),
        landlordName: 'أبو فهد العقارية',
        landlordPhone: '+966567788990',
        landlordAvatar: AppAssets.avatarLandlord2,
      ),
      PropertyModel(
        id: 'prop-005',
        title: 'شاليه عائلي فاخر بمسبح وألعاب مائية',
        description:
            'شاليه راقي ومناسب للإجازات العائلية والمناسبات، يتميز بمسطحات خضراء وجلسة عريش ومسبح مدرج مع صالة واسعة مجهزة بسماعات ونظام إضاءة.',
        category: 'chalet',
        price: 1800.0,
        pricePeriod: 'monthly',
        city: 'الخبر',
        district: 'حي العزيزية',
        address: 'طريق شاطئ نصف القمر',
        bedrooms: 2,
        bathrooms: 3,
        area: 310.0,
        images: [
          AppAssets.propertyChalet1,
          AppAssets.propertyVilla1,
        ],
        amenities: [
          AppStrings.amenityParking,
          AppStrings.amenityAirConditioning,
          AppStrings.amenityPool,
          AppStrings.amenityBalcony,
        ],
        isVerified: true,
        rating: 4.88,
        reviewsCount: 15,
        isFavorite: favorites.contains('prop-005'),
        landlordName: 'منتجعات الراحة والترفيه',
        landlordPhone: '+966533344455',
        landlordAvatar: AppAssets.avatarLandlord1,
      ),
      PropertyModel(
        id: 'prop-006',
        title: 'شقة عائلية مطلة على البحر وخدمات فندقية',
        description:
            'شقة واسعة بإطلالة ساحرة ومباشرة على شاطئ البحر الأحمر، تشمل دخول مجاني للصالات الرياضية والمسبح الأولمبي بالبرج، أمن وحراسة على مدار الساعة.',
        category: 'apartment',
        price: 5800.0,
        pricePeriod: 'monthly',
        city: 'جدة',
        district: 'حي الحمراء',
        address: 'طريق الأندلس مقابل النافورة',
        bedrooms: 3,
        bathrooms: 3,
        area: 190.0,
        images: [
          AppAssets.propertyApartment2,
          AppAssets.propertyApartment1,
        ],
        amenities: [
          AppStrings.amenityParking,
          AppStrings.amenityAirConditioning,
          AppStrings.amenityElevator,
          AppStrings.amenitySecurity,
          AppStrings.amenityGym,
          AppStrings.amenityBalcony,
        ],
        isVerified: true,
        rating: 4.92,
        reviewsCount: 51,
        isFavorite: favorites.contains('prop-006'),
        landlordName: 'شركة الواجهة البحرية العقارية',
        landlordPhone: '+966598877665',
        landlordAvatar: AppAssets.avatarLandlord2,
      ),
    ];

    return list;
  }

  @override
  Future<PropertyModel?> getPropertyById(String id) async {
    final list = await getProperties();
    try {
      return list.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<List<String>> getFavoriteIds() async {
    return _storage.getFavoriteIds();
  }

  @override
  Future<bool> toggleFavorite(String propertyId) async {
    final ids = _storage.getFavoriteIds();
    final bool willBeFavorite;
    if (ids.contains(propertyId)) {
      ids.remove(propertyId);
      willBeFavorite = false;
    } else {
      ids.add(propertyId);
      willBeFavorite = true;
    }
    await _storage.saveFavoriteIds(ids);
    return willBeFavorite;
  }

  @override
  Future<bool> isFavorite(String propertyId) async {
    return _storage.getFavoriteIds().contains(propertyId);
  }
}
