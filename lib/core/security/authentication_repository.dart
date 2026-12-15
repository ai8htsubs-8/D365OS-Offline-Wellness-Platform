import '../exceptions/result.dart';
import 'authentication_state.dart';

abstract interface class AuthenticationRepository {
  Future<Result<AuthenticationState>> loadState();
  Future<Result<void>> saveState(AuthenticationState state);
}
