import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logger/logger.dart';
import 'package:mobile/core/config/env.dart';
import 'package:mobile/core/network/auth_interceptor.dart';
import 'package:mobile/core/router/guards.dart';
import 'package:mobile/core/storage/secure_storage.dart';

final loggerProvider = Provider<Logger>((ref) {
  return Logger(
    printer: PrettyPrinter(
      methodCount: 0,
      errorMethodCount: 5,
      lineLength: 80,
      colors: true,
      printEmojis: true,
    ),
  );
});

final dioProvider = Provider<Dio>((ref) {
  final secureStorage = ref.watch(secureStorageProvider);

  final dio = Dio(
    BaseOptions(
      baseUrl: Env.apiBaseUrl,
      connectTimeout: const Duration(milliseconds: Env.connectTimeoutMs),
      receiveTimeout: const Duration(milliseconds: Env.receiveTimeoutMs),
      sendTimeout: const Duration(milliseconds: Env.sendTimeoutMs),
      headers: {
        'Accept': 'application/json',
      },
    ),
  );

  dio.interceptors.add(
    AuthInterceptor(
      dio: dio,
      secureStorage: secureStorage,
      onAuthFailed: () {
        ref.read(authStateProvider.notifier).setUnauthenticated();
      },
    ),
  );

  if (kDebugMode) {
    dio.interceptors.add(
      LogInterceptor(
        requestHeader: true,
        requestBody: false,
        responseHeader: false,
        responseBody: false,
        error: true,
        logPrint: (obj) {
          // Prevent logging sensitive tokens
          final str = obj.toString();
          if (!str.contains('Authorization') &&
              !str.contains('access') &&
              !str.contains('refresh')) {
            debugPrint(str);
          }
        },
      ),
    );
  }

  return dio;
});
