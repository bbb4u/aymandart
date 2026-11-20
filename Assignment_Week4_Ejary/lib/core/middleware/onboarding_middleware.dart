import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../services/storage_service.dart';
import '../../routes/app_routes.dart';

/// OnboardingMiddleware redirects to main navigation if user has already onboarded.
class OnboardingMiddleware extends GetMiddleware {
  @override
  int? get priority => 2;

  @override
  RouteSettings? redirect(String? route) {
    final storage = Get.find<StorageService>();
    if (storage.isOnboarded()) {
      return const RouteSettings(name: AppRoutes.mainNav);
    }
    return null;
  }
}
