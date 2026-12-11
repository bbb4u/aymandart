import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'core/network/dio_client.dart';
import 'core/routes/app_pages.dart';
import 'core/storage/token_storage_service.dart';
import 'core/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await _initCoreServices();
  runApp(const CategoriesCleanApp());
}

Future<void> _initCoreServices() async {
  await TokenStorageService.initStorage();

  final tokenStorage = Get.put<TokenStorageService>(
    TokenStorageService(),
    permanent: true,
  );

  Get.put<DioClient>(
    DioClient(tokenStorage: tokenStorage),
    permanent: true,
  );
}

/// Root widget configuring GetMaterialApp, RTL Arabic directionality, and routes.
class CategoriesCleanApp extends StatelessWidget {
  const CategoriesCleanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'إدارة الأقسام',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      locale: const Locale('ar'),
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        );
      },
      initialRoute: AppPages.initialRoute,
      getPages: AppPages.routes,
    );
  }
}
