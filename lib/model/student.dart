import 'dart:collection';

import 'assignment.dart';
import 'subject.dart';

String requiredText(String value, String field) {
  final clean = value.trim();
  if (clean.isEmpty) throw ArgumentError('$field cannot be empty');
  return clean;
}

final class Student {
  final String id;
  final String name;
  final _subjects = <Subject>[];
  final _assignments = <Assignment>[];

  Student({
    required String id,
    required this.name,
    List<Subject>? subjects,
    List<Assignment>? assignments,
  }) : id = requiredText(id, 'Student ID') {
    for (final subject in subjects ?? const <Subject>[]) {
      addSubject(subject);
    }
    for (final assignment in assignments ?? const <Assignment>[]) {
      addAssignment(assignment);
    }
  }

  List<Subject> get subjects => UnmodifiableListView(_subjects);
  List<Assignment> get assignments => UnmodifiableListView(_assignments);
  int get totalAssignments => _assignments.length;

  Subject subjectById(String subjectId) {
    final id = requiredText(subjectId, 'Subject ID');
    return _subjects.firstWhere(
      (s) => s.id == id,
      orElse: () => throw StateError('Subject not found'),
    );
  }

  Subject resolveSubject(Subject subject) {
    if (subject.studentId != id) {
      throw StateError('Subject does not belong to student');
    }
    return subjectById(subject.id);
  }

  void checkSubjectName(String name, String subjectId) {
    if (_subjects.any(
      (s) => s.id != subjectId && s.name.toLowerCase() == name.toLowerCase(),
    )) {
      throw StateError('Subject name already exists');
    }
  }

  Subject addSubject(Subject subject) {
    if (subject.studentId != id) {
      throw StateError('Subject does not belong to student');
    }
    if (_subjects.any((s) => s.id == subject.id)) {
      throw StateError('Subject ID already exists');
    }
    checkSubjectName(subject.name, subject.id);
    final owned = Subject(id: subject.id, name: subject.name, studentId: id);
    _subjects.add(owned);
    return owned;
  }

  void renameSubject(String subjectId, String newName) {
    subjectById(subjectId).rename(this, newName);
  }

  void removeSubject(Subject subject) {
    final owned = resolveSubject(subject);
    if (_assignments.any((a) => a.subject.id == owned.id)) {
      throw StateError('Subject still has assignments');
    }
    _subjects.remove(owned);
  }

  Assignment addAssignment(Assignment assignment) {
    if (_assignments.any((a) => a.id == assignment.id)) {
      throw StateError('Assignment ID already exists');
    }
    final owned = Assignment(
      id: assignment.id,
      title: assignment.title,
      dueDate: assignment.dueDate,
      priority: assignment.priority,
      status: assignment.status,
      subject: resolveSubject(assignment.subject),
    );
    _assignments.add(owned);
    return owned;
  }

  Assignment assignmentById(String assignmentId) {
    final id = requiredText(assignmentId, 'Assignment ID');
    return _assignments.firstWhere(
      (a) => a.id == id,
      orElse: () => throw StateError('Assignment not found'),
    );
  }

  Assignment editAssignment({
    required String assignmentId,
    required String title,
    required DateTime dueDate,
    required Subject subject,
    Priority? priority,
  }) {
    final assignment = assignmentById(assignmentId);
    assignment.edit(
      student: this,
      title: title,
      dueDate: dueDate,
      subject: subject,
      priority: priority,
    );
    return assignment;
  }

  void removeAssignment(Assignment assignment) {
    if (!_assignments.remove(assignment)) {
      throw StateError('Assignment not found');
    }
  }
}
