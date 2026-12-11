/// Summary returned by `CategoryRepository.sync()`.
class SyncResult {
  const SyncResult({
    this.pushedCount = 0,
    this.pulledCount = 0,
    this.rolledBackCount = 0,
    this.rollbackErrors = const [],
    this.hadNetworkError = false,
  });

  final int pushedCount;
  final int pulledCount;
  final int rolledBackCount;
  final List<String> rollbackErrors;
  final bool hadNetworkError;

  bool get hasRollbacks => rolledBackCount > 0;
}
