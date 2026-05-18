import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hirenix/model/response/user_model.dart';
import 'package:hirenix/service/api_service.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit() : super(const AuthInitial());

  Future<void> sendOtp(String phoneNumber) async {
    emit(const AuthLoading());
    try {
      await FirebaseAuth.instance.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        verificationCompleted: (PhoneAuthCredential credential) async {
          await FirebaseAuth.instance.signInWithCredential(credential);
          if (!isClosed) await _handleTokenAndBackend();
        },
        verificationFailed: (FirebaseAuthException e) {
          if (!isClosed) emit(AuthError(message: e.message ?? 'Verification failed'));
        },
        codeSent: (String verificationId, int? resendToken) {
          if (!isClosed) emit(OtpSent(verificationId: verificationId, forceResendingToken: resendToken));
        },
        codeAutoRetrievalTimeout: (String verificationId) {},
      );
    } on FirebaseAuthException catch (e) {
      if (!isClosed) emit(AuthError(message: e.message ?? 'Failed to send OTP'));
    }
  }

  Future<void> verifyOtp(String otp, String verificationId) async {
    emit(const AuthLoading());
    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: otp,
      );
      await FirebaseAuth.instance.signInWithCredential(credential);
      if (!isClosed) {
        emit(const AuthVerified());
        await _handleTokenAndBackend();
      }
    } on FirebaseAuthException catch (e) {
      if (!isClosed) emit(AuthError(message: e.message ?? 'Invalid OTP'));
    }
  }

  Future<void> _handleTokenAndBackend() async {
    try {
      final idToken = await FirebaseAuth.instance.currentUser?.getIdToken();
      if (idToken == null) {
        if (!isClosed) emit(const AuthError(message: 'Failed to get auth token'));
        return;
      }

      ApiService.setIdToken(idToken);
      final result = await ApiService.login();

      if (result['success'] != true) {
        if (!isClosed) emit(AuthError(message: result['message'] ?? 'Login failed'));
        return;
      }

      final data = result['data'] as Map<String, dynamic>;
      final user = UserModel.fromJson(data['user'] as Map<String, dynamic>);
      final isNewUser = data['isNewUser'] as bool? ?? false;

      if (!isClosed) emit(Authenticated(user: user, isNewUser: isNewUser));
    } catch (e) {
      if (!isClosed) emit(const AuthError(message: 'Failed to connect to server'));
    }
  }

  Future<void> signupWithBackend({
    required String name,
    required String email,
  }) async {
    emit(const AuthLoading());
    try {
      final result = await ApiService.signup(fullName: name, email: email);

      if (result['success'] != true) {
        if (!isClosed) emit(AuthError(message: result['message'] ?? 'Signup failed'));
        return;
      }

      final data = result['data'] as Map<String, dynamic>;
      final user = UserModel.fromJson(data['user'] as Map<String, dynamic>);
      if (!isClosed) emit(Authenticated(user: user, isNewUser: false));
    } catch (e) {
      if (!isClosed) emit(const AuthError(message: 'Signup failed'));
    }
  }

  void reset() => emit(const AuthInitial());
}
