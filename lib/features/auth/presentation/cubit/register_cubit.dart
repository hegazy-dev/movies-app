import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movies/features/auth/data/repositories/auth_repository.dart';
import 'package:movies/features/profile/data/repositories/profile_repository.dart';

part 'register_state.dart';

class RegisterCubit extends Cubit<RegisterState> {
  final AuthRepository _authRepository;

  RegisterCubit(this._authRepository) : super(RegisterInitial());

  Future<void> register({
    required String email,
    required String password,
    required UserProfile profile,
  }) async {
    if (state is RegisterLoading) return;
    emit(RegisterLoading());

    try {
      final credential = await _authRepository.register(
        email: email,
        password: password,
      );
      var profileSaved = false;
      try {
        final user = credential.user;
        if (user != null) {
          await ProfileRepository().saveProfile(user.uid, profile);
          profileSaved = true;
        }
      } catch (_) {
        // The account exists even if the profile write fails.
      }
      if (!isClosed) emit(RegisterSuccess(profileSaved: profileSaved));
    } on FirebaseAuthException catch (error) {
      if (!isClosed) {
        emit(RegisterError(message: error.message ?? 'Registration failed.'));
      }
    } catch (_) {
      if (!isClosed) {
        emit(
          RegisterError(message: 'Unable to create your account. Try again.'),
        );
      }
    }
  }
}
