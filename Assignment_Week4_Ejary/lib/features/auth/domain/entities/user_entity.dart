enum UserRole { tenant, landlord }

/// UserEntity represents the core domain user representation in Ejary platform.
class UserEntity {
  final String id;
  final String fullName;
  final String email;
  final String phone;
  final String nationalId;
  final UserRole role;
  final String? avatarUrl;

  const UserEntity({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.nationalId,
    required this.role,
    this.avatarUrl,
  });

  bool get isLandlord => role == UserRole.landlord;
  bool get isTenant => role == UserRole.tenant;
}
