import 'session_manager.dart';

final class AutoLockManager {
  const AutoLockManager({required this.timeout});

  final Duration timeout;

  bool shouldLock({required SessionManager session, required DateTime now}) {
    if (!session.state.isAuthenticated) {
      return false;
    }
    final lastActivityAt = session.lastActivityAt;
    if (lastActivityAt == null) {
      return true;
    }
    return now.difference(lastActivityAt) >= timeout;
  }
}
