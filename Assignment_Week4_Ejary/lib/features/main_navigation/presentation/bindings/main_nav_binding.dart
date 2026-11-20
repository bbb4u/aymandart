import 'package:get/get.dart';
import '../controllers/main_nav_controller.dart';
import '../../properties/presentation/controllers/home_controller.dart';
import '../../contracts/presentation/controllers/contracts_controller.dart';
import '../../favorites/presentation/controllers/favorites_controller.dart';
import '../../settings/presentation/controllers/settings_controller.dart';

class MainNavBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<MainNavController>(() => MainNavController());
    Get.lazyPut<HomeController>(() => HomeController());
    Get.lazyPut<ContractsController>(() => ContractsController());
    Get.lazyPut<FavoritesController>(() => FavoritesController());
    Get.lazyPut<SettingsController>(() => SettingsController());
  }
}
