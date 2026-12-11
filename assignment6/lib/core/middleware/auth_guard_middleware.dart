import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../routes/app_routes.dart';
import '../storage/token_storage_service.dart';

/// Protects authenticated routes and enables Auto-Login when a valid token exists.
class AuthGuardMiddleware extends GetMiddleware {
  AuthGuardMiddleware({int? priority}) : super(priority: priority ?? 1);

  @override
  RouteSettings? redirect(String? route) {
    final tokenStorage = Get.find<TokenStorageService>();
    if (!tokenStorage.hasAccessToken) {
      return const RouteSettings(name: AppRoutes.login);
    }
    return null;
  }
}

/// Redirects already-authenticated users away from login/register screens.
class GuestGuardMiddleware extends GetMiddleware {
  GuestGuardMiddleware({int? priority}) : super(priority: priority ?? 1);

  @override
  RouteSettings? redirect(String? route) {
    final tokenStorage = Get.find<TokenStorageService>();
    if (tokenStorage.hasAccessToken) {
      return const RouteSettings(name: AppRoutes.categories);
    }
    return null;
  }
}
