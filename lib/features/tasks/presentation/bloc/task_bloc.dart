import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/config/api_config.dart';
import '../../../../core/error/api_exception.dart';
import '../../domain/entities/task_entity.dart';
import '../../domain/repositories/task_repository.dart';
import 'task_event.dart';
import 'task_state.dart';

/// BLoC coordinating all CRUD operations, filtering, search, and optimistic updates.
class TaskBloc extends Bloc<TaskEvent, TaskState> {
  TaskBloc({
    required TaskRepository repository,
    required ApiConfig apiConfig,
  }) : this._(repository, apiConfig);

  TaskBloc._(this._repository, this._apiConfig) : super(const TaskState()) {
    on<TasksFetched>(_onTasksFetched);
    on<TasksRefreshed>(_onTasksRefreshed);
    on<TaskCreated>(_onTaskCreated);
    on<TaskUpdated>(_onTaskUpdated);
    on<TaskStatusChanged>(_onTaskStatusChanged);
    on<TaskDeleted>(_onTaskDeleted);
    on<TasksSearchChanged>(_onSearchChanged);
    on<TasksStatusFilterChanged>(_onStatusFilterChanged);
    on<TasksPriorityFilterChanged>(_onPriorityFilterChanged);
    on<TasksFiltersCleared>(_onFiltersCleared);
    on<ApiEndpointUpdated>(_onApiEndpointUpdated);
    on<TaskFeedbackCleared>(_onFeedbackCleared);
  }

  final TaskRepository _repository;
  final ApiConfig _apiConfig;

  Future<void> _onTasksFetched(
    TasksFetched event,
    Emitter<TaskState> emit,
  ) async {
    emit(
      state.copyWith(
        status: TaskListStatus.loading,
        clearError: true,
        clearFeedback: true,
      ),
    );

    try {
      final tasks = await _repository.getTasks();
      emit(
        state.copyWith(
          status: TaskListStatus.loaded,
          tasks: _sortTasks(tasks),
          clearError: true,
        ),
      );
    } on ApiException catch (e) {
      emit(
        state.copyWith(
          status: TaskListStatus.failure,
          errorMessage: e.message,
          errorType: e.type,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: TaskListStatus.failure,
          errorMessage: 'Unexpected error while loading tasks: $e',
          errorType: ApiErrorType.unknown,
        ),
      );
    }
  }

  Future<void> _onTasksRefreshed(
    TasksRefreshed event,
    Emitter<TaskState> emit,
  ) async {
    try {
      final tasks = await _repository.getTasks();
      emit(
        state.copyWith(
          status: TaskListStatus.loaded,
          tasks: _sortTasks(tasks),
          clearError: true,
          clearFeedback: true,
        ),
      );
    } on ApiException catch (e) {
      if (state.tasks.isEmpty) {
        emit(
          state.copyWith(
            status: TaskListStatus.failure,
            errorMessage: e.message,
            errorType: e.type,
          ),
        );
      } else {
        emit(
          state.copyWith(
            feedback: TaskFeedback(message: e.message, isError: true),
          ),
        );
      }
    } catch (e) {
      emit(
        state.copyWith(
          feedback: TaskFeedback(
            message: 'Failed to refresh tasks: $e',
            isError: true,
          ),
        ),
      );
    }
  }

