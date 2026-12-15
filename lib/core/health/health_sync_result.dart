final class HealthSyncResult {
  const HealthSyncResult({
    required this.syncedCount,
    required this.startedAt,
    required this.completedAt,
  });

  final int syncedCount;
  final DateTime startedAt;
  final DateTime completedAt;
}
