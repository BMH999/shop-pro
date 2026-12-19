import 'package:bloc_test/bloc_test.dart';
import 'package:crud_api_integration/core/config/api_config.dart';
import 'package:crud_api_integration/core/error/api_exception.dart';
import 'package:crud_api_integration/features/tasks/domain/entities/task_entity.dart';
import 'package:crud_api_integration/features/tasks/domain/repositories/task_repository.dart';
import 'package:crud_api_integration/features/tasks/presentation/bloc/task_bloc.dart';
import 'package:crud_api_integration/features/tasks/presentation/bloc/task_event.dart';
import 'package:crud_api_integration/features/tasks/presentation/bloc/task_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockTaskRepository extends Mock implements TaskRepository {}

class MockApiConfig extends Mock implements ApiConfig {}

class FakeCreateTaskParams extends Fake implements CreateTaskParams {}

class FakeTaskEntity extends Fake implements TaskEntity {}

void main() {
  late MockTaskRepository mockRepository;
  late MockApiConfig mockApiConfig;

  final task1 = TaskEntity(
    id: '1',
    title: 'Design API layer',
    description: 'Set up Dio client',
    status: TaskStatus.todo,
    priority: TaskPriority.high,
    assignee: 'Alice',
    updatedAt: DateTime.utc(2026, 12, 19, 12),
  );

  final task2 = TaskEntity(
    id: '2',
    title: 'Write unit tests',
    description: 'Cover BLoC transitions',
    status: TaskStatus.done,
    priority: TaskPriority.low,
    assignee: 'Bob',
    updatedAt: DateTime.utc(2026, 12, 19, 10),
  );

  setUpAll(() {
    registerFallbackValue(FakeCreateTaskParams());
    registerFallbackValue(FakeTaskEntity());
    registerFallbackValue(TaskStatus.todo);
  });

  setUp(() {
    mockRepository = MockTaskRepository();
    mockApiConfig = MockApiConfig();
  });

  TaskBloc buildBloc() => TaskBloc(
        repository: mockRepository,
        apiConfig: mockApiConfig,
      );

  group('TaskBloc', () {
    blocTest<TaskBloc, TaskState>(
      'emits [loading, loaded] when TasksFetched succeeds',
      build: () {
        when(() => mockRepository.getTasks())
            .thenAnswer((_) async => [task2, task1]);
        return buildBloc();
      },
      act: (bloc) => bloc.add(const TasksFetched()),
      expect: () => [
        const TaskState(status: TaskListStatus.loading),
        TaskState(
          status: TaskListStatus.loaded,
          tasks: [task1, task2], // sorted by newest updatedAt
        ),
      ],
    );

    blocTest<TaskBloc, TaskState>(
      'emits [loading, failure] when TasksFetched fails with ApiException',
      build: () {
        when(() => mockRepository.getTasks()).thenThrow(
          const ApiException(
            message: 'Endpoint not configured',
            type: ApiErrorType.endpointNotConfigured,
          ),
        );
        return buildBloc();
      },
      act: (bloc) => bloc.add(const TasksFetched()),
      expect: () => [
        const TaskState(status: TaskListStatus.loading),
        const TaskState(
          status: TaskListStatus.failure,
          errorMessage: 'Endpoint not configured',
          errorType: ApiErrorType.endpointNotConfigured,
        ),
      ],
    );

    blocTest<TaskBloc, TaskState>(
      'adds newly created task to state on TaskCreated',
      build: () {
        when(() => mockRepository.createTask(any()))
            .thenAnswer((_) async => task1);
        return buildBloc();
      },
      seed: () => TaskState(status: TaskListStatus.loaded, tasks: [task2]),
      act: (bloc) => bloc.add(
        const TaskCreated(
          CreateTaskParams(
            title: 'Design API layer',
            description: 'Set up Dio client',
            status: TaskStatus.todo,
            priority: TaskPriority.high,
            assignee: 'Alice',
          ),
        ),
      ),
      expect: () => [
        TaskState(
          status: TaskListStatus.loaded,
          tasks: [task2],
          isSubmitting: true,
        ),
        TaskState(
          status: TaskListStatus.loaded,
          tasks: [task1, task2],
          isSubmitting: false,
          feedback: const TaskFeedback(message: 'Task created successfully'),
        ),
      ],
    );

    blocTest<TaskBloc, TaskState>(
      'optimistically updates status and rolls back on server error',
      build: () {
        when(
          () => mockRepository.patchTaskStatus(
            id: '1',
            status: TaskStatus.inProgress,
          ),
        ).thenThrow(
          const ApiException(
            message: 'Server error',
            type: ApiErrorType.serverError,
          ),
        );
        return buildBloc();
      },
      seed: () => TaskState(status: TaskListStatus.loaded, tasks: [task1]),
      act: (bloc) => bloc.add(
        const TaskStatusChanged(
          taskId: '1',
          newStatus: TaskStatus.inProgress,
        ),
      ),
      expect: () => [
        isA<TaskState>().having(
          (s) => s.tasks.first.status,
          'optimistic status',
          TaskStatus.inProgress,
        ),
        TaskState(
          status: TaskListStatus.loaded,
          tasks: [task1], // rolled back
          feedback: const TaskFeedback(message: 'Server error', isError: true),
        ),
      ],
    );

    blocTest<TaskBloc, TaskState>(
      'optimistically deletes task and restores it if DELETE fails',
      build: () {
        when(() => mockRepository.deleteTask('1')).thenThrow(
          const ApiException(
            message: 'Network failure',
            type: ApiErrorType.network,
          ),
        );
        return buildBloc();
      },
      seed: () =>
          TaskState(status: TaskListStatus.loaded, tasks: [task1, task2]),
      act: (bloc) => bloc.add(const TaskDeleted('1')),
      expect: () => [
        TaskState(status: TaskListStatus.loaded, tasks: [task2]),
        TaskState(
          status: TaskListStatus.loaded,
          tasks: [task1, task2],
          feedback:
              const TaskFeedback(message: 'Network failure', isError: true),
        ),
      ],
    );

    blocTest<TaskBloc, TaskState>(
      'filters tasks by search query, status, and priority',
      build: buildBloc,
      seed: () =>
          TaskState(status: TaskListStatus.loaded, tasks: [task1, task2]),
      act: (bloc) {
        bloc.add(const TasksSearchChanged('alice'));
        bloc.add(const TasksPriorityFilterChanged(TaskPriority.high));
      },
      verify: (bloc) {
        expect(bloc.state.filteredTasks, [task1]);
        expect(bloc.state.hasActiveFilters, isTrue);
      },
    );
  });
}
