import 'package:local_auth/local_auth.dart';

import '../exceptions/failure.dart';
import '../exceptions/result.dart';
import 'biometric_auth_service.dart';

abstract interface class BiometricClient {
  Future<bool> canAuthenticate();
  Future<bool> authenticate({required String reason});
}

final class LocalAuthBiometricClient
    implements BiometricClient, BiometricAuthClient {
  LocalAuthBiometricClient([LocalAuthentication? authentication])
    : _authentication = authentication ?? LocalAuthentication();

  final LocalAuthentication _authentication;

  @override
  Future<bool> canAuthenticate() async {
    return await _authentication.canCheckBiometrics ||
        await _authentication.isDeviceSupported();
  }

  @override
  Future<bool> authenticate({required String reason}) {
    return _authentication.authenticate(localizedReason: reason);
  }
}

final class BiometricManager {
  const BiometricManager({required this.client});

  final BiometricClient client;

  Future<Result<bool>> canAuthenticate() async {
    try {
      return Result<bool>.success(await client.canAuthenticate());
    } on Object catch (error) {
      return Result<bool>.failure(
        SecurityFailure(
          message: 'Unable to inspect biometric capability',
          cause: error,
        ),
      );
    }
  }

  Future<Result<bool>> authenticate({required String reason}) async {
    try {
      return Result<bool>.success(await client.authenticate(reason: reason));
    } on Object catch (error) {
      return Result<bool>.failure(
        SecurityFailure(
          message: 'Biometric authentication failed',
          cause: error,
        ),
      );
    }
  }
}
