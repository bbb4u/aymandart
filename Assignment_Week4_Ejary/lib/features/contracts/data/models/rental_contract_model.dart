import '../../domain/entities/rental_contract_entity.dart';

/// RentalContractModel provides JSON serialization for RentalContractEntity.
class RentalContractModel extends RentalContractEntity {
  const RentalContractModel({
    required super.id,
    required super.propertyId,
    required super.propertyTitle,
    required super.propertyCity,
    required super.propertyDistrict,
    required super.propertyImage,
    required super.tenantName,
    required super.tenantNationalId,
    required super.tenantPhone,
    required super.landlordName,
    required super.landlordPhone,
    required super.startDate,
    required super.endDate,
    required super.durationMonths,
    required super.paymentFrequency,
    required super.rentalAmount,
    required super.securityDeposit,
    required super.platformFee,
    required super.totalAmount,
    required super.status,
    required super.nextPaymentDue,
  });

  factory RentalContractModel.fromJson(Map<String, dynamic> json) {
    ContractStatus parseStatus(String? val) {
      switch (val) {
        case 'pending':
          return ContractStatus.pending;
        case 'terminated':
          return ContractStatus.terminated;
        case 'active':
        default:
          return ContractStatus.active;
      }
    }

    return RentalContractModel(
      id: json['id'] as String? ?? '',
      propertyId: json['propertyId'] as String? ?? '',
      propertyTitle: json['propertyTitle'] as String? ?? '',
      propertyCity: json['propertyCity'] as String? ?? '',
      propertyDistrict: json['propertyDistrict'] as String? ?? '',
      propertyImage: json['propertyImage'] as String? ?? '',
      tenantName: json['tenantName'] as String? ?? '',
      tenantNationalId: json['tenantNationalId'] as String? ?? '',
      tenantPhone: json['tenantPhone'] as String? ?? '',
      landlordName: json['landlordName'] as String? ?? '',
      landlordPhone: json['landlordPhone'] as String? ?? '',
      startDate: json['startDate'] as String? ?? '',
      endDate: json['endDate'] as String? ?? '',
      durationMonths: json['durationMonths'] as int? ?? 12,
      paymentFrequency: json['paymentFrequency'] as String? ?? 'monthly',
      rentalAmount: (json['rentalAmount'] as num?)?.toDouble() ?? 0.0,
      securityDeposit: (json['securityDeposit'] as num?)?.toDouble() ?? 0.0,
      platformFee: (json['platformFee'] as num?)?.toDouble() ?? 0.0,
      totalAmount: (json['totalAmount'] as num?)?.toDouble() ?? 0.0,
      status: parseStatus(json['status'] as String?),
      nextPaymentDue: json['nextPaymentDue'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    String statusStr() {
      switch (status) {
        case ContractStatus.pending:
          return 'pending';
        case ContractStatus.terminated:
          return 'terminated';
        case ContractStatus.active:
          return 'active';
      }
    }

    return {
      'id': id,
      'propertyId': propertyId,
      'propertyTitle': propertyTitle,
      'propertyCity': propertyCity,
      'propertyDistrict': propertyDistrict,
      'propertyImage': propertyImage,
      'tenantName': tenantName,
      'tenantNationalId': tenantNationalId,
      'tenantPhone': tenantPhone,
      'landlordName': landlordName,
      'landlordPhone': landlordPhone,
      'startDate': startDate,
      'endDate': endDate,
      'durationMonths': durationMonths,
      'paymentFrequency': paymentFrequency,
      'rentalAmount': rentalAmount,
      'securityDeposit': securityDeposit,
      'platformFee': platformFee,
      'totalAmount': totalAmount,
      'status': statusStr(),
      'nextPaymentDue': nextPaymentDue,
    };
  }

  factory RentalContractModel.fromEntity(RentalContractEntity entity) {
    return RentalContractModel(
      id: entity.id,
      propertyId: entity.propertyId,
      propertyTitle: entity.propertyTitle,
      propertyCity: entity.propertyCity,
      propertyDistrict: entity.propertyDistrict,
      propertyImage: entity.propertyImage,
      tenantName: entity.tenantName,
      tenantNationalId: entity.tenantNationalId,
      tenantPhone: entity.tenantPhone,
      landlordName: entity.landlordName,
      landlordPhone: entity.landlordPhone,
      startDate: entity.startDate,
      endDate: entity.endDate,
      durationMonths: entity.durationMonths,
      paymentFrequency: entity.paymentFrequency,
      rentalAmount: entity.rentalAmount,
      securityDeposit: entity.securityDeposit,
      platformFee: entity.platformFee,
      totalAmount: entity.totalAmount,
      status: entity.status,
      nextPaymentDue: entity.nextPaymentDue,
    );
  }
}
