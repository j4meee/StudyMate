import 'package:material_ui/material_ui.dart';

import '../../state/study_mate_state.dart';
import '../widgets/assignment_tile.dart';
import '../../model/assignment.dart';

class DashboardScreen extends StatelessWidget {
  final StudyMateState data;
  final ValueChanged<Assignment> onToggle;

  const DashboardScreen({
    super.key,
    required this.data,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final progress = data.progress;
    final assignments = data.assignments;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Total assignments: ${progress.total}'),
        Text('Completed: ${progress.completed}'),
        Text('Pending: ${progress.pending}'),
        Text('Progress: ${progress.percentage}%'),

        const SizedBox(height: 24),
        const Text('My Assignments'),
        for (final task in assignments)
          AssignmentTile(
            task: task,
            status: data.getStatus(task),
            onToggle: () {
              onToggle(task);
            },
          ),
      ],
    );
  }
}
