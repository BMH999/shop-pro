import 'package:material_ui/material_ui.dart';

import '../../domain/entities/task_entity.dart';

/// Compact KPI strip showing task counts by status and acting as quick filters.
class TaskSummaryHeader extends StatelessWidget {
  const TaskSummaryHeader({
    super.key,
    required this.total,
    required this.todo,
    required this.inProgress,
    required this.done,
    required this.selectedStatus,
    required this.onStatusSelected,
  });

  final int total;
  final int todo;
  final int inProgress;
  final int done;
  final TaskStatus? selectedStatus;
  final ValueChanged<TaskStatus?> onStatusSelected;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _SummaryTile(
            label: 'Total',
            count: total,
            accentColor: Theme.of(context).colorScheme.primary,
            isSelected: selectedStatus == null,
            onTap: () => onStatusSelected(null),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _SummaryTile(
            label: 'To Do',
            count: todo,
            accentColor: const Color(0xFF1D4ED8),
            isSelected: selectedStatus == TaskStatus.todo,
            onTap: () => onStatusSelected(
              selectedStatus == TaskStatus.todo ? null : TaskStatus.todo,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _SummaryTile(
            label: 'Active',
            count: inProgress,
            accentColor: const Color(0xFFB45309),
            isSelected: selectedStatus == TaskStatus.inProgress,
            onTap: () => onStatusSelected(
              selectedStatus == TaskStatus.inProgress
                  ? null
                  : TaskStatus.inProgress,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _SummaryTile(
            label: 'Done',
            count: done,
            accentColor: const Color(0xFF15803D),
            isSelected: selectedStatus == TaskStatus.done,
            onTap: () => onStatusSelected(
              selectedStatus == TaskStatus.done ? null : TaskStatus.done,
            ),
          ),
        ),
      ],
    );
  }
}

class _SummaryTile extends StatelessWidget {
  const _SummaryTile({
    required this.label,
    required this.count,
    required this.accentColor,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final int count;
  final Color accentColor;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
        decoration: BoxDecoration(
          color: isSelected
              ? accentColor.withValues(alpha: 0.12)
              : theme.cardTheme.color ?? theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected
                ? accentColor
                : theme.colorScheme.outlineVariant.withValues(alpha: 0.6),
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Column(
          children: [
            Text(
              '$count',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
                color: accentColor,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
