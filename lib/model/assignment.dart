import 'assignment_status.dart';
import 'priority.dart';
import 'student.dart';
import 'subject.dart';
import 'validation.dart';

final class Assignment {
  final String id;
  String _title;
  DateTime _dueDate;
  Priority _priority;
  AssignmentStatus _status;
  Subject _subject;

  Assignment({
    required String id,
    required String title,
    required this._dueDate,
    required this._subject,
    this._priority = Priority.medium,
    this._status = AssignmentStatus.pending,
  }) : id = requiredText(id, 'Assignment ID'),
       _title = requiredText(title, 'Assignment title');

  String get title => _title;
  DateTime get dueDate => _dueDate;
  Priority get priority => _priority;
  AssignmentStatus get status => _status;
  Subject get subject => _subject;
  bool get isCompleted => status == AssignmentStatus.completed;

  void markCompleted() => _status = AssignmentStatus.completed;
  void markPending() => _status = AssignmentStatus.pending;

  void edit({
    required Student student,
    required String title,
    required DateTime dueDate,
    required Subject subject,
    Priority? priority,
  }) {
    if (!student.assignments.contains(this)) {
      throw StateError('Assignment does not belong to student');
    }
    final cleanTitle = requiredText(title, 'Assignment title');
    final ownedSubject = student.resolveSubject(subject);
    _title = cleanTitle;
    _dueDate = dueDate;
    _subject = ownedSubject;
    _priority = priority ?? _priority;
  }
}
