import 'package:equatable/equatable.dart';

import '../../domain/entities/task_entity.dart';
import '../../domain/repositories/task_repository.dart';

/// Base sealed class for all [TaskBloc] events.
sealed class TaskEvent extends Equatable {
  const TaskEvent();

  @override
  List<Object?> get props => [];
}

/// Initial fetch of all tasks from the Beeceptor CRUD API.
final class TasksFetched extends TaskEvent {
  const TasksFetched();
}

/// Pull-to-refresh reload that preserves current list visibility while refreshing.
final class TasksRefreshed extends TaskEvent {
  const TasksRefreshed();
}

/// Creates a new task via `POST`.
final class TaskCreated extends TaskEvent {
  const TaskCreated(this.params);

  final CreateTaskParams params;

  @override
  List<Object?> get props => [
        params.title,
        params.description,
        params.status,
        params.priority,
        params.assignee,
        params.dueDate,
      ];
}

/// Performs a full replacement update via `PUT`.
final class TaskUpdated extends TaskEvent {
  const TaskUpdated(this.task);

  final TaskEntity task;

  @override
  List<Object?> get props => [task];
}

/// Performs an optimistic status transition via `PATCH` with rollback on error.
final class TaskStatusChanged extends TaskEvent {
  const TaskStatusChanged({
    required this.taskId,
    required this.newStatus,
  });

  final String taskId;
  final TaskStatus newStatus;

  @override
  List<Object?> get props => [taskId, newStatus];
}

/// Performs an optimistic deletion via `DELETE` with rollback on error.
final class TaskDeleted extends TaskEvent {
  const TaskDeleted(this.taskId);

  final String taskId;

  @override
  List<Object?> get props => [taskId];
}

/// Updates the active search keyword.
final class TasksSearchChanged extends TaskEvent {
  const TasksSearchChanged(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

/// Updates the status filter (`null` = show all statuses).
final class TasksStatusFilterChanged extends TaskEvent {
  const TasksStatusFilterChanged(this.status);

  final TaskStatus? status;

  @override
  List<Object?> get props => [status];
}

/// Updates the priority filter (`null` = show all priorities).
final class TasksPriorityFilterChanged extends TaskEvent {
  const TasksPriorityFilterChanged(this.priority);

  final TaskPriority? priority;

  @override
  List<Object?> get props => [priority];
}

/// Clears all search and filter criteria.
final class TasksFiltersCleared extends TaskEvent {
  const TasksFiltersCleared();
}

/// Updates the Beeceptor CRUD API URL and re-fetches tasks.
final class ApiEndpointUpdated extends TaskEvent {
  const ApiEndpointUpdated(this.url);

  final String url;

  @override
  List<Object?> get props => [url];
}

/// Clears one-shot SnackBar feedback after it has been shown.
final class TaskFeedbackCleared extends TaskEvent {
  const TaskFeedbackCleared();
}
