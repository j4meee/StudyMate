import 'package:material_ui/material_ui.dart';

import '../../model/assignment.dart';
import '../theme/app_theme.dart';

class AssignmentTile extends StatelessWidget {
  final Assignment task;
  final String status;
  final VoidCallback onToggle;

  const AssignmentTile({
    super.key,
    required this.task,
    required this.status,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final dueDate = MaterialLocalizations.of(context)
        .formatMediumDate(task.dueDate);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.only(left: 4, right: 16, top: 12, bottom: 12),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.dividerColor),
      ),
      child: Row(
        children: [
          Checkbox(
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
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.primaryText,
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
    );
  }
}
