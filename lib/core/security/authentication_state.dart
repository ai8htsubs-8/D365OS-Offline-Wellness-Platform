enum AuthenticationStatus { unknown, unauthenticated, authenticated, locked }

final class AuthenticationState {
  const AuthenticationState({
    required this.status,
    this.authenticatedAt,
    this.lockedAt,
  });

  factory AuthenticationState.unknown() =>
      const AuthenticationState(status: AuthenticationStatus.unknown);
  factory AuthenticationState.unauthenticated() =>
      const AuthenticationState(status: AuthenticationStatus.unauthenticated);
  factory AuthenticationState.authenticated(DateTime at) => AuthenticationState(
    status: AuthenticationStatus.authenticated,
    authenticatedAt: at,
  );
  factory AuthenticationState.locked(DateTime at) =>
      AuthenticationState(status: AuthenticationStatus.locked, lockedAt: at);

  final AuthenticationStatus status;
  final DateTime? authenticatedAt;
  final DateTime? lockedAt;

  bool get isAuthenticated => status == AuthenticationStatus.authenticated;
}
