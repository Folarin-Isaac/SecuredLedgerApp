import 'package:equatable/equatable.dart';

sealed class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

final class AuthUnlocked extends AuthState {
  const AuthUnlocked();
}

final class AuthLocked extends AuthState {
  const AuthLocked();
}