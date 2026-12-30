import 'package:dio/dio.dart';
import 'package:mobile/core/config/env.dart';
import 'package:mobile/core/network/api_endpoints.dart';
import 'package:mobile/core/storage/secure_storage.dart';

class AuthInterceptor extends Interceptor {
  AuthInterceptor({
    required this.dio,
    required this.secureStorage,
    required this.onAuthFailed,
  });

  final Dio dio;
  final SecureStorageService secureStorage;
  final void Function() onAuthFailed;

  bool _isRefreshing = false;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // Avoid attaching token to public auth endpoints
    if (!options.path.contains('/auth/signup') &&
        !options.path.contains('/auth/login') &&
        !options.path.contains('/auth/request-otp') &&
        !options.path.contains('/auth/verify-otp') &&
        !options.path.contains('/auth/refresh')) {
      final token = await secureStorage.getAccessToken();
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }
    return handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final statusCode = err.response?.statusCode;
    final requestPath = err.requestOptions.path;

    // Do not try to refresh if the failed request itself was an auth endpoint or already retried
    final isAuthEndpoint = requestPath.contains('/auth/signup') ||
        requestPath.contains('/auth/login') ||
        requestPath.contains('/auth/request-otp') ||
        requestPath.contains('/auth/verify-otp') ||
        requestPath.contains('/auth/refresh');
    final alreadyRetried = err.requestOptions.extra['_retried'] == true;

    if (statusCode == 401 &&
        !isAuthEndpoint &&
        !alreadyRetried &&
        !_isRefreshing) {
      _isRefreshing = true;
      try {
        final refresh = await secureStorage.getRefreshToken();
        if (refresh != null && refresh.isNotEmpty) {
          final refreshDio = Dio(
            BaseOptions(
              baseUrl: Env.apiBaseUrl,
              connectTimeout:
                  const Duration(milliseconds: Env.connectTimeoutMs),
              receiveTimeout:
                  const Duration(milliseconds: Env.receiveTimeoutMs),
              headers: {'Accept': 'application/json'},
            ),
          );

          final refreshRes = await refreshDio.post<Map<String, dynamic>>(
            ApiEndpoints.refreshToken,
            data: {'refresh': refresh},
          );

          final newAccess = refreshRes.data?['access'] as String?;
          final newRefresh = refreshRes.data?['refresh'] as String? ?? refresh;

          if (newAccess != null && newAccess.isNotEmpty) {
            await secureStorage.saveTokens(
                access: newAccess, refresh: newRefresh);
            err.requestOptions.headers['Authorization'] = 'Bearer $newAccess';
            err.requestOptions.extra['_retried'] = true;

            final retryResponse = await dio.fetch<dynamic>(err.requestOptions);
            _isRefreshing = false;
            return handler.resolve(retryResponse);
          }
        }
      } catch (_) {
        // Refresh failed -> fall through to logout
      } finally {
        _isRefreshing = false;
      }

      await secureStorage.clearTokens();
      onAuthFailed();
    }

    return handler.next(err);
  }
}
