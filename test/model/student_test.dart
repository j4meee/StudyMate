import 'package:flutter_test/flutter_test.dart';
import 'package:study_mate/model/assignment.dart';
import 'package:study_mate/model/student.dart';
import 'package:study_mate/model/subject.dart';
import 'package:study_mate/service/assignment_service.dart';

void main() {
  Subject subject([String owner = 'one']) =>
      Subject(studentId: owner, id: 'math', name: 'Math');
  final due = DateTime(2026, 12, 1);
  Assignment task(Subject ref) =>
      Assignment(id: 'a', title: 'Quiz', dueDate: due, subject: ref);

  test(
    'restoring separate records links the owned subject and isolates inputs',
    () {
      final subjects = [subject()];
      final assignments = [task(subject())];
      final student = Student(
        id: 'one',
        name: 'A',
        subjects: subjects,
        assignments: assignments,
      );
      assignments.single.markCompleted();
      assignments.clear();
      subjects.clear();

      final owned = student.subjects.single;
      final assignment = student.assignments.single;
      expect(assignment.isCompleted, isFalse);
      expect(assignment.subject, same(owned));
      student.renameSubject('math', 'Algebra');
      expect(assignment.subject.name, 'Algebra');
      expect(() => student.removeSubject(owned), throwsStateError);
      expect(() => student.subjects.clear(), throwsUnsupportedError);
    },
  );

  test('create and edit resolve detached subjects to the current record', () {
    final student = Student(id: 'one', name: 'A', subjects: [subject()]);
    final service = AssignmentService();
    student.renameSubject('math', 'Algebra');
    final assignment = service.createAssignment(
      student: student,
      id: 'a',
      title: 'Quiz',
      dueDate: due,
      subject: subject(),
    );
    expect(assignment.subject, same(student.subjects.single));
    service.editAssignment(
      student: student,
      assignmentId: 'a',
      title: 'Exam',
      dueDate: due,
      subject: subject(),
    );
    expect(assignment.subject, same(student.subjects.single));
  });

  test(
    'matching subject IDs do not authorize another student or partial edits',
    () {
      final student = Student(id: 'one', name: 'A', subjects: [subject()]);
      final foreign = Student(
        id: 'two',
        name: 'B',
        subjects: [subject('two')],
      ).subjects.single;
      final service = AssignmentService();
      expect(
        () => service.createAssignment(
          student: student,
          id: 'a',
          title: 'Exam',
          dueDate: due,
          subject: foreign,
        ),
        throwsStateError,
      );
      final assignment = student.addAssignment(task(subject()));
      expect(
        () => service.editAssignment(
          student: student,
          assignmentId: 'a',
          title: 'Exam',
          dueDate: DateTime(2027),
          subject: foreign,
        ),
        throwsStateError,
      );
      expect(assignment.title, 'Quiz');
      expect(assignment.dueDate, due);
      expect(assignment.subject, same(student.subjects.single));
      expect(
        () => Student(
          id: 'one',
          name: 'A',
          subjects: [subject()],
          assignments: [task(foreign)],
        ),
        throwsStateError,
      );
      expect(
        () => student.addSubject(
          Subject(studentId: 'two', id: 'science', name: 'Science'),
        ),
        throwsStateError,
      );
    },
  );

  test('direct operations reject missing subjects and duplicates', () {
    final student = Student(id: 'one', name: 'A');
    expect(() => student.addAssignment(task(subject())), throwsStateError);
    student.addSubject(subject());
    expect(() => student.addSubject(subject()), throwsStateError);
    expect(
      () => student.addSubject(
        Subject(studentId: 'one', id: 'other', name: ' MATH '),
      ),
      throwsStateError,
    );
    student.addAssignment(task(subject()));
    expect(() => student.addAssignment(task(subject())), throwsStateError);
  });

  test('direct edits require the student who owns the stored record', () {
    final student = Student(id: 'one', name: 'A', subjects: [subject()]);
    final other = Student(id: 'two', name: 'B', subjects: [subject('two')]);
    final math = student.subjects.single;
    final assignment = student.addAssignment(task(math));
    expect(() => math.rename(other, 'Algebra'), throwsStateError);
    expect(
      () => assignment.edit(
        student: other,
        title: 'Exam',
        dueDate: due,
        subject: other.subjects.single,
      ),
      throwsStateError,
    );
    expect(math.name, 'Math');
    expect(assignment.title, 'Quiz');
    expect(assignment.subject, same(math));
  });

  test('direct rename cannot bypass unique subject names', () {
    final student = Student(id: 'one', name: 'A', subjects: [subject()]);
    final art = student.addSubject(
      Subject(studentId: 'one', id: 'art', name: 'Art'),
    );
    expect(() => art.rename(student, ' MATH '), throwsStateError);
    expect(art.name, 'Art');
  });
}
