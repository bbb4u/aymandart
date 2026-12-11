import 'package:get/get.dart';

import '../../../../core/network/dio_client.dart';
import '../../../../core/storage/token_storage_service.dart';
import '../../data/datasources/category_remote_datasource.dart';
import '../../data/repositories/category_repository_impl.dart';
import '../../domain/repositories/category_repository.dart';
import '../controllers/category_controller.dart';

/// Dependency injection binding for the Categories screen.
class CategoryBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<CategoryRemoteDataSource>(
      () => CategoryRemoteDataSource(Get.find<DioClient>().dio),
    );
    Get.lazyPut<CategoryRepository>(
      () => CategoryRepositoryImpl(Get.find<CategoryRemoteDataSource>()),
    );
    Get.lazyPut<CategoryController>(
      () => CategoryController(
        categoryRepository: Get.find<CategoryRepository>(),
        tokenStorage: Get.find<TokenStorageService>(),
      ),
    );
  }
}
