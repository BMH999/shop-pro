import 'package:equatable/equatable.dart';

/// Categorized error types for clean UI handling and recovery actions.
enum ApiErrorType {
  network,
  timeout,
  endpointNotConfigured,
  rateLimited,
  notFound,
  badRequest,
  serverError,
  unknown,
}

/// Typed exception surfaced from the data layer to the presentation layer.
class ApiException extends Equatable implements Exception {
  const ApiException({
    required this.message,
    required this.type,
    this.statusCode,
  });

  final String message;
  final ApiErrorType type;
  final int? statusCode;

  bool get isConfigurationIssue =>
      type == ApiErrorType.endpointNotConfigured;

  @override
  List<Object?> get props => [message, type, statusCode];

  @override
  String toString() =>
      'ApiException(type: $type, statusCode: $statusCode, message: $message)';
}
