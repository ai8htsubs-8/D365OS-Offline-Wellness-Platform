import 'auto_lock_manager.dart';
import 'biometric_manager.dart';
import 'pin_manager.dart';
import 'session_manager.dart';

final class SecurityManager {
  const SecurityManager({
    required this.pinManager,
    required this.biometricManager,
    required this.sessionManager,
    required this.autoLockManager,
  });

  final PinManager pinManager;
  final BiometricManager biometricManager;
  final SessionManager sessionManager;
  final AutoLockManager autoLockManager;
}
