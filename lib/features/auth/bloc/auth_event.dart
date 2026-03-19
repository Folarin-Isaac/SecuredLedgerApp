import 'package:equatable/equatable.dart';

sealed class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

final class LockApp extends AuthEvent {
  const LockApp();
}

final class UnlockApp extends AuthEvent {
  const UnlockApp();
}

final class ResetInactivityTimer extends AuthEvent {
  const ResetInactivityTimer();
}