import '../../domain/entities/task_entity.dart';

/// Data transfer model for [TaskEntity] with defensive JSON serialization.
///
/// Beeceptor CRUD APIs are schema-flexible, so [fromJson] safely handles
/// missing optional fields, numeric or string IDs, and fallback enum values.
class TaskModel extends TaskEntity {
  const TaskModel({
    required super.id,
    required super.title,
    required super.description,
    required super.status,
    required super.priority,
    super.assignee,
    super.dueDate,
    super.createdAt,
    super.updatedAt,
  });

  factory TaskModel.fromEntity(TaskEntity entity) {
    return TaskModel(
      id: entity.id,
      title: entity.title,
      description: entity.description,
      status: entity.status,
      priority: entity.priority,
      assignee: entity.assignee,
      dueDate: entity.dueDate,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }

  factory TaskModel.fromJson(Map<String, dynamic> json) {
    final rawId = json['id'] ?? json['_id'];
    return TaskModel(
      id: rawId?.toString() ?? '',
      title: (json['title'] ?? json['name'] ?? 'Untitled Task').toString(),
      description: (json['description'] ?? '').toString(),
      status: TaskStatus.fromApiValue(json['status']?.toString()),
      priority: TaskPriority.fromApiValue(json['priority']?.toString()),
      assignee: (json['assignee'] ?? '').toString(),
      dueDate: _tryParseDate(json['dueDate']),
      createdAt: _tryParseDate(json['createdAt']),
      updatedAt: _tryParseDate(json['updatedAt']),
    );
  }

  /// Payload for `POST /api/tasks` (omits `id` so Beeceptor auto-generates it).
  static Map<String, dynamic> toCreateJson({
    required String title,
    required String description,
    required TaskStatus status,
    required TaskPriority priority,
    String assignee = '',
    DateTime? dueDate,
  }) {
    final now = DateTime.now().toUtc().toIso8601String();
    return {
      'title': title.trim(),
      'description': description.trim(),
      'status': status.apiValue,
      'priority': priority.apiValue,
      'assignee': assignee.trim(),
      'dueDate': dueDate?.toUtc().toIso8601String(),
      'createdAt': now,
      'updatedAt': now,
    };
  }

  /// Payload for `PUT /api/tasks/:id` (full replacement).
  Map<String, dynamic> toUpdateJson() {
    return {
      'id': id,
      'title': title.trim(),
      'description': description.trim(),
      'status': status.apiValue,
      'priority': priority.apiValue,
      'assignee': assignee.trim(),
      'dueDate': dueDate?.toUtc().toIso8601String(),
      'createdAt': createdAt?.toUtc().toIso8601String(),
      'updatedAt': DateTime.now().toUtc().toIso8601String(),
    };
  }

  /// Payload for `PATCH /api/tasks/:id` (partial status update).
  static Map<String, dynamic> toPatchStatusJson(TaskStatus status) {
    return {
      'status': status.apiValue,
      'updatedAt': DateTime.now().toUtc().toIso8601String(),
    };
  }

  static DateTime? _tryParseDate(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    final str = value.toString().trim();
    if (str.isEmpty) return null;
    return DateTime.tryParse(str);
  }
}
