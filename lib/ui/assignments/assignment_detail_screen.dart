import 'package:material_ui/material_ui.dart';

import '../../model/assignment.dart';
import '../../storage/local_storage.dart';
import '../../state/study_mate_state.dart';
import '../theme/app_theme.dart';
import '../widgets/app_button.dart';
import '../widgets/confirmation_dialog.dart';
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
  bool _isSaving = false;

  Assignment get _currentTask =>
      widget.data.findAssignmentById(widget.task.id) ?? widget.task;

  void _showSaveError() {
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      const SnackBar(
        content: Text('Could not save changes. Please try again.'),
      ),
    );
  }

  Future<void> toggleStatus() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);
    try {
      await widget.data.toggleAssignmentStatus(_currentTask);
      if (mounted) setState(() => _isSaving = false);
    } on StorageException {
      if (!mounted) return;
      setState(() => _isSaving = false);
      _showSaveError();
    }
  }

  Future<void> editAssignment() async {
    if (_isSaving) return;
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) =>
            AssignmentFormScreen(data: widget.data, assignment: _currentTask),
      ),
    );
    if (mounted && saved == true) setState(() {});
  }

  Future<void> deleteAssignment() async {
    if (_isSaving) return;
    final task = _currentTask;
    final confirmed = await showConfirmationDialog(
      context: context,
      title: 'Delete assignment?',
      message: '"${task.title}" will be permanently deleted.',
    );
    if (!mounted || !confirmed) return;

    setState(() => _isSaving = true);
    try {
      await widget.data.deleteAssignment(task.id);
      if (!mounted) return;
      Navigator.pop(context);
    } on StorageException {
      if (!mounted) return;
      setState(() => _isSaving = false);
      _showSaveError();
    }
  }

  @override
  Widget build(BuildContext context) {
    final task = _currentTask;
    final status = widget.data.getStatus(task);
    final date = MaterialLocalizations.of(context).formatFullDate(task.dueDate);
    final priority = task.priority.name;
    final panel = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
      side: const BorderSide(color: AppTheme.dividerColor),
    );

    return PopScope(
      canPop: !_isSaving,
      child: Scaffold(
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
                    onChanged: _isSaving ? null : (_) => toggleStatus(),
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
            AppButton(
              label: 'Edit assignment',
              onPressed: _isSaving ? null : editAssignment,
            ),
            const SizedBox(height: 8),
            AppButton(
              label: 'Delete assignment',
              filled: false,
              destructive: true,
              onPressed: _isSaving ? null : deleteAssignment,
            ),
          ],
        ),
      ),
    );
  }
}
