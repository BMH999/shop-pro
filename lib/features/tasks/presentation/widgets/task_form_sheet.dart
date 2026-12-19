import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../../domain/entities/task_entity.dart';
import '../../domain/repositories/task_repository.dart';

/// Result returned when the user submits the Create/Edit task form.
class TaskFormResult {
  const TaskFormResult({
    required this.title,
    required this.description,
    required this.status,
    required this.priority,
    required this.assignee,
    this.dueDate,
  });

  final String title;
  final String description;
  final TaskStatus status;
  final TaskPriority priority;
  final String assignee;
  final DateTime? dueDate;

  CreateTaskParams toCreateParams() => CreateTaskParams(
        title: title,
        description: description,
        status: status,
        priority: priority,
        assignee: assignee,
        dueDate: dueDate,
      );

  TaskEntity applyTo(TaskEntity existing) => existing.copyWith(
        title: title,
        description: description,
        status: status,
        priority: priority,
        assignee: assignee,
        dueDate: dueDate,
        clearDueDate: dueDate == null,
      );
}

/// Bottom sheet form for creating a new task or editing an existing one.
class TaskFormSheet extends StatefulWidget {
  const TaskFormSheet({super.key, this.initialTask});

  final TaskEntity? initialTask;

  static Future<TaskFormResult?> show(
    BuildContext context, {
    TaskEntity? initialTask,
  }) {
    return showModalBottomSheet<TaskFormResult>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => TaskFormSheet(initialTask: initialTask),
    );
  }

  @override
  State<TaskFormSheet> createState() => _TaskFormSheetState();
}

class _TaskFormSheetState extends State<TaskFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _assigneeController;

  late TaskStatus _status;
  late TaskPriority _priority;
  DateTime? _dueDate;

  bool get _isEditing => widget.initialTask != null;

  @override
  void initState() {
    super.initState();
    final task = widget.initialTask;
    _titleController = TextEditingController(text: task?.title ?? '');
    _descriptionController =
        TextEditingController(text: task?.description ?? '');
    _assigneeController = TextEditingController(text: task?.assignee ?? '');
    _status = task?.status ?? TaskStatus.todo;
    _priority = task?.priority ?? TaskPriority.medium;
    _dueDate = task?.dueDate;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _assigneeController.dispose();
    super.dispose();
  }

  Future<void> _pickDueDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null) {
      setState(() => _dueDate = picked);
    }
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(
      TaskFormResult(
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        status: _status,
        priority: _priority,
        assignee: _assigneeController.text.trim(),
        dueDate: _dueDate,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final dateFormat = DateFormat('EEE, MMM d, y');

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + bottomInset),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                _isEditing ? 'Edit Task' : 'New Task',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _titleController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Title *',
                  hintText: 'e.g., Implement OAuth token refresh',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Title is required';
                  }
                  if (value.trim().length < 3) {
                    return 'Title must be at least 3 characters';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descriptionController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  hintText: 'Add technical details, acceptance criteria, etc.',
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _assigneeController,
                textInputAction: TextInputAction.done,
                decoration: const InputDecoration(
                  labelText: 'Assignee',
                  hintText: 'e.g., Alex Chen',
                  prefixIcon: Icon(Icons.person_outline_rounded),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Status',
                style: theme.textTheme.labelLarge
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              SegmentedButton<TaskStatus>(
                segments: TaskStatus.values
                    .map(
                      (s) => ButtonSegment<TaskStatus>(
                        value: s,
                        label: Text(s.label),
                      ),
                    )
                    .toList(),
                selected: {_status},
                onSelectionChanged: (selection) {
                  setState(() => _status = selection.first);
                },
              ),
              const SizedBox(height: 16),
              Text(
                'Priority',
                style: theme.textTheme.labelLarge
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              SegmentedButton<TaskPriority>(
                segments: TaskPriority.values
                    .map(
                      (p) => ButtonSegment<TaskPriority>(
                        value: p,
                        label: Text(p.label),
                      ),
                    )
                    .toList(),
                selected: {_priority},
                onSelectionChanged: (selection) {
                  setState(() => _priority = selection.first);
                },
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _pickDueDate,
                      icon: const Icon(Icons.calendar_today_rounded, size: 18),
                      label: Text(
                        _dueDate == null
                            ? 'Set Due Date'
                            : dateFormat.format(_dueDate!),
                      ),
                    ),
                  ),
                  if (_dueDate != null) ...[
                    const SizedBox(width: 8),
                    IconButton(
                      tooltip: 'Clear due date',
                      onPressed: () => setState(() => _dueDate = null),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: _submit,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: Icon(_isEditing ? Icons.save_rounded : Icons.add_rounded),
                label: Text(_isEditing ? 'Save Changes' : 'Create Task'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
