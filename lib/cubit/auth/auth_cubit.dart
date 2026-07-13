import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hirenix/model/response/user_model.dart';
import 'package:hirenix/service/api_service.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit() : super(const AuthInitial());

  Future<void> login({
    required String email,
    required String password,
    bool enable30Day = false,
  }) async {
    emit(const AuthLoading());
    try {
      final result = await ApiService.login(
        email: email,
        password: password,
        enable30Day: enable30Day,
      );

      if (result['success'] != true) {
        emit(AuthError(message: result['message'] ?? 'Login failed'));
        return;
      }

      final data = result['data'] as Map<String, dynamic>;
      final token = data['token'] as String;
      final userData = data['updatedUser'] as Map<String, dynamic>;
      final user = UserModel.fromJson(userData);

      ApiService.setToken(token);
      emit(Authenticated(user: user, token: token));
    } catch (e, stack) {
      debugPrint('Login error: $e\n$stack');
      emit(AuthError(message: 'Connection failed. Please try again.'));
    }
  }

  Future<void> signup({
    required String fullname,
    required String email,
    required String password,
  }) async {
    emit(const AuthLoading());
    try {
      final result = await ApiService.register(
        fullname: fullname,
        email: email,
        password: password,
      );

      if (result['success'] != true) {
        emit(AuthError(message: result['message'] ?? 'Signup failed'));
        return;
      }

      final data = result['data'] as Map<String, dynamic>;
      debugPrint('Signup response: $data');
      final token = data['token'] as String;
      final userData = data['createdUser'] as Map<String, dynamic>;
      final user = UserModel.fromJson(userData);

      ApiService.setToken(token);
      emit(Authenticated(user: user, token: token));
    } catch (e, stack) {
      debugPrint('Signup error: $e\n$stack');
      emit(AuthError(message: 'Connection failed. Please try again.'));
    }
  }

  Future<void> logout() async {
    await ApiService.logout();
    ApiService.clearToken();
    emit(const AuthInitial());
  }

  void reset() => emit(const AuthInitial());
}
