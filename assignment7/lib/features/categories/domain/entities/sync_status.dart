/// Synchronization state for offline-first category records.
enum SyncStatus {
  synced,
  pendingCreate,
  pendingUpdate,
  pendingDelete,
}

extension SyncStatusX on SyncStatus {
  String get storageKey => name;

  static SyncStatus fromStorageKey(String? raw) {
    for (final status in SyncStatus.values) {
      if (status.name == raw) return status;
    }
    return SyncStatus.synced;
  }
}
