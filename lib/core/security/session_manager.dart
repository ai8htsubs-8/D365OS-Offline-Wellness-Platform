import 'authentication_state.dart';

final class SessionManager {
  AuthenticationState _state = AuthenticationState.unknown();
  DateTime? _lastActivityAt;

  AuthenticationState get state => _state;
  DateTime? get lastActivityAt => _lastActivityAt;

  void authenticate(DateTime at) {
    _state = AuthenticationState.authenticated(at);
    _lastActivityAt = at;
  }

  void lock(DateTime at) {
    _state = AuthenticationState.locked(at);
  }

  void markActivity(DateTime at) {
    _lastActivityAt = at;
  }
}
