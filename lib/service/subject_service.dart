import '../model/student.dart';
import '../model/subject.dart';

class SubjectService {
  Subject addSubject({
    required Student student,
    required String id,
    required String name,
  }) {
    return student.addSubject(
      Subject(id: id, studentId: student.id, name: name),
    );
  }

  void renameSubject({
    required Student student,
    required String subjectId,
    required String newName,
  }) {
    student.renameSubject(subjectId, newName);
  }

  void deleteSubject({required Student student, required String subjectId}) {
    student.removeSubject(student.subjectById(subjectId));
  }
}
