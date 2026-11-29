import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:habitly/features/auth/data/auth_repository.dart';

// ---------- Events: things that happen ----------

sealed class AuthEvent {
  const AuthEvent();
}

class AuthLoginRequested extends AuthEvent {
  const AuthLoginRequested({required this.email, required this.password});
  final String email;
  final String password;
}

class AuthSignUpRequested extends AuthEvent {
  const AuthSignUpRequested({
    required this.name,
    required this.email,
    required this.password,
  });
  final String name;
  final String email;
  final String password;
}

class AuthPasswordResetRequested extends AuthEvent {
  const AuthPasswordResetRequested(this.email);
  final String email;
}

class AuthLogoutRequested extends AuthEvent {
  const AuthLogoutRequested();
}

// Private: sent by the Bloc itself when Firebase reports a login or logout.
class _AuthUserChanged extends AuthEvent {
  const _AuthUserChanged(this.user);
  final User? user;
}

// ---------- State: what the UI shows ----------

enum AuthStatus {
  unknown,
  authenticated,
  unauthenticated,
  loading,
  failure,
  resetSent,
}

class AuthState extends Equatable {
  const AuthState({this.status = AuthStatus.unknown, this.user, this.message});

  final AuthStatus status;
  final User? user;
  final String? message; // error text when status == failure

  bool get isLoading => status == AuthStatus.loading;

  @override
  List<Object?> get props => [status, user?.uid, message];
}

// ---------- The Bloc ----------

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc(this._repo) : super(const AuthState()) {
    on<_AuthUserChanged>(_onUserChanged);
    on<AuthLoginRequested>(_onLogin);
    on<AuthSignUpRequested>(_onSignUp);
    on<AuthPasswordResetRequested>(_onReset);
    on<AuthLogoutRequested>((event, emit) => _repo.logOut());

    // Firebase tells us whenever someone logs in or out.
    _subscription = _repo.authStateChanges.listen(
      (user) => add(_AuthUserChanged(user)),
    );
  }

  final AuthRepository _repo;
  late final StreamSubscription<User?> _subscription;

  void _onUserChanged(_AuthUserChanged event, Emitter<AuthState> emit) {
    emit(
      event.user == null
          ? const AuthState(status: AuthStatus.unauthenticated)
          : AuthState(status: AuthStatus.authenticated, user: event.user),
    );
  }

  Future<void> _onLogin(AuthLoginRequested event, Emitter<AuthState> emit) async {
  emit(const AuthState(status: AuthStatus.loading));
  try {
    await _repo.logIn(email: event.email, password: event.password);
    emit(AuthState(
      status: AuthStatus.authenticated,
      user: _repo.currentUser,
    ));
  } on AuthFailure catch (f) {
    emit(AuthState(status: AuthStatus.failure, message: f.message));
  }
}

Future<void> _onSignUp(AuthSignUpRequested event, Emitter<AuthState> emit) async {
  emit(const AuthState(status: AuthStatus.loading));
  try {
    await _repo.signUp(
      name: event.name,
      email: event.email,
      password: event.password,
    );
    emit(AuthState(
      status: AuthStatus.authenticated,
      user: _repo.currentUser,
    ));
  } on AuthFailure catch (f) {
    emit(AuthState(status: AuthStatus.failure, message: f.message));
  }
}

  Future<void> _onReset(
    AuthPasswordResetRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthState(status: AuthStatus.loading));
    try {
      await _repo.sendPasswordReset(event.email);
      emit(const AuthState(status: AuthStatus.resetSent));
    } on AuthFailure catch (f) {
      emit(AuthState(status: AuthStatus.failure, message: f.message));
    }
  }

  @override
  Future<void> close() {
    _subscription.cancel();
    return super.close();
  }
}