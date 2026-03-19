import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:secured_ledger_app/features/auth/bloc/auth_event.dart';
import 'package:secured_ledger_app/features/auth/bloc/auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc() : super(const AuthUnlocked()) {
    on<LockApp>(_onLock);
    on<UnlockApp>(_onUnlock);
    on<ResetInactivityTimer>(_onReset);
    _startTimer();
  }

  static const _inactivityTimeout = Duration(seconds: 15);

  Timer? _timer;

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer(_inactivityTimeout, () => add(const LockApp()));
  }

  void _onLock(LockApp event, Emitter<AuthState> emit) {
    _timer?.cancel();
    emit(const AuthLocked());
  }

  void _onUnlock(UnlockApp event, Emitter<AuthState> emit) {
    _startTimer();
    emit(const AuthUnlocked());
  }

  void _onReset(ResetInactivityTimer event, Emitter<AuthState> emit) {
    if (state is AuthUnlocked) _startTimer();
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}