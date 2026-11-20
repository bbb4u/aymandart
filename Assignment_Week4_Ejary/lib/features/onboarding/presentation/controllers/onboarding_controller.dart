import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/services/storage_service.dart';
import '../../../../routes/app_routes.dart';

class OnboardingItem {
  final String titleKey;
  final String descKey;
  final IconData icon;

  const OnboardingItem({
    required this.titleKey,
    required this.descKey,
    required this.icon,
  });
}

class OnboardingController extends GetxController {
  final StorageService _storage = Get.find<StorageService>();
  final PageController pageController = PageController();

  final RxInt currentPage = 0.obs;

  final List<OnboardingItem> pages = const [
    OnboardingItem(
      titleKey: AppStrings.onboardingTitle1,
      descKey: AppStrings.onboardingDesc1,
      icon: Icons.search_rounded,
    ),
    OnboardingItem(
      titleKey: AppStrings.onboardingTitle2,
      descKey: AppStrings.onboardingDesc2,
      icon: Icons.verified_user_rounded,
    ),
    OnboardingItem(
      titleKey: AppStrings.onboardingTitle3,
      descKey: AppStrings.onboardingDesc3,
      icon: Icons.payment_rounded,
    ),
  ];

  bool get isLastPage => currentPage.value == pages.length - 1;

  void onPageChanged(int index) {
    currentPage.value = index;
  }

  void nextPage() {
    if (isLastPage) {
      completeOnboarding();
    } else {
      pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void skip() {
    completeOnboarding();
  }

  Future<void> completeOnboarding() async {
    await _storage.setOnboarded(true);
    Get.offAllNamed(AppRoutes.mainNav);
  }

  @override
  void onClose() {
    pageController.dispose();
    super.onClose();
  }
}
