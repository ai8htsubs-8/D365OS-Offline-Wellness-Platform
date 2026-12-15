final class AutoLockService {
  const AutoLockService({required this.timeout});

  final Duration timeout;

  bool shouldLock({
    required bool authenticated,
    required DateTime? backgroundedAt,
    required DateTime resumedAt,
  }) {
    if (!authenticated || backgroundedAt == null) {
      return false;
    }
    return !resumedAt.difference(backgroundedAt).isNegative &&
        resumedAt.difference(backgroundedAt) >= timeout;
  }
}
