import 'dart:async';

import 'package:dio/dio.dart';

import '../config/app_config.dart';
import '../storage/token_storage.dart';
import 'api_envelope.dart';
import 'api_exception.dart';

/// HTTP client for the ReadWrite Kids API.
///
/// - Adds the bearer token to every request.
/// - On a 401 it refreshes the session once and retries the request. Refreshes are
///   serialised: the server treats a second use of the same refresh token as theft and
///   ends the session, so two calls must never refresh at the same time.
/// - If refresh fails, [onSessionExpired] runs so the app can sign out.
class ApiClient {
  ApiClient({required TokenStorage tokenStorage, Dio? dio, String? baseUrl})
      : _tokens = tokenStorage,
        _dio = dio ?? Dio() {
    _dio.options
      ..baseUrl = baseUrl ?? AppConfig.apiBaseUrl
      ..connectTimeout = AppConfig.connectTimeout
      ..receiveTimeout = AppConfig.receiveTimeout
      ..headers = {'Accept': 'application/json'}
      ..validateStatus = (s) => s != null && s >= 200 && s < 300;
    _dio.interceptors.add(InterceptorsWrapper(onRequest: _attachToken, onError: _onError));
  }

  final TokenStorage _tokens;
  final Dio _dio;
  Future<bool>? _refreshing;

  /// Called when the session can no longer be refreshed.
  void Function()? onSessionExpired;

  static const _retriedKey = 'retried';
  static const _authPaths = ['/api/auth/login', '/api/auth/register', '/api/auth/refresh', '/api/auth/logout'];

  Future<void> _attachToken(RequestOptions o, RequestInterceptorHandler h) async {
    if (!_authPaths.contains(o.path)) {
      final token = await _tokens.readAccessToken();
      if (token != null && token.isNotEmpty) o.headers['Authorization'] = 'Bearer $token';
    }
    h.next(o);
  }

  Future<void> _onError(DioException e, ErrorInterceptorHandler h) async {
    final req = e.requestOptions;
    final isAuthCall = _authPaths.contains(req.path);
    if (e.response?.statusCode == 401 && !isAuthCall && req.extra[_retriedKey] != true) {
      if (await _refreshSession()) {
        try {
          req.extra[_retriedKey] = true;
          final token = await _tokens.readAccessToken();
          req.headers['Authorization'] = 'Bearer $token';
          return h.resolve(await _dio.fetch(req));
        } on DioException catch (retryError) {
          return h.next(retryError);
        }
      }
      onSessionExpired?.call();
    }
    h.next(e);
  }

  /// One refresh at a time. Concurrent callers wait for the same result.
  Future<bool> _refreshSession() => _refreshing ??= _doRefresh().whenComplete(() => _refreshing = null);

  Future<bool> _doRefresh() async {
    try {
      final refresh = await _tokens.readRefreshToken();
      if (refresh == null || refresh.isEmpty) return false;
      // A bare Dio so a failure here cannot recurse through the interceptor.
      final bare = Dio(BaseOptions(
        baseUrl: _dio.options.baseUrl,
        connectTimeout: AppConfig.connectTimeout,
        receiveTimeout: AppConfig.receiveTimeout,
      ));
      final res = await bare.post('/api/auth/refresh', data: {'refreshToken': refresh});
      final data = ApiEnvelope.fromJson(Map<String, dynamic>.from(res.data as Map)).dataMap;
      final access = data['accessToken'] as String?;
      final next = data['refreshToken'] as String?;
      if (access == null || next == null) return false;
      await _tokens.writeTokens(access: access, refresh: next);
      return true;
    } on DioException catch (e) {
      // Only an explicit rejection ends the session. A network failure must not log the
      // caregiver out: the lesson can carry on offline and the next call will retry.
      if (e.response != null && e.response!.statusCode == 401) {
        await _tokens.clear();
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  Future<ApiEnvelope> get(String path, {Map<String, dynamic>? query}) =>
      _send(() => _dio.get(path, queryParameters: query));

  Future<ApiEnvelope> post(String path, {Object? body}) => _send(() => _dio.post(path, data: body));

  Future<ApiEnvelope> put(String path, {Object? body}) => _send(() => _dio.put(path, data: body));

  Future<ApiEnvelope> delete(String path) => _send(() => _dio.delete(path));

  Future<ApiEnvelope> _send(Future<Response<dynamic>> Function() call) async {
    try {
      final res = await call();
      final body = res.data;
      return body is Map ? ApiEnvelope.fromJson(Map<String, dynamic>.from(body)) : const ApiEnvelope(success: true, data: null, raw: {});
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}
