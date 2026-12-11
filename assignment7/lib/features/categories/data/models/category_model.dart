import '../../domain/entities/category.dart';
import '../../domain/entities/sync_status.dart';

/// Data model mapping both remote API payloads and local storage records.
class CategoryModel extends Category {
  const CategoryModel({
    required super.localId,
    super.serverId,
    required super.name,
    super.createAt,
    super.syncStatus,
    super.previousName,
    super.updatedAt,
  });

  /// Creates a unique local ID for offline-created categories.
  static int _sequence = 0;

  static String generateLocalId() {
    _sequence = (_sequence + 1) % 10000;
    return 'loc_${DateTime.now().microsecondsSinceEpoch}_$_sequence';
  }

  static String serverLocalId(int serverId) => 'srv_$serverId';

  factory CategoryModel.fromEntity(Category category) {
    if (category is CategoryModel) return category;
    return CategoryModel(
      localId: category.localId,
      serverId: category.serverId,
      name: category.name,
      createAt: category.createAt,
      syncStatus: category.syncStatus,
      previousName: category.previousName,
      updatedAt: category.updatedAt,
    );
  }

  /// Parses JSON returned by `/api/Categories`.
  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    final serverId = (json['id'] as num?)?.toInt();
    final rawDate = json['createAt'] as String?;
    return CategoryModel(
      localId: serverId != null ? serverLocalId(serverId) : generateLocalId(),
      serverId: serverId,
      name: (json['name'] as String?) ?? '',
      createAt: rawDate != null ? DateTime.tryParse(rawDate) : null,
      syncStatus: SyncStatus.synced,
      updatedAt: DateTime.now().toUtc(),
    );
  }

  /// Parses JSON stored in Hive NoSQL local storage.
  factory CategoryModel.fromLocalJson(Map<String, dynamic> json) {
    final rawCreateAt = json['createAt'] as String?;
    final rawUpdatedAt = json['updatedAt'] as String?;
    return CategoryModel(
      localId: (json['localId'] as String?) ?? generateLocalId(),
      serverId: (json['serverId'] as num?)?.toInt(),
      name: (json['name'] as String?) ?? '',
      createAt: rawCreateAt != null ? DateTime.tryParse(rawCreateAt) : null,
      syncStatus: SyncStatusX.fromStorageKey(json['syncStatus'] as String?),
      previousName: json['previousName'] as String?,
      updatedAt: rawUpdatedAt != null ? DateTime.tryParse(rawUpdatedAt) : null,
    );
  }

  Map<String, dynamic> toLocalJson() {
    return <String, dynamic>{
      'localId': localId,
      'serverId': serverId,
      'name': name,
      'createAt': createAt?.toUtc().toIso8601String(),
      'syncStatus': syncStatus.storageKey,
      'previousName': previousName,
      'updatedAt': updatedAt?.toUtc().toIso8601String(),
    };
  }

  Map<String, dynamic> toCreateJson() {
    return <String, dynamic>{
      'name': name.trim(),
      'createAt': (createAt ?? DateTime.now().toUtc()).toIso8601String(),
    };
  }

  Map<String, dynamic> toUpdateJson() {
    return <String, dynamic>{
      'id': serverId ?? 0,
      'name': name.trim(),
      'createAt': (createAt ?? DateTime.now().toUtc()).toIso8601String(),
    };
  }
}
