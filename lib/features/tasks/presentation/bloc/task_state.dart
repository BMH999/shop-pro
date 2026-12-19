import 'package:equatable/equatable.dart';

import '../../../../core/error/api_exception.dart';
import '../../domain/entities/task_entity.dart';

/// Lifecycle status of the primary task list screen.
enum TaskListStatus {
  initial,
  loading,
  loaded,
  failure,
}

/// One-shot transient UI message (e.g. SnackBar notifications).
class TaskFeedback extends Equatable {
  const TaskFeedback({
    required this.message,
    this.isError = false,
  });

  final String message;
  final bool isError;

  @override
  List<Object?> get props => [message, isError];
}

/// Immutable state managed by [TaskBloc].
class TaskState extends Equatable {
  const TaskState({
    this.status = TaskListStatus.initial,
    this.tasks = const [],
    this.searchQuery = '',
    this.statusFilter,
    this.priorityFilter,
    this.isSubmitting = false,
    this.errorMessage,
    this.errorType,
    this.feedback,
  });

  final TaskListStatus status;
  final List<TaskEntity> tasks;
  final String searchQuery;
  final TaskStatus? statusFilter;
  final TaskPriority? priorityFilter;
  final bool isSubmitting;
  final String? errorMessage;
  final ApiErrorType? errorType;
  final TaskFeedback? feedback;

  /// Returns tasks matching the active search query, status, and priority filters.
  List<TaskEntity> get filteredTasks {
    final normalizedQuery = searchQuery.trim().toLowerCase();
    return tasks.where((task) {
      if (statusFilter != null && task.status != statusFilter) {
        return false;
      }
      if (priorityFilter != null && task.priority != priorityFilter) {
        return false;
      }
      if (normalizedQuery.isNotEmpty) {
        final matchesTitle = task.title.toLowerCase().contains(normalizedQuery);
        final matchesDesc =
            task.description.toLowerCase().contains(normalizedQuery);
        final matchesAssignee =
            task.assignee.toLowerCase().contains(normalizedQuery);
        if (!matchesTitle && !matchesDesc && !matchesAssignee) {
          return false;
        }
      }
      return true;
    }).toList();
  }

  bool get hasActiveFilters =>
      searchQuery.trim().isNotEmpty ||
      statusFilter != null ||
      priorityFilter != null;

  int get totalCount => tasks.length;
  int get todoCount => tasks.where((t) => t.status == TaskStatus.todo).length;
  int get inProgressCount =>
      tasks.where((t) => t.status == TaskStatus.inProgress).length;
  int get doneCount => tasks.where((t) => t.status == TaskStatus.done).length;

  TaskState copyWith({
    TaskListStatus? status,
    List<TaskEntity>? tasks,
    String? searchQuery,
    TaskStatus? statusFilter,
    bool clearStatusFilter = false,
    TaskPriority? priorityFilter,
    bool clearPriorityFilter = false,
    bool? isSubmitting,
    String? errorMessage,
    bool clearError = false,
    ApiErrorType? errorType,
    TaskFeedback? feedback,
    bool clearFeedback = false,
  }) {
    return TaskState(
      status: status ?? this.status,
      tasks: tasks ?? this.tasks,
      searchQuery: searchQuery ?? this.searchQuery,
      statusFilter:
          clearStatusFilter ? null : (statusFilter ?? this.statusFilter),
      priorityFilter:
          clearPriorityFilter ? null : (priorityFilter ?? this.priorityFilter),
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      errorType: clearError ? null : (errorType ?? this.errorType),
      feedback: clearFeedback ? null : (feedback ?? this.feedback),
    );
  }

  @override
  List<Object?> get props => [
        status,
        tasks,
        searchQuery,
        statusFilter,
        priorityFilter,
        isSubmitting,
        errorMessage,
        errorType,
        feedback,
      ];
}
