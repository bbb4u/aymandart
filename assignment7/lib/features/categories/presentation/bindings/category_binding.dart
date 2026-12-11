import 'package:get/get.dart';

import '../../../../core/network/dio_client.dart';
import '../../../../core/network/network_service.dart';
import '../../../../core/storage/token_storage_service.dart';
import '../../../../main.dart';
import '../../data/datasources/category_local_source.dart';
import '../../data/datasources/category_remote_datasource.dart';
import '../../data/repositories/category_repository_impl.dart';
import '../../domain/repositories/category_repository.dart';
import '../controllers/category_controller.dart';

/// Dependency injection binding for the Offline-First Categories screen.
class CategoryBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<CategoryRemoteDataSource>(
      () => CategoryRemoteDataSource(Get.find<DioClient>().dio),
    );
    Get.lazyPut<CategoryRepository>(
      () => CategoryRepositoryImpl(
        remoteDataSource: Get.find<CategoryRemoteDataSource>(),
        localSource: Get.find<CategoryLocalSource>(),
        networkService: Get.find<NetworkService>(),
      ),
    );
    Get.lazyPut<CategoryController>(
      () => CategoryController(
        categoryRepository: Get.find<CategoryRepository>(),
        localSource: Get.find<CategoryLocalSource>(),
        tokenStorage: Get.find<TokenStorageService>(),
        networkService: Get.find<NetworkService>(),
        isUsingHive: useHiveStorage,
      ),
    );
  }
}
