enum ContractStatus { active, pending, terminated }

/// RentalContractEntity represents an official unified lease agreement in Ejary platform.
class RentalContractEntity {
  final String id;
  final String propertyId;
  final String propertyTitle;
  final String propertyCity;
  final String propertyDistrict;
  final String propertyImage;
  final String tenantName;
  final String tenantNationalId;
  final String tenantPhone;
  final String landlordName;
  final String landlordPhone;
  final String startDate;
  final String endDate;
  final int durationMonths;
  final String paymentFrequency; // 'monthly', 'quarterly', 'yearly'
  final double rentalAmount;
  final double securityDeposit;
  final double platformFee;
  final double totalAmount;
  final ContractStatus status;
  final String nextPaymentDue;

  const RentalContractEntity({
    required this.id,
    required this.propertyId,
    required this.propertyTitle,
    required this.propertyCity,
    required this.propertyDistrict,
    required this.propertyImage,
    required this.tenantName,
    required this.tenantNationalId,
    required this.tenantPhone,
    required this.landlordName,
    required this.landlordPhone,
    required this.startDate,
    required this.endDate,
    required this.durationMonths,
    required this.paymentFrequency,
    required this.rentalAmount,
    required this.securityDeposit,
    required this.platformFee,
    required this.totalAmount,
    required this.status,
    required this.nextPaymentDue,
  });

  bool get isActive => status == ContractStatus.active;
  bool get isPending => status == ContractStatus.pending;
  bool get isTerminated => status == ContractStatus.terminated;
}
