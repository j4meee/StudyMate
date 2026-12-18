import 'student.dart';
import 'validation.dart';

final class Subject {
  final String id;
  final String studentId;
  String _name;

  Subject({required String id, required String studentId, required String name})
    : id = requiredText(id, 'Subject ID'),
      studentId = requiredText(studentId, 'Student ID'),
      _name = requiredText(name, 'Subject name');

  String get name => _name;

  void rename(Student student, String newName) {
    if (!student.subjects.contains(this)) {
      throw StateError('Subject does not belong to student');
    }
    final name = requiredText(newName, 'Subject name');
    student.checkSubjectName(name, id);
    _name = name;
  }
}
