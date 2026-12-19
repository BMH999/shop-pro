import 'package:material_ui/material_ui.dart';

import '../../domain/entities/task_entity.dart';

/// Semantic status chip with optional tap callback for quick status cycling.
class TaskStatusBadge extends StatelessWidget {
  const TaskStatusBadge({
    super.key,
    required this.status,
    this.onTap,
  });

  final TaskStatus status;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final (bg, fg, icon) = switch (status) {
      TaskStatus.todo => (
          const Color(0xFFEFF6FF),
          const Color(0xFF1D4ED8),
          Icons.radio_button_unchecked_rounded,
        ),
      TaskStatus.inProgress => (
          const Color(0xFFFEF3C7),
          const Color(0xFFB45309),
          Icons.timelapse_rounded,
        ),
      TaskStatus.done => (
          const Color(0xFFDCFCE7),
          const Color(0xFF15803D),
          Icons.check_circle_rounded,
        ),
    };

    final child = Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: fg),
          const SizedBox(width: 5),
          Text(
            status.label,
            style: TextStyle(
              color: fg,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );

    if (onTap == null) return child;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: child,
    );
  }
}

/// Semantic priority indicator pill.
class TaskPriorityBadge extends StatelessWidget {
  const TaskPriorityBadge({
    super.key,
    required this.priority,
  });

  final TaskPriority priority;

  @override
  Widget build(BuildContext context) {
    final (bg, fg, icon) = switch (priority) {
      TaskPriority.low => (
          const Color(0xFFF1F5F9),
          const Color(0xFF475569),
          Icons.arrow_downward_rounded,
        ),
      TaskPriority.medium => (
          const Color(0xFFFEF9C3),
          const Color(0xFFA16207),
          Icons.remove_rounded,
        ),
      TaskPriority.high => (
          const Color(0xFFFEE2E2),
          const Color(0xFFB91C1C),
          Icons.priority_high_rounded,
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: fg),
          const SizedBox(width: 3),
          Text(
            priority.label,
            style: TextStyle(
              color: fg,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
