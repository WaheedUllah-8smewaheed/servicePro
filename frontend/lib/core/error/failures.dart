import 'package:equatable/equatable.dart';

sealed class Failure extends Equatable {
  const Failure(this.message, [this.statusCode]);

  final String message;
  final int? statusCode;

  @override
  List<Object?> get props => [message, statusCode];
}

class NetworkFailure extends Failure {
  const NetworkFailure(
      [super.message =
          'Network connection error. Please check your internet connection.']);
}

class ServerFailure extends Failure {
  const ServerFailure(super.message, [super.statusCode]);
}

class AuthFailure extends Failure {
  const AuthFailure(
      [super.message = 'Authentication failed. Please log in again.']);
}

class ValidationFailure extends Failure {
  const ValidationFailure(super.message, [this.fieldErrors = const {}]);

  final Map<String, dynamic> fieldErrors;

  @override
  List<Object?> get props => [message, statusCode, fieldErrors];
}

class InsufficientCreditsFailure extends Failure {
  const InsufficientCreditsFailure(super.message,
      [this.requiredCredits, this.availableCredits]);

  final double? requiredCredits;
  final double? availableCredits;

  @override
  List<Object?> get props => [message, requiredCredits, availableCredits];
}

class NotFoundFailure extends Failure {
  const NotFoundFailure(
      [super.message = 'The requested resource was not found.']);
}

class UnknownFailure extends Failure {
  const UnknownFailure(
      [super.message = 'An unexpected error occurred. Please try again.']);
}
