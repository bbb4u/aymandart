import 'sync_status.dart';

/// Domain entity representing an offline-capable Category with sync metadata.
class Category {
  const Category({
    required this.localId,
    this.serverId,
    required this.name,
    this.createAt,
    this.syncStatus = SyncStatus.synced,
    this.previousName,
    this.updatedAt,
  });

  final String localId;
  final int? serverId;
  final String name;
  final DateTime? createAt;
  final SyncStatus syncStatus;
  final String? previousName;
  final DateTime? updatedAt;

  int get id => serverId ?? 0;

  bool get isLocalOnly => serverId == null;

  Category copyWith({
    String? localId,
    int? serverId,
    bool clearServerId = false,
    String? name,
    DateTime? createAt,
    SyncStatus? syncStatus,
    String? previousName,
    bool clearPreviousName = false,
    DateTime? updatedAt,
  }) {
    return Category(
      localId: localId ?? this.localId,
      serverId: clearServerId ? null : (serverId ?? this.serverId),
      name: name ?? this.name,
      createAt: createAt ?? this.createAt,
      syncStatus: syncStatus ?? this.syncStatus,
      previousName:
          clearPreviousName ? null : (previousName ?? this.previousName),
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
