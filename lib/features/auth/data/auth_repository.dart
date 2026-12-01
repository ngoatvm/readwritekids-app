import 'dart:convert';

import '../../../core/network/api_client.dart';
import '../../../core/storage/token_storage.dart';
import 'auth_models.dart';

/// Caregiver account calls. Tokens go straight into secure storage.
class AuthRepository {
  final ApiClient _api;
  final TokenStorage _tokens;

  AuthRepository(this._api, this._tokens);

  Future<bool> hasSession() async => (await _tokens.readRefreshToken())?.isNotEmpty ?? false;

  Future<Caregiver> register({required String email, required String password, String? displayName}) =>
      _signIn('/api/auth/register', {
        'email': email,
        'password': password,
        if (displayName != null && displayName.trim().isNotEmpty) 'displayName': displayName.trim(),
      });

  Future<Caregiver> login({required String email, required String password}) =>
      _signIn('/api/auth/login', {'email': email, 'password': password});

  Future<Caregiver> me() async {
    final res = await _api.get('/api/auth/me');
    return Caregiver.fromJson(res.dataMap);
  }

  /// Ends the server session (best effort) and always clears local tokens.
  Future<void> logout() async {
    final refresh = await _tokens.readRefreshToken();
    try {
      if (refresh != null) await _api.post('/api/auth/logout', body: {'refreshToken': refresh});
    } catch (_) {
      // Offline sign-out still has to work. The token expires on its own.
    }
    await _tokens.clear();
  }

  /// Asks for a reset link. Always looks the same whether or not the email has an account.
  Future<void> forgotPassword(String email) => _api.post('/api/auth/forgot-password', body: {'email': email});

  Future<void> resendVerification() => _api.post('/api/auth/resend-verification', body: {});

  /// Everything stored for the account, as pretty JSON text.
  Future<String> exportAccount() async {
    final res = await _api.get('/api/account/export');
    return const JsonEncoder.withIndent('  ').convert(res.data);
  }

  Future<void> deleteAccount(String password) async {
    await _api.post('/api/auth/delete-account', body: {'password': password});
    await _tokens.clear();
  }

  Future<Caregiver> _signIn(String path, Map<String, dynamic> body) async {
    final res = await _api.post(path, body: body);
    final data = res.dataMap;
    await _tokens.writeTokens(
      access: data['accessToken'] as String,
      refresh: data['refreshToken'] as String,
    );
    return Caregiver.fromJson(Map<String, dynamic>.from(data['caregiver'] as Map));
  }
}
