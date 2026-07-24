import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hirenix/model/response/user_model.dart';
import 'package:hirenix/service/api_service.dart';
import 'package:hirenix/service/session_storage.dart';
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
      await SessionStorage.saveSession(token: token, user: user.toJson());
      emit(Authenticated(user: user, token: token));
    } catch (e, stack) {
      debugPrint('Login error: $e\n$stack');
      emit(const AuthError(message: 'Connection failed. Please try again.'));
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
      await SessionStorage.saveSession(token: token, user: user.toJson());
      emit(Authenticated(user: user, token: token));
    } catch (e, stack) {
      debugPrint('Signup error: $e\n$stack');
      emit(const AuthError(message: 'Connection failed. Please try again.'));
    }
  }

  /// Restores a previously saved session (if any and still valid) without
  /// hitting the network, so a returning user skips straight past login.
  Future<void> tryAutoLogin() async {
    try {
      final session = await SessionStorage.loadSession();
      if (session == null) {
        emit(const AuthInitial());
        return;
      }

      final token = session['token'] as String;
      if (_isTokenExpired(token)) {
        await SessionStorage.clearSession();
        emit(const AuthInitial());
        return;
      }

      final user = UserModel.fromJson(session['user'] as Map<String, dynamic>);
      ApiService.setToken(token);
      emit(Authenticated(user: user, token: token));
    } catch (e, stack) {
      debugPrint('Auto-login error: $e\n$stack');
      emit(const AuthInitial());
    }
  }

  Future<void> logout() async {
    try {
      await ApiService.logout();
    } catch (e, stack) {
      debugPrint('Logout API error: $e\n$stack');
    }
    ApiService.clearToken();
    await SessionStorage.clearSession();
    emit(const AuthInitial());
  }

  /// Permanently deletes the signed-in user's account. Throws on failure
  /// (e.g. wrong password) so the caller can show an inline error without
  /// disturbing the current Authenticated state.
  Future<void> deleteAccount({String? password}) async {
    final result = await ApiService.deleteAccount(password: password);
    if (result['success'] != true) {
      throw Exception(result['message'] ?? 'Failed to delete account');
    }

    ApiService.clearToken();
    await SessionStorage.clearSession();
    emit(const AuthInitial());
  }

  void reset() => emit(const AuthInitial());

  bool _isTokenExpired(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) return true;

      final payload = utf8.decode(base64Url.decode(base64Url.normalize(parts[1])));
      final claims = jsonDecode(payload) as Map<String, dynamic>;
      final exp = claims['exp'] as int?;
      if (exp == null) return false;

      return DateTime.now().isAfter(DateTime.fromMillisecondsSinceEpoch(exp * 1000));
    } catch (_) {
      return true;
    }
  }
}
