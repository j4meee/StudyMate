import 'package:material_ui/material_ui.dart';

import '../../model/assignment.dart';
import '../../state/study_mate_state.dart';
import '../theme/app_theme.dart';
import '../widgets/app_button.dart';
import 'assignment_form_screen.dart';

class AssignmentDetailScreen extends StatefulWidget {
  final StudyMateState data;
  final Assignment task;

  const AssignmentDetailScreen({
    super.key,
    required this.data,
    required this.task,
  });

  @override
  State<AssignmentDetailScreen> createState() => _AssignmentDetailScreenState();
}

class _AssignmentDetailScreenState extends State<AssignmentDetailScreen> {
  Future<void> editAssignment() async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => AssignmentFormScreen(
          student: widget.data.student,
          assignmentService: widget.data.assignmentService,
          assignment: widget.task,
          onSaved: widget.data.onChanged,
        ),
      ),
    );
    if (mounted && saved == true) setState(() {});
  }

  Future<void> deleteAssignment() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Delete assignment?'),
        content: Text('"${widget.task.title}" will be permanently deleted.'),
        scrollable: true,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialog, true),
            style: TextButton.styleFrom(foregroundColor: AppTheme.overdueColor),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    widget.data.assignmentService.deleteAssignment(
      student: widget.data.student,
      assignmentId: widget.task.id,
    );
    widget.data.onChanged?.call();
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final task = widget.task;
    final status = widget.data.getStatus(task);
    final date = MaterialLocalizations.of(context).formatFullDate(task.dueDate);
    final priority = task.priority.name;
    final panel = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
      side: const BorderSide(color: AppTheme.dividerColor),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Assignment details')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Material(
            color: AppTheme.cardColor,
            shape: panel,
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                  child: Text(
                    task.title,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                CheckboxListTile(
                  value: task.isCompleted,
                  activeColor: AppTheme.completedColor,
                  controlAffinity: ListTileControlAffinity.leading,
                  title: Text(
                    task.isCompleted ? 'Completed' : 'Mark as completed',
                  ),
                  onChanged: (_) =>
                      setState(() => widget.data.toggleAssignmentStatus(task)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Material(
            color: AppTheme.cardColor,
            shape: panel,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.menu_book_outlined),
                  title: const Text('Subject'),
                  subtitle: Text(task.subject.name),
                ),
                const Divider(height: 1, indent: 56, endIndent: 16),
                ListTile(
                  leading: const Icon(Icons.calendar_today_outlined),
                  title: const Text('Due date'),
                  subtitle: Text(
                    task.isCompleted ? date : '$date ($status)',
                    style: TextStyle(
                      color: status == 'Overdue'
                          ? AppTheme.overdueColor
                          : AppTheme.primaryColor,
                    ),
                  ),
                ),
                const Divider(height: 1, indent: 56, endIndent: 16),
                ListTile(
                  leading: const Icon(Icons.flag_outlined),
                  title: const Text('Priority'),
                  subtitle: Text(
                    priority[0].toUpperCase() + priority.substring(1),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          AppButton(label: 'Edit assignment', onPressed: editAssignment),
          const SizedBox(height: 8),
          AppButton(
            label: 'Delete assignment',
            filled: false,
            destructive: true,
            onPressed: deleteAssignment,
          ),
        ],
      ),
    );
  }
}
