import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/config/api_config.dart';
import '../../../../core/error/api_exception.dart';
import '../../domain/entities/task_entity.dart';
import '../bloc/task_bloc.dart';
import '../bloc/task_event.dart';
import '../bloc/task_state.dart';
import '../widgets/api_settings_dialog.dart';
import '../widgets/task_card.dart';
import '../widgets/task_form_sheet.dart';
import '../widgets/task_summary_header.dart';
import 'task_detail_page.dart';

/// Primary CRUD dashboard displaying Beeceptor-backed tasks with search & filtering.
class TaskListPage extends StatefulWidget {
  const TaskListPage({
    super.key,
    required this.apiConfig,
  });

  final ApiConfig apiConfig;

  @override
  State<TaskListPage> createState() => _TaskListPageState();
}

class _TaskListPageState extends State<TaskListPage> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openCreateSheet() async {
    final result = await TaskFormSheet.show(context);
    if (result != null && mounted) {
      context.read<TaskBloc>().add(TaskCreated(result.toCreateParams()));
    }
  }

  Future<void> _openEditSheet(TaskEntity task) async {
    final result = await TaskFormSheet.show(context, initialTask: task);
    if (result != null && mounted) {
      context.read<TaskBloc>().add(TaskUpdated(result.applyTo(task)));
    }
  }

  Future<bool> _confirmDelete(TaskEntity task) async {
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
    return confirmed ?? false;
  }

  Future<void> _openApiSettings() async {
    await ApiSettingsDialog.show(
      context,
      currentUrl: widget.apiConfig.endpointUrl,
      onSave: (newUrl) {
        context.read<TaskBloc>().add(ApiEndpointUpdated(newUrl));
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocConsumer<TaskBloc, TaskState>(
      listenWhen: (previous, current) =>
          previous.feedback != current.feedback && current.feedback != null,
      listener: (context, state) {
        final feedback = state.feedback;
        if (feedback == null) return;

        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(feedback.message),
              behavior: SnackBarBehavior.floating,
              backgroundColor:
                  feedback.isError ? theme.colorScheme.error : null,
            ),
          );

        context.read<TaskBloc>().add(const TaskFeedbackCleared());
      },
      builder: (context, state) {
        final filtered = state.filteredTasks;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Task Tracker'),
            actions: [
              IconButton(
                tooltip: 'Beeceptor API Settings',
                icon: const Icon(Icons.api_rounded),
                onPressed: _openApiSettings,
              ),
              IconButton(
                tooltip: 'Refresh',
                icon: const Icon(Icons.refresh_rounded),
                onPressed: () =>
                    context.read<TaskBloc>().add(const TasksRefreshed()),
              ),
            ],
            bottom: state.isSubmitting
                ? const PreferredSize(
                    preferredSize: Size.fromHeight(3),
                    child: LinearProgressIndicator(minHeight: 3),
                  )
                : null,
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: state.isSubmitting ? null : _openCreateSheet,
            icon: const Icon(Icons.add_rounded),
            label: const Text('New Task'),
          ),
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 840),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                      child: Column(
                        children: [
                          TaskSummaryHeader(
                            total: state.totalCount,
                            todo: state.todoCount,
                            inProgress: state.inProgressCount,
                            done: state.doneCount,
                            selectedStatus: state.statusFilter,
                            onStatusSelected: (status) {
                              context
                                  .read<TaskBloc>()
                                  .add(TasksStatusFilterChanged(status));
                            },
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _searchController,
                            decoration: InputDecoration(
                              hintText: 'Search by title, description, assignee...',
                              prefixIcon: const Icon(Icons.search_rounded),
                              suffixIcon: state.searchQuery.isNotEmpty
                                  ? IconButton(
                                      tooltip: 'Clear search',
                                      icon: const Icon(Icons.close_rounded),
                                      onPressed: () {
                                        _searchController.clear();
                                        context
                                            .read<TaskBloc>()
                                            .add(const TasksSearchChanged(''));
                                      },
                                    )
                                  : null,
                            ),
                            onChanged: (value) {
                              context
                                  .read<TaskBloc>()
                                  .add(TasksSearchChanged(value));
                            },
                          ),
                          const SizedBox(height: 10),
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                ...TaskPriority.values.map((priority) {
                                  final selected =
                                      state.priorityFilter == priority;
                                  return Padding(
                                    padding: const EdgeInsets.only(right: 8),
                                    child: FilterChip(
                                      label: Text('${priority.label} Priority'),
                                      selected: selected,
                                      onSelected: (_) {
                                        context.read<TaskBloc>().add(
                                              TasksPriorityFilterChanged(
                                                selected ? null : priority,
                                              ),
                                            );
                                      },
                                    ),
                                  );
                                }),
                                if (state.hasActiveFilters)
                                  ActionChip(
                                    avatar: const Icon(
                                      Icons.filter_alt_off_rounded,
                                      size: 16,
                                    ),
                                    label: const Text('Clear Filters'),
                                    onPressed: () {
                                      _searchController.clear();
                                      context
                                          .read<TaskBloc>()
                                          .add(const TasksFiltersCleared());
                                    },
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: _buildBody(context, state, filtered),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildBody(
    BuildContext context,
    TaskState state,
    List<TaskEntity> filtered,
  ) {
    if (state.status == TaskListStatus.initial ||
        state.status == TaskListStatus.loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.status == TaskListStatus.failure) {
      return _ErrorStateView(
        message: state.errorMessage ?? 'Unable to load tasks.',
        isConfigIssue: state.errorType == ApiErrorType.endpointNotConfigured,
        onRetry: () => context.read<TaskBloc>().add(const TasksFetched()),
        onConfigureApi: _openApiSettings,
      );
    }

    if (filtered.isEmpty) {
      return RefreshIndicator(
        onRefresh: () async {
          context.read<TaskBloc>().add(const TasksRefreshed());
        },
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(32),
          children: [
            const SizedBox(height: 48),
            Icon(
              state.hasActiveFilters
                  ? Icons.search_off_rounded
                  : Icons.task_alt_rounded,
              size: 64,
              color: Theme.of(context).colorScheme.outline,
            ),
            const SizedBox(height: 16),
            Text(
              state.hasActiveFilters
                  ? 'No matching tasks'
                  : 'No tasks yet',
              textAlign: TextAlign.center,
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              state.hasActiveFilters
                  ? 'Try adjusting your search query or filters.'
                  : 'Tap "New Task" to create your first record on Beeceptor CRUD API.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        final bloc = context.read<TaskBloc>();
        bloc.add(const TasksRefreshed());
        await bloc.stream.first;
      },
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
        itemCount: filtered.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final task = filtered[index];
          return Dismissible(
            key: ValueKey('task_${task.id}'),
            direction: DismissDirection.endToStart,
            background: Container(
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 20),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.errorContainer,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                Icons.delete_outline_rounded,
                color: Theme.of(context).colorScheme.onErrorContainer,
              ),
            ),
            confirmDismiss: (_) => _confirmDelete(task),
            onDismissed: (_) {
              context.read<TaskBloc>().add(TaskDeleted(task.id));
            },
            child: TaskCard(
              task: task,
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => BlocProvider.value(
                      value: context.read<TaskBloc>(),
                      child: TaskDetailPage(taskId: task.id),
                    ),
                  ),
                );
              },
              onStatusCycle: () {
                context.read<TaskBloc>().add(
                      TaskStatusChanged(
                        taskId: task.id,
                        newStatus: task.status.next,
                      ),
                    );
              },
              onEdit: () => _openEditSheet(task),
              onDelete: () async {
                final confirmed = await _confirmDelete(task);
                if (confirmed && context.mounted) {
                  context.read<TaskBloc>().add(TaskDeleted(task.id));
                }
              },
            ),
          );
        },
      ),
    );
  }
}

