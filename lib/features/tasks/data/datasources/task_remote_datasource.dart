import 'dart:convert';

import 'package:dio/dio.dart';

import '../../../../core/config/api_config.dart';
import '../../../../core/error/api_exception.dart';
import '../../../../core/network/dio_client.dart';
import '../../domain/entities/task_entity.dart';
import '../../domain/repositories/task_repository.dart';
import '../models/task_model.dart';

/// Remote datasource communicating directly with Beeceptor's Free CRUD REST API.
abstract interface class TaskRemoteDataSource {
  Future<List<TaskModel>> getTasks();
  Future<TaskModel> getTaskById(String id);
  Future<TaskModel> createTask(CreateTaskParams params);
  Future<TaskModel> updateTask(TaskModel task);
  Future<TaskModel> patchTaskStatus({
    required String id,
    required TaskStatus status,
  });
  Future<void> deleteTask(String id);
}

class TaskRemoteDataSourceImpl implements TaskRemoteDataSource {
  TaskRemoteDataSourceImpl({
    required Dio dio,
    required ApiConfig apiConfig,
  }) : this._(dio, apiConfig);

  TaskRemoteDataSourceImpl._(this._dio, this._apiConfig);

  final Dio _dio;
  final ApiConfig _apiConfig;

  String get _collectionUrl => _apiConfig.endpointUrl;
  String _itemUrl(String id) => '$_collectionUrl/${Uri.encodeComponent(id)}';

  @override
  Future<List<TaskModel>> getTasks() async {
    try {
      final response = await _dio.get<dynamic>(_collectionUrl);
      final parsed = _normalizeResponseData(response.data);

      if (parsed == null) return const [];

      if (parsed is List) {
        return parsed
            .whereType<Map<dynamic, dynamic>>()
            .map((e) => TaskModel.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      }

      // Defensive fallback if an endpoint wraps items inside `{ "data": [...] }`.
      if (parsed is Map && parsed['data'] is List) {
        return (parsed['data'] as List)
            .whereType<Map<dynamic, dynamic>>()
            .map((e) => TaskModel.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      }

      throw const ApiException(
        type: ApiErrorType.unknown,
        message: 'Unexpected response format from server.',
      );
    } on DioException catch (e) {
      throw DioClient.mapDioException(e);
    }
  }

  @override
  Future<TaskModel> getTaskById(String id) async {
    try {
      final response = await _dio.get<dynamic>(_itemUrl(id));
      final parsed = _normalizeResponseData(response.data);
      if (parsed is Map<dynamic, dynamic>) {
        return TaskModel.fromJson(Map<String, dynamic>.from(parsed));
      }
      throw const ApiException(
        type: ApiErrorType.notFound,
        message: 'Task details could not be parsed.',
      );
    } on DioException catch (e) {
      throw DioClient.mapDioException(e);
    }
  }

  @override
  Future<TaskModel> createTask(CreateTaskParams params) async {
    try {
      final payload = TaskModel.toCreateJson(
        title: params.title,
        description: params.description,
        status: params.status,
        priority: params.priority,
        assignee: params.assignee,
        dueDate: params.dueDate,
      );
      final response = await _dio.post<dynamic>(_collectionUrl, data: payload);
      final parsed = _normalizeResponseData(response.data);

      if (parsed is Map<dynamic, dynamic>) {
        return TaskModel.fromJson(Map<String, dynamic>.from(parsed));
      }

      throw const ApiException(
        type: ApiErrorType.unknown,
        message: 'Server did not return the created task.',
      );
    } on DioException catch (e) {
      throw DioClient.mapDioException(e);
    }
  }

  @override
  Future<TaskModel> updateTask(TaskModel task) async {
    try {
      final payload = task.toUpdateJson();
      final response = await _dio.put<dynamic>(_itemUrl(task.id), data: payload);
      final parsed = _normalizeResponseData(response.data);

      if (parsed is Map<dynamic, dynamic>) {
        return TaskModel.fromJson(Map<String, dynamic>.from(parsed));
      }
      return task;
    } on DioException catch (e) {
      throw DioClient.mapDioException(e);
    }
  }

  @override
  Future<TaskModel> patchTaskStatus({
    required String id,
    required TaskStatus status,
  }) async {
    try {
      final payload = TaskModel.toPatchStatusJson(status);
      final response = await _dio.patch<dynamic>(_itemUrl(id), data: payload);
      final parsed = _normalizeResponseData(response.data);

      if (parsed is Map<dynamic, dynamic>) {
        return TaskModel.fromJson(Map<String, dynamic>.from(parsed));
      }

      throw const ApiException(
        type: ApiErrorType.unknown,
        message: 'Server did not return the updated task.',
      );
    } on DioException catch (e) {
      throw DioClient.mapDioException(e);
    }
  }

  @override
  Future<void> deleteTask(String id) async {
    try {
      final response = await _dio.delete<dynamic>(_itemUrl(id));
      _normalizeResponseData(response.data);
    } on DioException catch (e) {
      throw DioClient.mapDioException(e);
    }
  }

  /// Decodes raw JSON strings if needed and detects Beeceptor's unconfigured message.
  dynamic _normalizeResponseData(dynamic data) {
    if (data == null) return null;

    if (data is String) {
      final trimmed = data.trim();
      if (trimmed.isEmpty) return null;

      if (trimmed.toLowerCase().contains('nothing is configured here') ||
          trimmed.toLowerCase().contains('create a mock server on beeceptor')) {
        throw const ApiException(
          type: ApiErrorType.endpointNotConfigured,
          message:
              'This Beeceptor endpoint is not configured yet. Create a free CRUD API at beeceptor.com/crud-api and paste the URL in API Settings.',
        );
      }

      try {
        return jsonDecode(trimmed);
      } catch (_) {
        return trimmed;
      }
    }

    return data;
  }
}