  Future<void> _onTaskCreated(
    TaskCreated event,
    Emitter<TaskState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true, clearFeedback: true));
    try {
      final created = await _repository.createTask(event.params);
      final updatedList = _sortTasks([created, ...state.tasks]);
      emit(
        state.copyWith(
          status: TaskListStatus.loaded,
          tasks: updatedList,
          isSubmitting: false,
          clearError: true,
          feedback: const TaskFeedback(message: 'Task created successfully'),
        ),
      );
    } on ApiException catch (e) {
      emit(
        state.copyWith(
          isSubmitting: false,
          feedback: TaskFeedback(message: e.message, isError: true),
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isSubmitting: false,
          feedback: TaskFeedback(
            message: 'Failed to create task: $e',
            isError: true,
          ),
        ),
      );
    }
  }

  Future<void> _onTaskUpdated(
    TaskUpdated event,
    Emitter<TaskState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true, clearFeedback: true));
    try {
      final updated = await _repository.updateTask(event.task);
      final updatedList = _sortTasks(
        state.tasks
            .map((task) => task.id == updated.id ? updated : task)
            .toList(),
      );
      emit(
        state.copyWith(
          status: TaskListStatus.loaded,
          tasks: updatedList,
          isSubmitting: false,
          feedback: const TaskFeedback(message: 'Task updated successfully'),
        ),
      );
    } on ApiException catch (e) {
      emit(
        state.copyWith(
          isSubmitting: false,
          feedback: TaskFeedback(message: e.message, isError: true),
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isSubmitting: false,
          feedback: TaskFeedback(
            message: 'Failed to update task: $e',
            isError: true,
          ),
        ),
      );
    }
  }

  Future<void> _onTaskStatusChanged(
    TaskStatusChanged event,
    Emitter<TaskState> emit,
  ) async {
    final previousTasks = List<TaskEntity>.from(state.tasks);
    final index = previousTasks.indexWhere((t) => t.id == event.taskId);
    if (index == -1) return;

    final target = previousTasks[index];
    if (target.status == event.newStatus) return;

    // Optimistic UI update for instant perceived responsiveness.
    final optimisticTask = target.copyWith(
      status: event.newStatus,
      updatedAt: DateTime.now().toUtc(),
    );
    final optimisticList = List<TaskEntity>.from(previousTasks)
      ..[index] = optimisticTask;

    emit(state.copyWith(tasks: optimisticList, clearFeedback: true));

    try {
      final serverTask = await _repository.patchTaskStatus(
        id: event.taskId,
        status: event.newStatus,
      );
      final syncedList = state.tasks
          .map((t) => t.id == serverTask.id ? serverTask : t)
          .toList();
      emit(
        state.copyWith(
          tasks: syncedList,
          feedback: TaskFeedback(
            message: 'Moved to ${event.newStatus.label}',
          ),
        ),
      );
    } on ApiException catch (e) {
      // Roll back optimistic change if the server rejects it.
      emit(
        state.copyWith(
          tasks: previousTasks,
          feedback: TaskFeedback(message: e.message, isError: true),
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          tasks: previousTasks,
          feedback: TaskFeedback(
            message: 'Failed to update status: $e',
            isError: true,
          ),
        ),
      );
    }
  }

  Future<void> _onTaskDeleted(
    TaskDeleted event,
    Emitter<TaskState> emit,
  ) async {
    final previousTasks = List<TaskEntity>.from(state.tasks);
    final remaining =
        previousTasks.where((task) => task.id != event.taskId).toList();

    // Optimistically remove item from list.
    emit(state.copyWith(tasks: remaining, clearFeedback: true));

    try {
      await _repository.deleteTask(event.taskId);
      emit(
        state.copyWith(
          feedback: const TaskFeedback(message: 'Task deleted'),
        ),
      );
    } on ApiException catch (e) {
      // Restore item on failure.
      emit(
        state.copyWith(
          tasks: previousTasks,
          feedback: TaskFeedback(message: e.message, isError: true),
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          tasks: previousTasks,
          feedback: TaskFeedback(
            message: 'Failed to delete task: $e',
            isError: true,
          ),
        ),
      );
    }
  }

  void _onSearchChanged(
    TasksSearchChanged event,
    Emitter<TaskState> emit,
  ) {
    emit(state.copyWith(searchQuery: event.query, clearFeedback: true));
  }

  void _onStatusFilterChanged(
    TasksStatusFilterChanged event,
    Emitter<TaskState> emit,
  ) {
    emit(
      state.copyWith(
        statusFilter: event.status,
        clearStatusFilter: event.status == null,
        clearFeedback: true,
      ),
    );
  }

  void _onPriorityFilterChanged(
    TasksPriorityFilterChanged event,
    Emitter<TaskState> emit,
  ) {
    emit(
      state.copyWith(
        priorityFilter: event.priority,
        clearPriorityFilter: event.priority == null,
        clearFeedback: true,
      ),
    );
  }

  void _onFiltersCleared(
    TasksFiltersCleared event,
    Emitter<TaskState> emit,
  ) {
    emit(
      state.copyWith(
        searchQuery: '',
        clearStatusFilter: true,
        clearPriorityFilter: true,
        clearFeedback: true,
      ),
    );
  }

  Future<void> _onApiEndpointUpdated(
    ApiEndpointUpdated event,
    Emitter<TaskState> emit,
  ) async {
    await _apiConfig.setEndpointUrl(event.url);
    add(const TasksFetched());
  }

  void _onFeedbackCleared(
    TaskFeedbackCleared event,
    Emitter<TaskState> emit,
  ) {
    emit(state.copyWith(clearFeedback: true));
  }

  /// Keeps newest tasks at the top when timestamps are available.
  List<TaskEntity> _sortTasks(List<TaskEntity> tasks) {
    final copy = List<TaskEntity>.from(tasks);
    copy.sort((a, b) {
      final aDate = a.updatedAt ?? a.createdAt;
      final bDate = b.updatedAt ?? b.createdAt;
      if (aDate == null && bDate == null) return 0;
      if (aDate == null) return 1;
      if (bDate == null) return -1;
      return bDate.compareTo(aDate);
    });
    return copy;
  }
}
