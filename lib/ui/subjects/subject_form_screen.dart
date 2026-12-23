import 'package:material_ui/material_ui.dart';

import '../../model/student.dart';
import '../../model/subject.dart';
import '../../service/subject_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_button.dart';

/// Form screen for adding a new academic subject or renaming an existing one.
class SubjectFormScreen extends StatefulWidget {
  final Student student;
  final SubjectService subjectService;
  final Subject? subject;
  final VoidCallback? onSaved;

  SubjectFormScreen({
    super.key,
    required this.student,
    SubjectService? subjectService,
    this.subject,
    this.onSaved,
  }) : subjectService = subjectService ?? SubjectService();

  bool get isEditing => subject != null;

  @override
  State<SubjectFormScreen> createState() => _SubjectFormScreenState();
}

class _SubjectFormScreenState extends State<SubjectFormScreen> {
  static const Color _inputBorder = Color(0xFF989BA8);

  late final TextEditingController _nameController;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.subject?.name ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  String _nextSubjectId() {
    var maxNumber = 0;
    for (final existing in widget.student.subjects) {
      if (existing.id.startsWith('S')) {
        final parsed = int.tryParse(existing.id.substring(1));
        if (parsed != null && parsed > maxNumber) {
          maxNumber = parsed;
        }
      }
    }
    return 'S${maxNumber + 1}';
  }

  void _save() {
    final trimmedName = _nameController.text.trim();
    if (trimmedName.isEmpty) {
      setState(() => _errorMessage = 'Enter a subject name.');
      return;
    }

    try {
      if (widget.isEditing) {
        widget.subjectService.renameSubject(
          student: widget.student,
          subjectId: widget.subject!.id,
          newName: trimmedName,
        );
      } else {
        widget.subjectService.addSubject(
          student: widget.student,
          id: _nextSubjectId(),
          name: trimmedName,
        );
      }

      widget.onSaved?.call();
      Navigator.of(context).pop(true);
    } on ArgumentError {
      setState(() => _errorMessage = 'Enter a subject name.');
    } on StateError catch (error) {
      setState(() {
        final message = error.message.toLowerCase();
        if (message.contains('already exists')) {
          _errorMessage = 'A subject with this name already exists.';
        } else {
          _errorMessage = error.message;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasError = _errorMessage != null;
    final screenTitle = widget.isEditing ? 'Rename subject' : 'Add subject';
    final actionLabel = widget.isEditing ? 'Save changes' : 'Add subject';

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppTheme.cardColor,
        foregroundColor: AppTheme.primaryText,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleSpacing: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Back',
          onPressed: () => Navigator.of(context).pop(false),
        ),
        title: Text(
          screenTitle,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w500,
            color: AppTheme.primaryText,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.cardColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.dividerColor),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Subject name',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: hasError
                          ? AppTheme.overdueColor
                          : AppTheme.primaryText,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _nameController,
                    textInputAction: TextInputAction.done,
                    onChanged: (_) {
                      if (_errorMessage != null) {
                        setState(() => _errorMessage = null);
                      }
                    },
                    onSubmitted: (_) => _save(),
                    style: const TextStyle(
                      fontSize: 16,
                      color: AppTheme.primaryText,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Enter subject name',
                      hintStyle: const TextStyle(
                        fontSize: 16,
                        color: AppTheme.secondaryText,
                      ),
                      filled: true,
                      fillColor: AppTheme.cardColor,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 15,
                        vertical: 16,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(
                          color: hasError
                              ? AppTheme.overdueColor
                              : _inputBorder,
                          width: hasError ? 2 : 1,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(
                          color: hasError
                              ? AppTheme.overdueColor
                              : AppTheme.primaryColor,
                          width: 2,
                        ),
                      ),
                    ),
                  ),
                  if (hasError) ...[
                    const SizedBox(height: 8),
                    Text(
                      _errorMessage!,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppTheme.overdueColor,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 24),
            AppButton(label: actionLabel, onPressed: _save),
            const SizedBox(height: 12),
            Center(
              child: AppButton(
                label: 'Cancel',
                filled: false,
                onPressed: () => Navigator.of(context).pop(false),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
