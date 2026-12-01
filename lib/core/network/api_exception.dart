import 'package:dio/dio.dart';

/// A failed API call, with the backend's stable error code when there is one.
class ApiException implements Exception {
  final int? statusCode;
  final String code;
  final String message;

  const ApiException({this.statusCode, required this.code, required this.message});

  /// No network, a timeout, or the server could not be reached.
  bool get isOffline => statusCode == null;
  bool get isUnauthorized => statusCode == 401;
  bool get isForbidden => statusCode == 403;
  bool get isNotFound => statusCode == 404;
  bool get isConflict => statusCode == 409;
  bool get isRateLimited => statusCode == 429;

  /// Server errors and connectivity problems are worth retrying later.
  bool get isRetryable => isOffline || (statusCode != null && statusCode! >= 500) || isRateLimited;

  factory ApiException.fromDio(DioException e) {
    final res = e.response;
    if (res == null) {
      return const ApiException(
        code: 'OFFLINE',
        message: 'Cannot reach the server. Check your connection and try again.',
      );
    }
    final data = res.data;
    if (data is Map && data['error'] is Map) {
      final err = Map<String, dynamic>.from(data['error'] as Map);
      return ApiException(
        statusCode: res.statusCode,
        code: (err['code'] ?? 'ERROR').toString(),
        message: (err['message'] ?? 'Something went wrong').toString(),
      );
    }
    return ApiException(
      statusCode: res.statusCode,
      code: 'HTTP_${res.statusCode}',
      message: 'Something went wrong. Please try again.',
    );
  }

  @override
  String toString() => message;
}
