import 'package:get/get.dart';
import '../core/services/storage_service.dart';
import '../core/services/auth_service.dart';
import '../features/properties/data/datasources/property_local_datasource.dart';
import '../features/properties/data/repositories/property_repository_impl.dart';
import '../features/properties/domain/repositories/property_repository.dart';
import '../features/contracts/data/datasources/contract_local_datasource.dart';
import '../features/contracts/data/repositories/contract_repository_impl.dart';
import '../features/contracts/domain/repositories/contract_repository.dart';
import '../features/auth/data/datasources/auth_local_datasource.dart';
import '../features/auth/data/repositories/auth_repository_impl.dart';
import '../features/auth/domain/repositories/auth_repository.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    // Repositories & Data Sources
    Get.lazyPut<PropertyLocalDataSource>(
      () => PropertyLocalDataSourceImpl(Get.find<StorageService>()),
      fenix: true,
    );
    Get.lazyPut<PropertyRepository>(
      () => PropertyRepositoryImpl(Get.find<PropertyLocalDataSource>()),
      fenix: true,
    );

    Get.lazyPut<ContractLocalDataSource>(
      () => ContractLocalDataSourceImpl(Get.find<StorageService>()),
      fenix: true,
    );
    Get.lazyPut<ContractRepository>(
      () => ContractRepositoryImpl(Get.find<ContractLocalDataSource>()),
      fenix: true,
    );

    Get.lazyPut<AuthLocalDataSource>(
      () => AuthLocalDataSourceImpl(Get.find<StorageService>()),
      fenix: true,
    );
    Get.lazyPut<AuthRepository>(
      () => AuthRepositoryImpl(Get.find<AuthLocalDataSource>()),
      fenix: true,
    );
  }
}
