import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../error/api_exception.dart';

/// Factory and error mapper for the application's [Dio] HTTP client.
class DioClient {
  DioClient({Dio? dio})
      : dio = dio ??
            Dio(
              BaseOptions(
                connectTimeout: const Duration(seconds: 15),
                receiveTimeout: const Duration(seconds: 15),
                sendTimeout: const Duration(seconds: 15),
                headers: const {
                  'Content-Type': 'application/json',
                  'Accept': 'application/json',
                },
              ),
            ) {
    if (kDebugMode) {
      this.dio.interceptors.add(
            LogInterceptor(
              requestBody: true,
              responseBody: true,
              logPrint: (obj) => debugPrint(obj.toString()),
            ),
          );
    }
  }

  final Dio dio;

  /// Converts a [DioException] into a domain-friendly [ApiException].
  static ApiException mapDioException(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return const ApiException(
          type: ApiErrorType.timeout,
          message:
              'The request timed out. Please check your connection and try again.',
        );
      case DioExceptionType.connectionError:
        return const ApiException(
          type: ApiErrorType.network,
          message:
              'Unable to reach the server. Please verify your internet connection.',
        );
      case DioExceptionType.badResponse:
        return _mapStatusCode(e.response?.statusCode, e.response?.data);
      case DioExceptionType.cancel:
        return const ApiException(
          type: ApiErrorType.unknown,
          message: 'The request was cancelled.',
        );
      case DioExceptionType.badCertificate:
      case DioExceptionType.unknown:
        return ApiException(
          type: ApiErrorType.unknown,
          message: e.message ?? 'An unexpected network error occurred.',
        );
    }
  }

  static ApiException _mapStatusCode(int? statusCode, dynamic responseData) {
    final bodyText = responseData?.toString() ?? '';

    // Beeceptor returns this message when a subdomain has not been created yet.
    if (bodyText.toLowerCase().contains('nothing is configured here') ||
        bodyText.toLowerCase().contains('create a mock server on beeceptor')) {
      return ApiException(
        type: ApiErrorType.endpointNotConfigured,
        statusCode: statusCode,
        message:
            'This Beeceptor endpoint is not configured yet. Create a free CRUD API at beeceptor.com/crud-api and paste the URL in API Settings.',
      );
    }

    switch (statusCode) {
      case 400:
      case 422:
        return ApiException(
          type: ApiErrorType.badRequest,
          statusCode: statusCode,
          message: 'Invalid request payload. Please verify your input fields.',
        );
      case 404:
        return ApiException(
          type: ApiErrorType.notFound,
          statusCode: statusCode,
          message:
              'Resource not found. It may have been deleted or the endpoint URL is incorrect.',
        );
      case 429:
        return ApiException(
          type: ApiErrorType.rateLimited,
          statusCode: statusCode,
          message:
              'Beeceptor free-tier rate limit reached. Please wait a moment or switch to a new endpoint.',
        );
      default:
        if (statusCode != null && statusCode >= 500) {
          return ApiException(
            type: ApiErrorType.serverError,
            statusCode: statusCode,
            message: 'Server error ($statusCode). Please try again shortly.',
          );
        }
        return ApiException(
          type: ApiErrorType.unknown,
          statusCode: statusCode,
          message: bodyText.isNotEmpty
              ? bodyText
              : 'Request failed with status code ${statusCode ?? 'unknown'}.',
        );
    }
  }
}
