import 'package:material_ui/material_ui.dart';

import '../../state/study_mate_state.dart';
import '../widgets/assignment_tile.dart';
import '../../model/assignment.dart';
import '../theme/app_theme.dart';

class DashboardScreen extends StatelessWidget {
  final StudyMateState data;
  final ValueChanged<Assignment> onToggle;
  final ValueChanged<Assignment> onOpen;
  final VoidCallback onViewAll;

  const DashboardScreen({
    super.key,
    required this.data,
    required this.onToggle,
    required this.onOpen,
    required this.onViewAll,
  });

  @override
  Widget build(BuildContext context) {
    final progress = data.progress;
    if (progress.total == 0) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('No assignments yet', style: AppTheme.heading),
            TextButton(
              onPressed: onViewAll,
              child: const Text('Open assignments'),
            ),
          ],
        ),
      );
    }

    final overdue = data.overdueAssignments;
    final upcoming = data.upcomingAssignments;
    final viewAll = TextButton(
      onPressed: onViewAll,
      child: const Text('View all'),
    );

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.progressColor,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${progress.completed} of ${progress.total} assignments completed',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.primaryText,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${progress.percentage.toStringAsFixed(0)}%',
                    style: const TextStyle(
                      fontFamily: 'Nunito',
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              LinearProgressIndicator(
                value: progress.percentage / 100,
                minHeight: 6,
                backgroundColor: const Color(0xFFCFD6F4),
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),
        if (progress.pending == 0)
          const Center(
            child: Text(
              'All assignments completed',
              style: TextStyle(color: AppTheme.completedColor, fontSize: 16),
            ),
          ),
        if (overdue.isNotEmpty) ...[
          Text(
            'Overdue',
            style: AppTheme.heading.copyWith(color: AppTheme.overdueColor),
          ),
          const SizedBox(height: 8),
          for (final task in overdue)
            AssignmentTile(
              task: task,
              status: data.getStatus(task),
              onOpen: () => onOpen(task),
              onToggle: () => onToggle(task),
            ),
          const SizedBox(height: 16),
        ],

        if (upcoming.isNotEmpty) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Upcoming',
                style: AppTheme.heading.copyWith(color: AppTheme.primaryColor),
              ),
              viewAll,
            ],
          ),
          for (final task in upcoming)
            AssignmentTile(
              task: task,
              status: data.getStatus(task),
              onOpen: () => onOpen(task),
              onToggle: () => onToggle(task),
            ),
        ] else
          Center(child: viewAll),
      ],
    );
  }
}
