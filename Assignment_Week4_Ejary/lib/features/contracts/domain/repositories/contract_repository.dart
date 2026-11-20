import '../entities/rental_contract_entity.dart';

/// ContractRepository defines methods for querying and creating unified lease contracts.
abstract class ContractRepository {
  Future<List<RentalContractEntity>> getContracts({ContractStatus? status});
  Future<RentalContractEntity?> getContractById(String id);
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
  });
}
