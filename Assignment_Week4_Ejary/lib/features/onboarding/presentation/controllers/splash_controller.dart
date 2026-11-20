import 'package:get/get.dart';
import '../../../../core/services/storage_service.dart';
import '../../../../routes/app_routes.dart';

/// SplashController manages app initialization delay and next route dispatching.
class SplashController extends GetxController {
  final StorageService _storage = Get.find<StorageService>();

  final RxDouble logoScale = 0.8.obs;
  final RxDouble logoOpacity = 0.0.obs;

  @override
  void onInit() {
    super.onInit();
    _startAnimationAndNavigate();
  }

  void _startAnimationAndNavigate() async {
    await Future.delayed(const Duration(milliseconds: 300));
    logoScale.value = 1.0;
    logoOpacity.value = 1.0;

    await Future.delayed(const Duration(seconds: 2));

    final bool onboarded = _storage.isOnboarded();
    if (onboarded) {
      Get.offAllNamed(AppRoutes.mainNav);
    } else {
      Get.offAllNamed(AppRoutes.onboarding);
    }
  }
}
