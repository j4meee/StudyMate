import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../model/assignment.dart';
import '../model/assignment_status.dart';
import '../model/priority.dart';
import '../model/student.dart';
import '../model/subject.dart';

/// Saves and restores a [Student]'s subjects and assignments as local JSON.
///
/// Works offline on both Android and Flutter Web (Chrome) using
/// [SharedPreferences].
class LocalStorage {
  static const String _storageKey = 'studymate_data';

  /// Encodes [student] (its subjects and assignments) as JSON and saves it.
  Future<void> save(Student student) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonMap = {
      'id': student.id,
      'name': student.name,
      'subjects': student.subjects
          .map((s) => {'id': s.id, 'studentId': s.studentId, 'name': s.name})
          .toList(),
      'assignments': student.assignments
          .map(
            (a) => {
              'id': a.id,
              'subjectId': a.subject.id,
              'title': a.title,
              'dueDate': _formatDate(a.dueDate),
              'priority': a.priority.name,
              'status': a.status.name,
            },
          )
          .toList(),
    };

    await prefs.setString(_storageKey, jsonEncode(jsonMap));
  }

  /// Restores the saved [Student] from JSON, or returns an empty student on
  /// first launch.
  Future<Student> load({String id = 'ST01', String name = 'Student'}) async {
    final prefs = await SharedPreferences.getInstance();
    final rawJson = prefs.getString(_storageKey);
    if (rawJson == null) {
      return Student(id: id, name: name);
    }

    final data = jsonDecode(rawJson) as Map<String, dynamic>;
    final savedId = data['id'] as String? ?? id;
    final savedName = data['name'] as String? ?? name;

    // Load subjects before assignments so each assignment links to its subject.
    final subjects = <Subject>[];
    final subjectsById = <String, Subject>{};
    for (final item in data['subjects'] as List<dynamic>? ?? const []) {
      final map = item as Map<String, dynamic>;
      final subject = Subject(
        id: map['id'] as String,
        studentId: map['studentId'] as String? ?? savedId,
        name: map['name'] as String,
      );
      subjects.add(subject);
      subjectsById[subject.id] = subject;
    }

    final assignments = <Assignment>[];
    for (final item in data['assignments'] as List<dynamic>? ?? const []) {
      final map = item as Map<String, dynamic>;
      final subject = subjectsById[map['subjectId'] as String];
      if (subject == null) continue;

      assignments.add(
        Assignment(
          id: map['id'] as String,
          title: map['title'] as String,
          dueDate: _parseDate(map['dueDate'] as String),
          priority: Priority.values.byName(map['priority'] as String),
          status: AssignmentStatus.values.byName(map['status'] as String),
          subject: subject,
        ),
      );
    }

    return Student(
      id: savedId,
      name: savedName,
      subjects: subjects,
      assignments: assignments,
    );
  }

  String _formatDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  DateTime _parseDate(String value) {
    final parts = value.split('-');
    return DateTime(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
  }
}
