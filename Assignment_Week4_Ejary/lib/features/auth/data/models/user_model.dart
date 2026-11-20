import '../../domain/entities/user_entity.dart';

/// UserModel is the Data layer representation of UserEntity with JSON serialization.
class UserModel extends UserEntity {
  const UserModel({
    required super.id,
    required super.fullName,
    required super.email,
    required super.phone,
    required super.nationalId,
    required super.role,
    super.avatarUrl,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String? ?? '',
      fullName: json['fullName'] as String? ?? '',
      email: json['email'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      nationalId: json['nationalId'] as String? ?? '',
      role: json['role'] == 'landlord' ? UserRole.landlord : UserRole.tenant,
      avatarUrl: json['avatarUrl'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fullName': fullName,
      'email': email,
      'phone': phone,
      'nationalId': nationalId,
      'role': role == UserRole.landlord ? 'landlord' : 'tenant',
      'avatarUrl': avatarUrl,
    };
  }

  factory UserModel.fromEntity(UserEntity entity) {
    return UserModel(
      id: entity.id,
      fullName: entity.fullName,
      email: entity.email,
      phone: entity.phone,
      nationalId: entity.nationalId,
      role: entity.role,
      avatarUrl: entity.avatarUrl,
    );
  }
}
