import 'package:material_ui/material_ui.dart';

import '../../model/subject.dart';
import '../../state/study_mate_state.dart';
import '../../storage/local_storage.dart';
import '../theme/app_theme.dart';
import '../widgets/app_button.dart';

/// Form screen for adding a new academic subject or renaming an existing one.
class SubjectFormScreen extends StatefulWidget {
  final StudyMateState data;
  final Subject? subject;

  const SubjectFormScreen({super.key, required this.data, this.subject});

  bool get isEditing => subject != null;

  @override
  State<SubjectFormScreen> createState() => _SubjectFormScreenState();
}

class _SubjectFormScreenState extends State<SubjectFormScreen> {
  static const Color _inputBorder = Color(0xFF989BA8);

  late final TextEditingController _nameController;
  String? _errorMessage;
  bool _isSaving = false;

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

  Future<void> _save() async {
    if (_isSaving) return;

    final trimmedName = _nameController.text.trim();
    if (trimmedName.isEmpty) {
      setState(() => _errorMessage = 'Enter a subject name.');
      return;
    }

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      if (widget.isEditing) {
        await widget.data.renameSubject(
          subjectId: widget.subject!.id,
          newName: trimmedName,
        );
      } else {
        await widget.data.addSubject(trimmedName);
      }

      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on ArgumentError {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _errorMessage = 'Enter a subject name.';
      });
    } on StateError catch (error) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        final message = error.message.toLowerCase();
        if (message.contains('already exists')) {
          _errorMessage = 'A subject with this name already exists.';
        } else {
          _errorMessage = error.message;
        }
      });
    } on StorageException {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _errorMessage = 'Could not save changes. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasError = _errorMessage != null;
    final screenTitle = widget.isEditing ? 'Rename subject' : 'Add subject';
    final actionLabel = widget.isEditing ? 'Save changes' : 'Add subject';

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
                      enabled: !_isSaving,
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
              AppButton(
                label: actionLabel,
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
