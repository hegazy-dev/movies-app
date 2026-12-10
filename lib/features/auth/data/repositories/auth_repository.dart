import 'package:firebase_auth/firebase_auth.dart';
import 'package:movies/features/auth/data/data_sources/auth_data_source.dart';

class AuthRepository {
  final AuthDataSource _authDataSource;

  AuthRepository(this._authDataSource);

  Future<UserCredential> register({
    required String email,
    required String password,
  }) {
    return _authDataSource.register(email: email, password: password);
  }

  Future<UserCredential> login({
    required String email,
    required String password,
  }) {
    return _authDataSource.login(email: email, password: password);
  }

  Future<UserCredential?> loginWithGoogle() =>
      _authDataSource.loginWithGoogle();
}
