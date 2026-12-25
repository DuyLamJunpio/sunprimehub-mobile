import '../../core/flutter_ui.dart';

import '../../core/theme/sun_theme.dart';
import '../../core/widgets/sun_content.dart';
import '../../data/hub_repository.dart';

class TaskRow extends StatelessWidget {
  const TaskRow(
      {super.key, required this.task, required this.now, required this.onTap});
  final TaskItem task;
  final DateTime now;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final done = task.status == TaskStatus.hoanThanh;
    final due = task.dueAt;
    final overdue = !done && due != null && due.isBefore(now);
    final secondary = due == null || DateUtils.isSameDay(due, now)
        ? null
        : formatShort(due).split(' ').first;
    return SunListRow(
      onTap: onTap,
      title: task.title,
      minHeight: 68,
      titleDecoration: done ? TextDecoration.lineThrough : null,
      subtitle: task.customerName,
      leading: Container(
        width: 21,
        height: 21,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: done ? SunColors.success : null,
          border: Border.all(
              color: done ? SunColors.success : const Color(0xFFB4C1D3),
              width: 1.5),
        ),
        child: done
            ? const Icon(Icons.check, color: Colors.white, size: 14)
            : null,
      ),
      trailing: due == null
          ? const SizedBox.shrink()
          : Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text(formatTime(due),
                  style: TextStyle(
                      color: overdue ? SunColors.danger : SunColors.inkMuted,
                      fontSize: 12,
                      fontWeight: FontWeight.w600)),
              if (secondary != null)
                Text(secondary, style: Theme.of(context).textTheme.bodySmall),
            ]),
    );
  }
}
