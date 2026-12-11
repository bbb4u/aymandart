import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'core/constants/storage_keys.dart';
import 'core/database/app_database.dart';
import 'core/network/dio_client.dart';
import 'core/network/network_service.dart';
import 'core/routes/app_pages.dart';
import 'core/storage/token_storage_service.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/global_connection_banner.dart';
import 'features/categories/data/datasources/category_local_source.dart';
import 'features/categories/data/datasources/drift_category_local_source.dart';
import 'features/categories/data/datasources/hive_category_local_source.dart';

/// Toggle between Drift SQLite (`false`) and Hive NoSQL (`true`) in one line.
const bool useHiveStorage = false;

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

  await Get.putAsync<NetworkService>(
    () => NetworkService().init(),
    permanent: true,
  );

  final localSource = await _initLocalStorage();
  Get.put<CategoryLocalSource>(localSource, permanent: true);

  Get.put<DioClient>(
    DioClient(tokenStorage: tokenStorage),
    permanent: true,
  );
}

Future<CategoryLocalSource> _initLocalStorage() async {
  if (useHiveStorage) {
    await Hive.initFlutter();
    final box = await Hive.openBox<dynamic>(StorageKeys.categoriesHiveBox);
    return HiveCategoryLocalSource(box);
  }

  final database = Get.put<AppDatabase>(AppDatabase(), permanent: true);
  return DriftCategoryLocalSource(database);
}

/// Root widget configuring GetMaterialApp, RTL directionality, and GlobalConnectionBanner.
class CategoriesCleanApp extends StatelessWidget {
  const CategoriesCleanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'إدارة الأقسام - Offline First',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      locale: const Locale('ar'),
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: GlobalConnectionBanner(
            child: child ?? const SizedBox.shrink(),
          ),
        );
      },
      initialRoute: AppPages.initialRoute,
      getPages: AppPages.routes,
    );
  }
}
