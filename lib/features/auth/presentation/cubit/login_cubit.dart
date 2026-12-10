import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movies/features/auth/data/repositories/auth_repository.dart';

part 'login_state.dart';

class LoginCubit extends Cubit<LoginState> {
  final AuthRepository _authRepository;

  LoginCubit(this._authRepository) : super(LoginInitial());

  Future<void> login({required String email, required String password}) async {
    if (state is LoginLoading) return;
    if (!email.contains('@') || password.isEmpty) {
      emit(LoginError(message: 'Enter your email and password.'));
      return;
    }
    emit(LoginLoading());

    try {
      await _authRepository.login(email: email, password: password);
      if (!isClosed) emit(LoginSuccess());
    } on FirebaseAuthException catch (error) {
      if (!isClosed) {
        emit(LoginError(message: error.message ?? 'Unable to sign in.'));
      }
    } catch (_) {
      if (!isClosed) emit(LoginError(message: 'Unable to sign in. Try again.'));
    }
  }

  Future<void> loginWithGoogle() async {
    if (state is LoginLoading) return;
    emit(LoginLoading());

    try {
      final credential = await _authRepository.loginWithGoogle();
      if (!isClosed) {
        emit(credential == null ? LoginInitial() : LoginSuccess());
      }
    } catch (_) {
      if (!isClosed) {
        emit(
          LoginError(
            message:
                'Google sign-in is unavailable. Try signing in with email.',
          ),
        );
      }
    }
  }
}
