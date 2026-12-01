import 'subject.dart';
import 'assignment.dart';

class Student {
  final String id;
  String name;
  final List<Subject> _subjects;
  final List<Assignment> _assignments;

  Student({
    required this.id,
    required this.name,
    List<Subject>? subjects,
    List<Assignment>? assignments,
  })  : _subjects = subjects ?? [],
        _assignments = assignments ?? [];

  List<Subject> get subjects => List.unmodifiable(_subjects);

  List<Assignment> get assignments => List.unmodifiable(_assignments);

  void addSubject(Subject subject) {
    _subjects.add(subject);
  }

  void removeSubject(Subject subject) {
    _subjects.remove(subject);
  }

  void addAssignment(Assignment assignment) {
    _assignments.add(assignment);
  }

  void removeAssignment(Assignment assignment) {
    _assignments.remove(assignment);
  }

  int get totalAssignments {
    return assignments.length;
  }
}
