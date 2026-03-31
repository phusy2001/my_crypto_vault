import 'package:equatable/equatable.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();
  @override
  List<Object?> get props => [];
}

class AuthCheckRequested extends AuthEvent {
  const AuthCheckRequested();
}

class AuthBiometricRequested extends AuthEvent {
  const AuthBiometricRequested();
}

class AuthPinSubmitted extends AuthEvent {
  final String pin;
  const AuthPinSubmitted(this.pin);
  @override
  List<Object?> get props => [pin];
}

class AuthPinSetRequested extends AuthEvent {
  final String pin;
  const AuthPinSetRequested(this.pin);
  @override
  List<Object?> get props => [pin];
}

class AuthLockRequested extends AuthEvent {
  const AuthLockRequested();
}
