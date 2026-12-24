import 'package:material_ui/material_ui.dart';

import '../../model/assignment.dart';
import '../theme/app_theme.dart';

class AssignmentTile extends StatelessWidget {
  final Assignment task;
  final String status;
  final VoidCallback onToggle;
  final VoidCallback onOpen;

  const AssignmentTile({
    super.key,
    required this.task,
    required this.status,
    required this.onToggle,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final tomorrow = DateTime(today.year, today.month, today.day + 1);
    final dueToday = DateUtils.isSameDay(task.dueDate, today);
    final dueDate = dueToday
        ? 'Today'
        : DateUtils.isSameDay(task.dueDate, tomorrow)
        ? 'Tomorrow'
        : MaterialLocalizations.of(context).formatMediumDate(task.dueDate);

    return Card(
      color: AppTheme.cardColor,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppTheme.dividerColor),
      ),
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.only(
            left: 4,
            right: 16,
            top: 12,
            bottom: 12,
          ),
          child: Row(
            children: [
              Checkbox(
                semanticLabel: task.title,
                value: task.isCompleted,
                activeColor: AppTheme.completedColor,
                onChanged: (value) {
                  onToggle();
                },
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: task.isCompleted
                            ? AppTheme.secondaryText
                            : AppTheme.primaryText,
                        decoration: task.isCompleted
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            task.subject.name,
                            style: const TextStyle(
                              fontSize: 14,
                              color: AppTheme.secondaryText,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          dueDate,
                          style: TextStyle(
                            fontSize: 14,
                            color: status == 'Overdue'
                                ? AppTheme.overdueColor
                                : dueToday && !task.isCompleted
                                ? AppTheme.primaryColor
                                : AppTheme.secondaryText,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
