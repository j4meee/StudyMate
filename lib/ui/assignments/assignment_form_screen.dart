import 'package:material_ui/material_ui.dart';

import '../../model/assignment.dart';
import '../../model/priority.dart';
import '../../model/subject.dart';
import '../../state/study_mate_state.dart';
import '../../storage/local_storage.dart';
import '../theme/app_theme.dart';
import '../widgets/app_button.dart';

/// Form screen for creating a new assignment or editing an existing one.
class AssignmentFormScreen extends StatefulWidget {
  final StudyMateState data;
  final Assignment? assignment;
  final Subject? initialSubject;

  const AssignmentFormScreen({
    super.key,
    required this.data,
    this.assignment,
    this.initialSubject,
  });

  bool get isEditing => assignment != null;

  @override
  State<AssignmentFormScreen> createState() => _AssignmentFormScreenState();
}

class _AssignmentFormScreenState extends State<AssignmentFormScreen> {
  static const Color _inputBorder = Color(0xFF989BA8);
  static const List<String> _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  late final TextEditingController _titleController;
  String? _selectedSubjectId;
  DateTime? _selectedDueDate;
  late Priority _selectedPriority;

  String? _titleError;
  String? _subjectError;
  String? _dueDateError;
  String? _generalError;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final existing = widget.assignment;
    _titleController = TextEditingController(text: existing?.title ?? '');
    _selectedDueDate = existing?.dueDate;
    _selectedPriority = existing?.priority ?? Priority.medium;

    final candidateSubjectId =
        existing?.subject.id ?? widget.initialSubject?.id;
    if (candidateSubjectId != null &&
        widget.data.subjects.any((s) => s.id == candidateSubjectId)) {
      _selectedSubjectId = candidateSubjectId;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime date) {
    return '${_months[date.month - 1]} ${date.day}, ${date.year}';
  }

  String _priorityLabel(Priority priority) {
    switch (priority) {
      case Priority.low:
        return 'Low';
      case Priority.medium:
        return 'Medium';
      case Priority.high:
        return 'High';
    }
  }

