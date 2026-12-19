import '../entities/task_entity.dart';

/// Input payload for creating a new task.
class CreateTaskParams {
  const CreateTaskParams({
    required this.title,
    required this.description,
    required this.status,
    required this.priority,
    this.assignee = '',
    this.dueDate,
  });

  final String title;
  final String description;
  final TaskStatus status;
  final TaskPriority priority;
  final String assignee;
  final DateTime? dueDate;
}

/// Abstract repository contract decoupling domain/BLoC from data implementation.
abstract interface class TaskRepository {
  Future<List<TaskEntity>> getTasks();

  Future<TaskEntity> getTaskById(String id);

  Future<TaskEntity> createTask(CreateTaskParams params);

  Future<TaskEntity> updateTask(TaskEntity task);

  Future<TaskEntity> patchTaskStatus({
    required String id,
    required TaskStatus status,
  });

  Future<void> deleteTask(String id);
}