class _ErrorStateView extends StatelessWidget {
  const _ErrorStateView({
    required this.message,
    required this.isConfigIssue,
    required this.onRetry,
    required this.onConfigureApi,
  });

  final String message;
  final bool isConfigIssue;
  final VoidCallback onRetry;
  final VoidCallback onConfigureApi;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isConfigIssue
                      ? Icons.settings_ethernet_rounded
                      : Icons.cloud_off_rounded,
                  size: 56,
                  color: isConfigIssue
                      ? theme.colorScheme.primary
                      : theme.colorScheme.error,
                ),
                const SizedBox(height: 16),
                Text(
                  isConfigIssue
                      ? 'Configure Beeceptor CRUD API'
                      : 'Something went wrong',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 20),
                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    FilledButton.icon(
                      onPressed: isConfigIssue ? onConfigureApi : onRetry,
                      icon: Icon(
                        isConfigIssue
                            ? Icons.api_rounded
                            : Icons.refresh_rounded,
                      ),
                      label: Text(
                        isConfigIssue ? 'Configure API URL' : 'Retry',
                      ),
                    ),
                    if (isConfigIssue)
                      OutlinedButton.icon(
                        onPressed: onRetry,
                        icon: const Icon(Icons.refresh_rounded),
                        label: const Text('Retry'),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
