import 'package:get/get.dart';
import '../../domain/entities/property_entity.dart';
import '../../domain/repositories/property_repository.dart';

class HomeController extends GetxController
    with StateMixin<List<PropertyEntity>> {
  final PropertyRepository _repository = Get.find<PropertyRepository>();

  final RxString selectedCategory = 'all'.obs;
  final RxString searchQuery = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadProperties();
  }

  Future<void> loadProperties() async {
    change(null, status: RxStatus.loading());
    try {
      final list = await _repository.getProperties(
        category: selectedCategory.value,
        searchQuery: searchQuery.value,
      );
      if (list.isEmpty) {
        change([], status: RxStatus.empty());
      } else {
        change(list, status: RxStatus.success());
      }
    } catch (e) {
      change(null, status: RxStatus.error(e.toString()));
    }
  }

  void setCategory(String category) {
    selectedCategory.value = category;
    loadProperties();
  }

  void search(String query) {
    searchQuery.value = query;
    loadProperties();
  }

  Future<void> toggleFavorite(PropertyEntity property) async {
    await _repository.toggleFavorite(property.id);
    loadProperties();
  }
}