  Future<void> _pickDueDate() async {
    final now = DateTime.now();
    final initialDate =
        _selectedDueDate ?? DateTime(now.year, now.month, now.day);

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      helpText: 'Select due date',
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppTheme.primaryColor,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: AppTheme.primaryText,
            ),
            datePickerTheme: DatePickerThemeData(
              backgroundColor: Colors.white,
              surfaceTintColor: Colors.transparent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              headerForegroundColor: AppTheme.primaryText,
              headerHelpStyle: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppTheme.secondaryText,
              ),
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: AppTheme.primaryColor,
              ),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked == null || !mounted) return;
    setState(() {
      _selectedDueDate = DateTime(picked.year, picked.month, picked.day);
      _dueDateError = null;
    });
  }

  Future<void> _save() async {
    if (_isSaving) return;

    final trimmedTitle = _titleController.text.trim();
    final titleError = trimmedTitle.isEmpty
        ? 'Enter an assignment title.'
        : null;
    final subjectError = _selectedSubjectId == null
        ? (widget.data.subjects.isEmpty
              ? 'Add a subject in the Subjects tab first.'
              : 'Select a subject.')
        : null;
    final dueDateError = _selectedDueDate == null ? 'Select a due date.' : null;

    if (titleError != null || subjectError != null || dueDateError != null) {
      setState(() {
        _titleError = titleError;
        _subjectError = subjectError;
        _dueDateError = dueDateError;
        _generalError = null;
      });
      return;
    }

    setState(() {
      _isSaving = true;
      _generalError = null;
    });

    try {
      final subject = widget.data.student.subjectById(_selectedSubjectId!);
      final dueDate = DateTime(
        _selectedDueDate!.year,
        _selectedDueDate!.month,
        _selectedDueDate!.day,
      );

      if (widget.isEditing) {
        await widget.data.editAssignment(
          assignmentId: widget.assignment!.id,
          title: trimmedTitle,
          dueDate: dueDate,
          subject: subject,
          priority: _selectedPriority,
        );
      } else {
        await widget.data.createAssignment(
          title: trimmedTitle,
          dueDate: dueDate,
          subject: subject,
          priority: _selectedPriority,
        );
      }

      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on ArgumentError catch (error) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _titleError = error.message?.toString() ?? 'Enter an assignment title.';
      });
    } on StateError catch (error) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _generalError = error.message;
      });
    } on StorageException {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _generalError = 'Could not save changes. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final subjects = widget.data.subjects;
    final screenTitle = widget.isEditing ? 'Edit assignment' : 'Add assignment';
    final primaryLabel = widget.isEditing ? 'Save changes' : 'Add assignment';

    return PopScope(
      canPop: !_isSaving,
      child: Scaffold(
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
            onPressed: _isSaving
                ? null
                : () => Navigator.of(context).pop(false),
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
                    _FieldLabel(
                      label: 'Assignment title',
                      hasError: _titleError != null,
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _titleController,
                      enabled: !_isSaving,
                      textInputAction: TextInputAction.next,
                      onChanged: (_) {
                        if (_titleError != null || _generalError != null) {
                          setState(() {
                            _titleError = null;
                            _generalError = null;
                          });
                        }
                      },
                      style: const TextStyle(
                        fontSize: 16,
                        color: AppTheme.primaryText,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Enter assignment title',
                        hintStyle: const TextStyle(
                          fontSize: 16,
                          color: AppTheme.secondaryText,
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 15,
                          vertical: 16,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(
                            color: _titleError != null
                                ? AppTheme.overdueColor
                                : _inputBorder,
                            width: _titleError != null ? 2 : 1,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(
                            color: _titleError != null
                                ? AppTheme.overdueColor
                                : AppTheme.primaryColor,
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                    if (_titleError != null) _FieldError(message: _titleError!),

                    const SizedBox(height: 16),
                    _FieldLabel(
                      label: 'Subject',
                      hasError: _subjectError != null,
                    ),
                    const SizedBox(height: 8),
                    _OutlinedFieldBox(
                      hasError: _subjectError != null,
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _selectedSubjectId,
                          isExpanded: true,
                          icon: const Icon(
                            Icons.arrow_drop_down,
                            color: AppTheme.secondaryText,
                          ),
                          dropdownColor: Colors.white,
                          hint: Text(
                            subjects.isEmpty
                                ? 'Add a subject first'
                                : 'Select subject',
                            style: const TextStyle(
                              fontSize: 16,
                              color: AppTheme.secondaryText,
                            ),
                          ),
                          style: const TextStyle(
                            fontSize: 16,
                            color: AppTheme.primaryText,
                          ),
                          items: subjects
                              .map(
                                (subject) => DropdownMenuItem<String>(
                                  value: subject.id,
                                  child: Text(subject.name),
                                ),
                              )
                              .toList(),
                          onChanged: (_isSaving || subjects.isEmpty)
                              ? null
                              : (value) {
                                  setState(() {
                                    _selectedSubjectId = value;
                                    _subjectError = null;
                                    _generalError = null;
                                  });
                                },
                        ),
                      ),
                    ),
                    if (_subjectError != null)
                      _FieldError(message: _subjectError!),

                    const SizedBox(height: 16),
                    _FieldLabel(
                      label: 'Due date',
                      hasError: _dueDateError != null,
                    ),
                    const SizedBox(height: 8),
                    InkWell(
                      onTap: _isSaving ? null : _pickDueDate,
                      borderRadius: BorderRadius.circular(8),
                      child: _OutlinedFieldBox(
                        hasError: _dueDateError != null,
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                _selectedDueDate != null
                                    ? _formatDate(_selectedDueDate!)
                                    : 'Select date',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: _selectedDueDate != null
                                      ? AppTheme.primaryText
                                      : AppTheme.secondaryText,
                                ),
                              ),
                            ),
                            const Icon(
                              Icons.calendar_today_outlined,
                              size: 22,
                              color: AppTheme.secondaryText,
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (_dueDateError != null)
                      _FieldError(message: _dueDateError!),

                    const SizedBox(height: 16),
                    const _FieldLabel(label: 'Priority', hasError: false),
                    const SizedBox(height: 8),
                    _OutlinedFieldBox(
                      hasError: false,
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<Priority>(
                          value: _selectedPriority,
                          isExpanded: true,
                          icon: const Icon(
                            Icons.arrow_drop_down,
                            color: AppTheme.secondaryText,
                          ),
                          dropdownColor: Colors.white,
                          style: const TextStyle(
                            fontSize: 16,
                            color: AppTheme.primaryText,
                          ),
                          items: Priority.values
                              .map(
                                (priority) => DropdownMenuItem<Priority>(
                                  value: priority,
                                  child: Text(_priorityLabel(priority)),
                                ),
                              )
                              .toList(),
                          onChanged: _isSaving
                              ? null
                              : (value) {
                                  if (value != null) {
                                    setState(() {
                                      _selectedPriority = value;
                                      _generalError = null;
                                    });
                                  }
                                },
                        ),
                      ),
                    ),

                    if (_generalError != null) ...[
                      const SizedBox(height: 12),
                      _FieldError(message: _generalError!),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 24),
              AppButton(
                label: primaryLabel,
                onPressed: _isSaving ? null : _save,
              ),
              const SizedBox(height: 12),
              Center(
                child: AppButton(
                  label: 'Cancel',
                  filled: false,
                  onPressed: _isSaving
                      ? null
                      : () => Navigator.of(context).pop(false),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String label;
  final bool hasError;

  const _FieldLabel({required this.label, required this.hasError});

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: hasError ? AppTheme.overdueColor : AppTheme.primaryText,
      ),
    );
  }
}

class _FieldError extends StatelessWidget {
  final String message;

  const _FieldError({required this.message});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Text(
        message,
        style: const TextStyle(fontSize: 14, color: AppTheme.overdueColor),
      ),
    );
  }
}

class _OutlinedFieldBox extends StatelessWidget {
  static const Color _defaultBorder = Color(0xFF989BA8);

  final bool hasError;
  final Widget child;

  const _OutlinedFieldBox({required this.hasError, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 15),
      alignment: Alignment.centerLeft,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: hasError ? AppTheme.overdueColor : _defaultBorder,
          width: hasError ? 2 : 1,
        ),
      ),
      child: child,
    );
  }
}
