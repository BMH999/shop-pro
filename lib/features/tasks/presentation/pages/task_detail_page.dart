import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../domain/entities/task_entity.dart';
import '../bloc/task_bloc.dart';
import '../bloc/task_event.dart';
import '../bloc/task_state.dart';
import '../widgets/task_badges.dart';
import '../widgets/task_form_sheet.dart';

/// Detailed view of a single [TaskEntity] with quick status switching, edit, and delete.
class TaskDetailPage extends StatelessWidget {
  const TaskDetailPage({super.key, required this.taskId});

  final String taskId;

  Future<void> _handleEdit(BuildContext context, TaskEntity task) async {
    final result = await TaskFormSheet.show(context, initialTask: task);
    if (result != null && context.mounted) {
      context.read<TaskBloc>().add(TaskUpdated(result.applyTo(task)));
    }
  }

  Future<void> _handleDelete(BuildContext context, TaskEntity task) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Task'),
        content: Text('Delete "${task.title}"? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      context.read<TaskBloc>().add(TaskDeleted(task.id));
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TaskBloc, TaskState>(
      builder: (context, state) {
        final task = state.tasks.cast<TaskEntity?>().firstWhere(
              (t) => t?.id == taskId,
              orElse: () => null,
            );

        if (task == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Task Details')),
            body: const Center(child: Text('Task no longer exists.')),
          );
        }

        final theme = Theme.of(context);
        final dateFormat = DateFormat('MMM d, y');
        final dateTimeFormat = DateFormat('MMM d, y • h:mm a');

        return Scaffold(
          appBar: AppBar(
            title: const Text('Task Details'),
            actions: [
              IconButton(
                tooltip: 'Edit task',
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => _handleEdit(context, task),
              ),
              IconButton(
                tooltip: 'Delete task',
                icon: Icon(
                  Icons.delete_outline,
                  color: theme.colorScheme.error,
                ),
                onPressed: () => _handleDelete(context, task),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  TaskStatusBadge(status: task.status),
                  TaskPriorityBadge(priority: task.priority),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                task.title,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Description',
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        task.description.trim().isEmpty
                            ? 'No description provided.'
                            : task.description,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: task.description.trim().isEmpty
                              ? theme.colorScheme.onSurfaceVariant
                              : null,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Update Status',
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: SegmentedButton<TaskStatus>(
                          segments: TaskStatus.values
                              .map(
                                (s) => ButtonSegment<TaskStatus>(
                                  value: s,
                                  label: Text(s.label),
                                ),
                              )
                              .toList(),
                          selected: {task.status},
                          onSelectionChanged: (selection) {
                            context.read<TaskBloc>().add(
                                  TaskStatusChanged(
                                    taskId: task.id,
                                    newStatus: selection.first,
                                  ),
                                );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Column(
                  children: [
                    _DetailRow(
                      icon: Icons.tag_rounded,
                      label: 'Resource ID',
                      value: task.id,
                    ),
                    const Divider(height: 1),
                    _DetailRow(
                      icon: Icons.person_outline_rounded,
                      label: 'Assignee',
                      value: task.assignee.trim().isEmpty
                          ? 'Unassigned'
                          : task.assignee,
                    ),
                    const Divider(height: 1),
                    _DetailRow(
                      icon: Icons.calendar_today_rounded,
                      label: 'Due Date',
                      value: task.dueDate == null
                          ? 'Not set'
                          : dateFormat.format(task.dueDate!),
                    ),
                    if (task.createdAt != null) ...[
                      const Divider(height: 1),
                      _DetailRow(
                        icon: Icons.schedule_rounded,
                        label: 'Created',
                        value: dateTimeFormat.format(task.createdAt!.toLocal()),
                      ),
                    ],
                    if (task.updatedAt != null) ...[
                      const Divider(height: 1),
                      _DetailRow(
                        icon: Icons.update_rounded,
                        label: 'Last Updated',
                        value: dateTimeFormat.format(task.updatedAt!.toLocal()),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Icon(icon, size: 18, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: 12),
          Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const Spacer(),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
