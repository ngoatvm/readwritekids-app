import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/providers/core_providers.dart';
import '../../learner/application/learner_controller.dart';
import '../data/auth_models.dart';
import '../data/auth_repository.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

class AuthState {
  final AuthStatus status;
  final Caregiver? caregiver;

  /// True when we have a session but could not reach the server to confirm it.
  final bool offline;

  const AuthState({required this.status, this.caregiver, this.offline = false});
  const AuthState.unknown() : this(status: AuthStatus.unknown);
  const AuthState.unauthenticated() : this(status: AuthStatus.unauthenticated);
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(ref.watch(apiClientProvider), ref.watch(tokenStorageProvider));
});

final authControllerProvider = StateNotifierProvider<AuthController, AuthState>((ref) {
  return AuthController(ref);
});

/// Caregiver session. Children can keep learning from local data without one: a session
/// is needed for setup, syncing and the grown-ups area.
class AuthController extends StateNotifier<AuthState> {
  final Ref _ref;

  AuthController(this._ref) : super(const AuthState.unknown()) {
    _ref.read(apiClientProvider).onSessionExpired = _onSessionExpired;
    _bootstrap();
  }

  AuthRepository get _repo => _ref.read(authRepositoryProvider);

  /// Restores a saved session on launch. Always resolves, so the app never sticks on splash.
  Future<void> _bootstrap() async {
    try {
      if (!await _repo.hasSession()) {
        state = const AuthState.unauthenticated();
        return;
      }
      final caregiver = await _repo.me();
      await _ref.read(learnerControllerProvider.notifier).onSignedIn(caregiver);
      state = AuthState(status: AuthStatus.authenticated, caregiver: caregiver);
    } on ApiException catch (e) {
      // Offline or server trouble: keep the session so lessons and sync work later.
      state = e.isUnauthorized
          ? const AuthState.unauthenticated()
          : const AuthState(status: AuthStatus.authenticated, offline: true);
    } catch (_) {
      state = const AuthState(status: AuthStatus.authenticated, offline: true);
    }
  }

  void _onSessionExpired() {
    // Local learner data is kept, so unsynced results survive until the same caregiver signs in.
    if (state.status == AuthStatus.authenticated) state = const AuthState.unauthenticated();
  }

  Future<void> register({required String email, required String password, String? displayName}) async {
    final c = await _repo.register(email: email, password: password, displayName: displayName);
    await _finishSignIn(c);
  }

  Future<void> login({required String email, required String password}) async {
    final c = await _repo.login(email: email, password: password);
    await _finishSignIn(c);
  }

  Future<void> _finishSignIn(Caregiver c) async {
    // Load consent and children first, so the router lands on the right screen.
    await _ref.read(learnerControllerProvider.notifier).onSignedIn(c);
    state = AuthState(status: AuthStatus.authenticated, caregiver: c);
  }

  /// Re-reads the account, for example after the email address was confirmed in a browser.
  Future<void> refreshCaregiver() async {
    try {
      final c = await _repo.me();
      if (state.status == AuthStatus.authenticated) {
        state = AuthState(status: AuthStatus.authenticated, caregiver: c, offline: state.offline);
      }
    } catch (_) {
      // Offline: the card just stays as it was.
    }
  }

  Future<void> resendVerification() => _repo.resendVerification();

  Future<String> exportAccount() => _repo.exportAccount();

  /// Signs out and removes this child's data from the device.
  Future<void> signOut() async {
    await _repo.logout();
    await _ref.read(learnerControllerProvider.notifier).wipeLocal();
    state = const AuthState.unauthenticated();
  }

  /// Deletes the account and everything stored for it, on the server and on this device.
  Future<void> deleteAccount(String password) async {
    await _repo.deleteAccount(password);
    await _ref.read(learnerControllerProvider.notifier).wipeLocal();
    state = const AuthState.unauthenticated();
  }
}
