import '../../../../core/constants/app_assets.dart';
import '../../../../core/services/storage_service.dart';
import '../../domain/entities/rental_contract_entity.dart';
import '../models/rental_contract_model.dart';

/// ContractLocalDataSource handles caching and retrieval of user contracts.
abstract class ContractLocalDataSource {
  Future<List<RentalContractModel>> getContracts();
  Future<RentalContractModel?> getContractById(String id);
  Future<RentalContractModel> saveContract(RentalContractModel contract);
}

class ContractLocalDataSourceImpl implements ContractLocalDataSource {
  final StorageService _storage;

  ContractLocalDataSourceImpl(this._storage);

  @override
  Future<List<RentalContractModel>> getContracts() async {
    final saved = _storage.getSavedContracts();
    final List<RentalContractModel> userContracts =
        saved.map((json) => RentalContractModel.fromJson(json)).toList();

    // Default seeded initial contracts for a realistic Ejary experience
    final defaultContracts = [
      RentalContractModel(
        id: 'EJR-2026-4401',
        propertyId: 'prop-001',
        propertyTitle: 'شقة فاخرة مؤثثة بالكامل مع إطلالة بانورامية',
        propertyCity: 'الرياض',
        propertyDistrict: 'حي الملقا',
        propertyImage: AppAssets.propertyApartment1,
        tenantName: 'أيمن محمد الشهري',
        tenantNationalId: '1098765432',
        tenantPhone: '+966509988776',
        landlordName: 'شركة الأفق للاستثمار العقاري',
        landlordPhone: '+966501234567',
        startDate: '2026-01-01',
        endDate: '2026-12-31',
        durationMonths: 12,
        paymentFrequency: 'monthly',
        rentalAmount: 4500.0,
        securityDeposit: 2000.0,
        platformFee: 250.0,
        totalAmount: 6750.0,
        status: ContractStatus.active,
        nextPaymentDue: '2026-12-01',
      ),
      RentalContractModel(
        id: 'EJR-2025-1823',
        propertyId: 'prop-004',
        propertyTitle: 'استوديو أنيق ومفروش بالقرب من محطة المترو',
        propertyCity: 'الرياض',
        propertyDistrict: 'حي العليا',
        propertyImage: AppAssets.propertyStudio1,
        tenantName: 'أيمن محمد الشهري',
        tenantNationalId: '1098765432',
        tenantPhone: '+966509988776',
        landlordName: 'أبو فهد العقارية',
        landlordPhone: '+966567788990',
        startDate: '2025-01-01',
        endDate: '2025-12-31',
        durationMonths: 12,
        paymentFrequency: 'monthly',
        rentalAmount: 2600.0,
        securityDeposit: 1500.0,
        platformFee: 200.0,
        totalAmount: 4300.0,
        status: ContractStatus.terminated,
        nextPaymentDue: 'عقد منتهٍ',
      ),
    ];

    // Merge custom user contracts with default contracts without duplicates
    final Set<String> existingIds = userContracts.map((e) => e.id).toSet();
    final combined = <RentalContractModel>[...userContracts];

    for (final def in defaultContracts) {
      if (!existingIds.contains(def.id)) {
        combined.add(def);
      }
    }

    return combined;
  }

  @override
  Future<RentalContractModel?> getContractById(String id) async {
    final list = await getContracts();
    try {
      return list.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<RentalContractModel> saveContract(RentalContractModel contract) async {
    final currentList = await getContracts();
    currentList.insert(0, contract);
    await _storage.saveContracts(currentList.map((e) => e.toJson()).toList());
    return contract;
  }
}
