import 'package:equatable/equatable.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../services/auth_service.dart';

sealed class AuthEvent extends Equatable { @override List<Object?> get props => []; }
class AuthStarted extends AuthEvent {}
class GoogleSignInRequested extends AuthEvent {}
class SignOutRequested extends AuthEvent {}
class _AuthUserChanged extends AuthEvent { final User? user; _AuthUserChanged(this.user);
  @override List<Object?> get props => [user?.uid]; }

sealed class AuthState extends Equatable { @override List<Object?> get props => []; }
class AuthInitial extends AuthState {}
class AuthLoading extends AuthState {}
class Authenticated extends AuthState { final User user; Authenticated(this.user);
  @override List<Object?> get props => [user.uid]; }
class Unauthenticated extends AuthState { final String? error; Unauthenticated([this.error]);
  @override List<Object?> get props => [error]; }

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthService _auth;
  AuthBloc(this._auth) : super(AuthInitial()) {
    on<AuthStarted>((_, __) {
      _auth.authState.listen((user) => add(_AuthUserChanged(user)));
    });
    on<_AuthUserChanged>((e, emit) =>
        emit(e.user == null ? Unauthenticated() : Authenticated(e.user!)));
    on<GoogleSignInRequested>((e, emit) async {
      emit(AuthLoading());
      try {
        final result = await _auth.signInWithGoogle();
        if (result?.user == null) emit(Unauthenticated('Sign-in cancelled'));
        // success state arrives via authState stream
      } catch (err) { emit(Unauthenticated('$err')); }
    });
    on<SignOutRequested>((e, emit) async => _auth.signOut());
  }
}
