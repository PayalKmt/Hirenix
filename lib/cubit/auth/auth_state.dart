import 'package:equatable/equatable.dart';
import 'package:hirenix/model/response/user_model.dart';

abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {
  const AuthInitial();
}

class AuthLoading extends AuthState {
  const AuthLoading();
}

class OtpSent extends AuthState {
  final String verificationId;
  final int? forceResendingToken;

  const OtpSent({required this.verificationId, this.forceResendingToken});

  @override
  List<Object?> get props => [verificationId, forceResendingToken];
}

class AuthVerified extends AuthState {
  const AuthVerified();
}

class Authenticated extends AuthState {
  final UserModel user;
  final bool isNewUser;

  const Authenticated({required this.user, required this.isNewUser});

  @override
  List<Object?> get props => [user, isNewUser];
}

class AuthError extends AuthState {
  final String message;

  const AuthError({required this.message});

  @override
  List<Object?> get props => [message];
}
