import 'package:crud_api_integration/features/tasks/data/models/task_model.dart';
import 'package:crud_api_integration/features/tasks/domain/entities/task_entity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('TaskModel', () {
    test('parses complete Beeceptor JSON payload accurately', () {
      final json = {
        'id': '83f1a6b994ba9b89e582',
        'title': 'Build CRUD integration',
        'description': 'Connect Flutter BLoC to Beeceptor',
        'status': 'in_progress',
        'priority': 'high',
        'assignee': 'Alex',
        'dueDate': '2026-12-31T00:00:00.000Z',
        'createdAt': '2026-12-19T10:00:00.000Z',
        'updatedAt': '2026-12-19T11:00:00.000Z',
      };

      final model = TaskModel.fromJson(json);

      expect(model.id, '83f1a6b994ba9b89e582');
      expect(model.title, 'Build CRUD integration');
      expect(model.description, 'Connect Flutter BLoC to Beeceptor');
      expect(model.status, TaskStatus.inProgress);
      expect(model.priority, TaskPriority.high);
      expect(model.assignee, 'Alex');
      expect(model.dueDate, DateTime.utc(2026, 12, 31));
      expect(model.createdAt, DateTime.utc(2026, 12, 19, 10));
      expect(model.updatedAt, DateTime.utc(2026, 12, 19, 11));
    });

    test('handles flexible schema with numeric IDs and missing optional fields', () {
      final json = <String, dynamic>{
        'id': 42,
        'name': 'Fallback title from name',
        'status': 'unknown_status',
        'priority': 'invalid',
      };

      final model = TaskModel.fromJson(json);

      expect(model.id, '42');
      expect(model.title, 'Fallback title from name');
      expect(model.description, '');
      expect(model.status, TaskStatus.todo);
      expect(model.priority, TaskPriority.medium);
      expect(model.assignee, '');
      expect(model.dueDate, isNull);
    });

    test('toCreateJson omits id so Beeceptor auto-generates it', () {
      final payload = TaskModel.toCreateJson(
        title: '  Write tests  ',
        description: '  Unit + BLoC tests  ',
        status: TaskStatus.todo,
        priority: TaskPriority.high,
        assignee: '  Sam  ',
      );

      expect(payload.containsKey('id'), isFalse);
      expect(payload['title'], 'Write tests');
      expect(payload['description'], 'Unit + BLoC tests');
      expect(payload['status'], 'todo');
      expect(payload['priority'], 'high');
      expect(payload['assignee'], 'Sam');
      expect(payload['createdAt'], isNotNull);
      expect(payload['updatedAt'], isNotNull);
    });

    test('toPatchStatusJson emits partial status payload', () {
      final payload = TaskModel.toPatchStatusJson(TaskStatus.done);

      expect(payload['status'], 'done');
      expect(payload['updatedAt'], isNotNull);
      expect(payload.length, 2);
    });
  });
}
