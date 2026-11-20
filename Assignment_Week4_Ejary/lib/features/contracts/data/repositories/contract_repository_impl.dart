import 'dart:math';
import '../../domain/entities/rental_contract_entity.dart';
import '../../domain/repositories/contract_repository.dart';
import '../datasources/contract_local_datasource.dart';
import '../models/rental_contract_model.dart';

/// ContractRepositoryImpl bridges domain contract requests with the local data source.
class ContractRepositoryImpl implements ContractRepository {
  final ContractLocalDataSource _dataSource;

  ContractRepositoryImpl(this._dataSource);

  @override
  Future<List<RentalContractEntity>> getContracts({ContractStatus? status}) async {
    final list = await _dataSource.getContracts();
    if (status != null) {
      return list.where((c) => c.status == status).toList();
    }
    return list;
  }

  @override
  Future<RentalContractEntity?> getContractById(String id) async {
    return _dataSource.getContractById(id);
  }

  @override
  Future<RentalContractEntity> createContract({
    required String propertyId,
    required String propertyTitle,
    required String propertyCity,
    required String propertyDistrict,
    required String propertyImage,
    required String tenantName,
    required String tenantNationalId,
    required String tenantPhone,
    required String landlordName,
    required String landlordPhone,
    required String startDate,
    required int durationMonths,
    required String paymentFrequency,
    required double rentalAmount,
    required double securityDeposit,
    required double platformFee,
  }) async {
    final vat = (rentalAmount + platformFee) * 0.15;
    final totalAmount = rentalAmount + securityDeposit + platformFee + vat;

    // Generate unique official Ejary contract number
    final randomSuffix = 1000 + Random().nextInt(9000);
    final contractId = 'EJR-2026-$randomSuffix';

    // Calculate end date based on duration
    final startDateTime = DateTime.tryParse(startDate) ?? DateTime.now();
    final endDateTime = DateTime(
      startDateTime.year,
      startDateTime.month + durationMonths,
      startDateTime.day,
    );
    final endDateFormatted =
        '${endDateTime.year}-${endDateTime.month.toString().padLeft(2, '0')}-${endDateTime.day.toString().padLeft(2, '0')}';

    final newModel = RentalContractModel(
      id: contractId,
      propertyId: propertyId,
      propertyTitle: propertyTitle,
      propertyCity: propertyCity,
      propertyDistrict: propertyDistrict,
      propertyImage: propertyImage,
      tenantName: tenantName,
      tenantNationalId: tenantNationalId,
      tenantPhone: tenantPhone,
      landlordName: landlordName,
      landlordPhone: landlordPhone,
      startDate: startDate,
      endDate: endDateFormatted,
      durationMonths: durationMonths,
      paymentFrequency: paymentFrequency,
      rentalAmount: rentalAmount,
      securityDeposit: securityDeposit,
      platformFee: platformFee,
      totalAmount: totalAmount,
      status: ContractStatus.active,
      nextPaymentDue: startDate,
    );

    return _dataSource.saveContract(newModel);
  }
}
