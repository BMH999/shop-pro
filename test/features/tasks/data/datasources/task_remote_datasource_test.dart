import 'package:crud_api_integration/core/config/api_config.dart';
import 'package:crud_api_integration/core/error/api_exception.dart';
import 'package:crud_api_integration/features/tasks/data/datasources/task_remote_datasource.dart';
import 'package:crud_api_integration/features/tasks/data/models/task_model.dart';
import 'package:crud_api_integration/features/tasks/domain/entities/task_entity.dart';
import 'package:crud_api_integration/features/tasks/domain/repositories/task_repository.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockDio extends Mock implements Dio {}

class MockApiConfig extends Mock implements ApiConfig {}

void main() {
  late MockDio mockDio;
  late MockApiConfig mockApiConfig;
  late TaskRemoteDataSourceImpl dataSource;

  const baseUrl = 'https://demo.free.beeceptor.com/api/tasks';

  setUp(() {
    mockDio = MockDio();
    mockApiConfig = MockApiConfig();
    when(() => mockApiConfig.endpointUrl).thenReturn(baseUrl);
    dataSource = TaskRemoteDataSourceImpl(
      dio: mockDio,
      apiConfig: mockApiConfig,
    );
  });

  group('TaskRemoteDataSourceImpl', () {
    test('getTasks parses JSON list from GET collection URL', () async {
      when(() => mockDio.get<dynamic>(baseUrl)).thenAnswer(
        (_) async => Response(
          requestOptions: RequestOptions(path: baseUrl),
          statusCode: 200,
          data: [
            {
              'id': '1',
              'title': 'Task 1',
              'description': 'Desc 1',
              'status': 'todo',
              'priority': 'high',
            },
          ],
        ),
      );

      final result = await dataSource.getTasks();

      expect(result, hasLength(1));
      expect(result.first.id, '1');
      expect(result.first.title, 'Task 1');
      expect(result.first.priority, TaskPriority.high);
    });

    test('getTasks throws endpointNotConfigured when Beeceptor returns setup text',
        () async {
      when(() => mockDio.get<dynamic>(baseUrl)).thenAnswer(
        (_) async => Response(
          requestOptions: RequestOptions(path: baseUrl),
          statusCode: 200,
          data:
              'Hey ya! Great to see you here. BTW, nothing is configured here. Create a mock server on Beeceptor.com',
        ),
      );

      expect(
        () => dataSource.getTasks(),
        throwsA(
          isA<ApiException>().having(
            (e) => e.type,
            'type',
            ApiErrorType.endpointNotConfigured,
          ),
        ),
      );
    });

    test('createTask posts payload and parses returned object with generated id',
        () async {
      when(() => mockDio.post<dynamic>(baseUrl, data: any(named: 'data')))
          .thenAnswer(
        (_) async => Response(
          requestOptions: RequestOptions(path: baseUrl),
          statusCode: 201,
          data: {
            'id': 'abc123',
            'title': 'Created Task',
            'description': 'Details',
            'status': 'todo',
            'priority': 'medium',
          },
        ),
      );

      final created = await dataSource.createTask(
        const CreateTaskParams(
          title: 'Created Task',
          description: 'Details',
          status: TaskStatus.todo,
          priority: TaskPriority.medium,
        ),
      );

      expect(created.id, 'abc123');
      expect(created.title, 'Created Task');
    });

    test('updateTask sends PUT to item URL', () async {
      const task = TaskModel(
        id: 't-1',
        title: 'Updated',
        description: 'Updated desc',
        status: TaskStatus.done,
        priority: TaskPriority.low,
      );

      when(
        () => mockDio.put<dynamic>('$baseUrl/t-1', data: any(named: 'data')),
      ).thenAnswer(
        (_) async => Response(
          requestOptions: RequestOptions(path: '$baseUrl/t-1'),
          statusCode: 200,
          data: {
            'id': 't-1',
            'title': 'Updated',
            'description': 'Updated desc',
            'status': 'done',
            'priority': 'low',
          },
        ),
      );

      final updated = await dataSource.updateTask(task);
      expect(updated.status, TaskStatus.done);
    });

    test('deleteTask sends DELETE to item URL and maps 429 rate limits',
        () async {
      when(() => mockDio.delete<dynamic>('$baseUrl/t-1')).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: '$baseUrl/t-1'),
          type: DioExceptionType.badResponse,
          response: Response(
            requestOptions: RequestOptions(path: '$baseUrl/t-1'),
            statusCode: 429,
            data: 'Too many requests',
          ),
        ),
      );

      expect(
        () => dataSource.deleteTask('t-1'),
        throwsA(
          isA<ApiException>().having(
            (e) => e.type,
            'type',
            ApiErrorType.rateLimited,
          ),
        ),
      );
    });
  });
}
