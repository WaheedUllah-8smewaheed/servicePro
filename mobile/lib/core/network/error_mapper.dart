import 'package:dio/dio.dart';
import 'package:mobile/core/error/failures.dart';

abstract final class ErrorMapper {
  static Failure map(Object error) {
    if (error is DioException) {
      return _mapDioException(error);
    }
    if (error is Failure) {
      return error;
    }
    return UnknownFailure(error.toString());
  }

  static Failure _mapDioException(DioException exception) {
    switch (exception.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
      case DioExceptionType.transformTimeout:
        return const NetworkFailure(
          'Unable to connect to the server. Please check your internet connection.',
        );

      case DioExceptionType.badResponse:
        return _mapBadResponse(exception.response);

      case DioExceptionType.cancel:
        return const NetworkFailure('Request was cancelled.');

      case DioExceptionType.badCertificate:
        return const NetworkFailure('Invalid server security certificate.');

      case DioExceptionType.unknown:
        return const NetworkFailure(
            'Connection interrupted. Please verify server connectivity.');
    }
  }

  static Failure _mapBadResponse(Response<dynamic>? response) {
    if (response == null) {
      return const ServerFailure('No response received from server.');
    }

    final statusCode = response.statusCode;
    final data = response.data;

    String message = 'Server returned an error ($statusCode).';
    Map<String, dynamic> fieldErrors = {};

    if (data is Map<String, dynamic>) {
      // Backend consistent error format: {"error": {"message": "...", "details": ...}}
      if (data.containsKey('error') && data['error'] is Map<String, dynamic>) {
        final errorObj = data['error'] as Map<String, dynamic>;
        message = errorObj['message']?.toString() ?? message;
        if (errorObj['details'] is Map<String, dynamic>) {
          fieldErrors = errorObj['details'] as Map<String, dynamic>;
        }
      } else if (data.containsKey('detail')) {
        message = data['detail'].toString();
      } else if (data.containsKey('message')) {
        message = data['message'].toString();
      }
    }

    if (statusCode == 401) {
      return AuthFailure(message);
    }

    if (statusCode == 404) {
      return NotFoundFailure(message);
    }

    if (statusCode == 400) {
      if (message.toLowerCase().contains('insufficient') ||
          message.toLowerCase().contains('credit') ||
          message.toLowerCase().contains('balance')) {
        return InsufficientCreditsFailure(message);
      }
      return ValidationFailure(message, fieldErrors);
    }

    return ServerFailure(message, statusCode);
  }
}
