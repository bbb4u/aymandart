import 'package:get/get.dart';

import '../../features/auth/presentation/bindings/auth_binding.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/categories/presentation/bindings/category_binding.dart';
import '../../features/categories/presentation/pages/categories_page.dart';
import '../middleware/auth_guard_middleware.dart';
import 'app_routes.dart';

/// Central GetX route definitions and middleware guards.
abstract final class AppPages {
  static const String initialRoute = AppRoutes.categories;

  static final List<GetPage<dynamic>> routes = [
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginPage(),
      binding: AuthBinding(),
      middlewares: [GuestGuardMiddleware()],
    ),
    GetPage(
      name: AppRoutes.register,
      page: () => const RegisterPage(),
      binding: AuthBinding(),
      middlewares: [GuestGuardMiddleware()],
    ),
    GetPage(
      name: AppRoutes.categories,
      page: () => const CategoriesPage(),
      binding: CategoryBinding(),
      middlewares: [AuthGuardMiddleware()],
    ),
  ];
}
