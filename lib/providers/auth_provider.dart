import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/auth_service.dart';

final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService();
});

final authStateProvider = StreamProvider<AuthUser?>((ref) {
  return ref.watch(authServiceProvider).user;
});

class AuthActionState {
  final bool isLoading;
  final String? error;

  AuthActionState({this.isLoading = false, this.error});
}

class AuthActionNotifier extends StateNotifier<AuthActionState> {
  final AuthService _authService;

  AuthActionNotifier(this._authService) : super(AuthActionState());

  Future<void> signIn(String email, String password) async {
    state = AuthActionState(isLoading: true);
    try {
      await _authService.signIn(email, password);
      if (mounted) state = AuthActionState(isLoading: false);
    } catch (e) {
      if (mounted) state = AuthActionState(isLoading: false, error: e.toString());
    }
  }

  Future<void> signUp(String email, String password) async {
    state = AuthActionState(isLoading: true);
    try {
      await _authService.signUp(email, password);
      if (mounted) state = AuthActionState(isLoading: false);
    } catch (e) {
      if (mounted) state = AuthActionState(isLoading: false, error: e.toString());
    }
  }

  Future<void> signInWithGoogle() async {
    state = AuthActionState(isLoading: true);
    try {
      await _authService.signInWithGoogle();
      if (mounted) state = AuthActionState(isLoading: false);
    } catch (e) {
      if (mounted) state = AuthActionState(isLoading: false, error: e.toString());
    }
  }

  Future<void> sendVerification() async {
    state = AuthActionState(isLoading: true);
    try {
      await _authService.sendEmailVerification();
      if (mounted) state = AuthActionState(isLoading: false);
    } catch (e) {
      if (mounted) state = AuthActionState(isLoading: false, error: e.toString());
    }
  }

  Future<bool> checkVerificationStatus() async {
    state = AuthActionState(isLoading: true);
    try {
      await _authService.reloadUser();
      final isVerified = _authService.isEmailVerified;
      if (mounted) state = AuthActionState(isLoading: false);
      return isVerified;
    } catch (e) {
      if (mounted) state = AuthActionState(isLoading: false, error: e.toString());
      return false;
    }
  }

  Future<bool> resetPassword(String email) async {
    state = AuthActionState(isLoading: true);
    try {
      await _authService.sendPasswordResetEmail(email);
      if (mounted) state = AuthActionState(isLoading: false);
      return true;
    } catch (e) {
      if (mounted) state = AuthActionState(isLoading: false, error: e.toString());
      return false;
    }
  }

  Future<void> signOut() async {
    state = AuthActionState(isLoading: true);
    try {
      await _authService.signOut();
      if (mounted) state = AuthActionState(isLoading: false);
    } catch (e) {
      if (mounted) state = AuthActionState(isLoading: false, error: e.toString());
    }
  }
}

final authActionProvider = StateNotifierProvider<AuthActionNotifier, AuthActionState>((ref) {
  return AuthActionNotifier(ref.watch(authServiceProvider));
});
