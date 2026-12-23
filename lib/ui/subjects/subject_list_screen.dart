import 'package:material_ui/material_ui.dart';

import '../../model/student.dart';
import '../../model/subject.dart';
import '../../service/subject_service.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_placeholder.dart';
import '../widgets/subject_chip.dart';
import 'subject_form_screen.dart';

/// Displays all academic subjects with per-subject progress bars and actions
/// to add, rename, or delete subjects.
class SubjectListScreen extends StatefulWidget {
  final Student student;
  final SubjectService subjectService;
  final VoidCallback? onDataChanged;
  final Widget? bottomNavigationBar;

  SubjectListScreen({
    super.key,
    required this.student,
    SubjectService? subjectService,
    this.onDataChanged,
    this.bottomNavigationBar,
  }) : subjectService = subjectService ?? SubjectService();

  @override
  State<SubjectListScreen> createState() => _SubjectListScreenState();
}

class _SubjectListScreenState extends State<SubjectListScreen> {
  int _totalForSubject(String subjectId) {
    return widget.student.assignments
        .where((a) => a.subject.id == subjectId)
        .length;
  }

  int _completedForSubject(String subjectId) {
    return widget.student.assignments
        .where((a) => a.subject.id == subjectId && a.isCompleted)
        .length;
  }

  Future<void> _openAddSubject() async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => SubjectFormScreen(
          student: widget.student,
          subjectService: widget.subjectService,
          onSaved: widget.onDataChanged,
        ),
      ),
    );
    if (saved == true && mounted) {
      setState(() {});
    }
  }

  Future<void> _openRenameSubject(Subject subject) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => SubjectFormScreen(
          student: widget.student,
          subjectService: widget.subjectService,
          subject: subject,
          onSaved: widget.onDataChanged,
        ),
      ),
    );
    if (saved == true && mounted) {
      setState(() {});
    }
  }

  Future<void> _openSubjectActions(Subject subject) async {
    final action = await showModalBottomSheet<_SubjectAction>(
      context: context,
      backgroundColor: AppTheme.cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                  child: Text(
                    subject.name,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                      color: AppTheme.primaryText,
                    ),
                  ),
                ),
                const Divider(height: 1, color: AppTheme.dividerColor),
                ListTile(
                  leading: const Icon(
                    Icons.edit_outlined,
                    color: AppTheme.primaryText,
                  ),
                  title: const Text(
                    'Rename subject',
                    style: TextStyle(color: AppTheme.primaryText),
                  ),
                  onTap: () =>
                      Navigator.of(sheetContext).pop(_SubjectAction.rename),
                ),
                ListTile(
                  leading: const Icon(
                    Icons.delete_outline,
                    color: AppTheme.overdueColor,
                  ),
                  title: const Text(
                    'Delete subject',
                    style: TextStyle(color: AppTheme.overdueColor),
                  ),
                  onTap: () =>
                      Navigator.of(sheetContext).pop(_SubjectAction.delete),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (!mounted || action == null) return;

    switch (action) {
      case _SubjectAction.rename:
        await _openRenameSubject(subject);
      case _SubjectAction.delete:
        await _confirmAndDeleteSubject(subject);
    }
  }

  Future<void> _confirmAndDeleteSubject(Subject subject) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppTheme.cardColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          title: const Text(
            'Delete subject?',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w400,
              color: AppTheme.primaryText,
            ),
          ),
          content: Text(
            '“${subject.name}” will be permanently deleted.',
            style: const TextStyle(fontSize: 14, color: AppTheme.secondaryText),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              style: TextButton.styleFrom(
                foregroundColor: AppTheme.primaryColor,
              ),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: TextButton.styleFrom(
                foregroundColor: AppTheme.overdueColor,
              ),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    try {
      widget.subjectService.deleteSubject(
        student: widget.student,
        subjectId: subject.id,
      );
      widget.onDataChanged?.call();
      setState(() {});
    } on StateError {
      final count = _totalForSubject(subject.id);
      final countText = count == 1 ? '1 assignment' : '$count assignments';
      await showDialog<void>(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            backgroundColor: AppTheme.cardColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(28),
            ),
            title: const Text(
              'Cannot delete subject',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w400,
                color: AppTheme.primaryText,
              ),
            ),
            content: Text(
              '“${subject.name}” is still used by $countText. '
              'Reassign or delete those assignments before deleting this subject.',
              style: const TextStyle(
                fontSize: 14,
                color: AppTheme.secondaryText,
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                style: TextButton.styleFrom(
                  foregroundColor: AppTheme.primaryColor,
                ),
                child: const Text('OK'),
              ),
            ],
          );
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final subjects = widget.student.subjects;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppTheme.cardColor,
        foregroundColor: AppTheme.primaryText,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text(
          'Subjects',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w500,
            color: AppTheme.primaryText,
          ),
        ),
      ),
      body: subjects.isEmpty
          ? const EmptyPlaceholder(
              title: 'No subjects yet',
              message: 'Tap + to add your first subject.',
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
              itemCount: subjects.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final subject = subjects[index];
                final total = _totalForSubject(subject.id);
                final completed = _completedForSubject(subject.id);
                final progress = total == 0 ? 0.0 : completed / total;

                return _SubjectCard(
                  subject: subject,
                  completedCount: completed,
                  totalCount: total,
                  progress: progress,
                  onTap: () => _openSubjectActions(subject),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openAddSubject,
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        tooltip: 'Add subject',
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: const Icon(Icons.add),
      ),
      bottomNavigationBar: widget.bottomNavigationBar,
    );
  }
}

enum _SubjectAction { rename, delete }

class _SubjectCard extends StatelessWidget {
  final Subject subject;
  final int completedCount;
  final int totalCount;
  final double progress;
  final VoidCallback onTap;

  const _SubjectCard({
    required this.subject,
    required this.completedCount,
    required this.totalCount,
    required this.progress,
    required this.onTap,
  });

  String get _progressSubtitle {
    if (totalCount == 0) {
      return 'No assignments yet';
    }
    final noun = totalCount == 1 ? 'assignment' : 'assignments';
    return '$completedCount of $totalCount $noun completed';
  }

  @override
  Widget build(BuildContext context) {
    final style = SubjectVisualStyle.forName(subject.name);

    return Material(
      color: AppTheme.cardColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppTheme.dividerColor),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 12, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(style.icon, size: 24, color: style.color),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          subject.name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: AppTheme.primaryText,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _progressSubtitle,
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppTheme.secondaryText,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right,
                    size: 24,
                    color: AppTheme.secondaryText,
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Padding(
                padding: const EdgeInsets.only(left: 40, right: 4),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(2),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 4,
                    backgroundColor: AppTheme.dividerColor,
                    valueColor: AlwaysStoppedAnimation<Color>(style.color),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
