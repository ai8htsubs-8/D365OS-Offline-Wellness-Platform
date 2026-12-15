abstract interface class BiometricAuthClient {
  Future<bool> canAuthenticate();
  Future<bool> authenticate({required String reason});
}

final class BiometricAuthResult {
  const BiometricAuthResult({
    required this.supported,
    required this.authenticated,
    required this.canContinueWithPin,
  });

  final bool supported;
  final bool authenticated;
  final bool canContinueWithPin;
}

final class BiometricAuthService {
  const BiometricAuthService({required this.client});

  final BiometricAuthClient client;

  Future<bool> canAuthenticate() async {
    try {
      return client.canAuthenticate();
    } on Object {
      return false;
    }
  }

  Future<BiometricAuthResult> tryAuthenticate({required String reason}) async {
    try {
      final supported = await client.canAuthenticate();
      if (!supported) {
        return const BiometricAuthResult(
          supported: false,
          authenticated: false,
          canContinueWithPin: true,
        );
      }
      final authenticated = await client.authenticate(reason: reason);
      return BiometricAuthResult(
        supported: true,
        authenticated: authenticated,
        canContinueWithPin: !authenticated,
      );
    } on Object {
      return const BiometricAuthResult(
        supported: false,
        authenticated: false,
        canContinueWithPin: true,
      );
    }
  }
}
