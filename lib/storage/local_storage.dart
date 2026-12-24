import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../model/assignment.dart';
import '../model/assignment_status.dart';
import '../model/priority.dart';
import '../model/student.dart';
import '../model/subject.dart';
import 'write_queue.dart';

/// Thrown when persisting data to local storage fails.
class StorageException implements Exception {
  final String message;
  final Object? cause;

  const StorageException(this.message, [this.cause]);

  @override
  String toString() => cause == null
      ? 'StorageException: $message'
      : 'StorageException: $message ($cause)';
}

/// Saves and restores a [Student]'s subjects and assignments as local JSON.
///
/// Uses [SharedPreferencesAsync] with a [WriteQueue] so rapid saves execute in
/// order and never silently drop or overwrite each other on Android or Web.
class LocalStorage {
  static const String storageKey = 'studymate.data.v1';
  static const String legacyStorageKey = 'studymate_data';

  final SharedPreferencesAsync _preferences;
  final WriteQueue _writes;

  LocalStorage({SharedPreferencesAsync? preferences, WriteQueue? writeQueue})
    : _preferences = preferences ?? SharedPreferencesAsync(),
      _writes = writeQueue ?? WriteQueue();

  /// Encodes [student] (its subjects and assignments) as JSON and persists it
  /// atomically through [_writes].
  Future<void> save(Student student) {
    final encoded = jsonEncode(_encodeStudent(student));
    return _writes.enqueue(() async {
      try {
        await _preferences.setString(storageKey, encoded);
      } catch (error) {
        throw StorageException('Could not save StudyMate data.', error);
      }
    });
  }

  /// Only a first launch (no saved key) returns `null`.
  ///
  /// A saved empty student stays empty. Corrupted JSON throws instead of
  /// overwriting or deleting the stored value so the UI can show Retry.
  Future<Student?> load() async {
    final rawJson =
        await _preferences.getString(storageKey) ??
        await _preferences.getString(legacyStorageKey);
    if (rawJson == null) return null;

    final data = jsonDecode(rawJson) as Map<String, dynamic>;
    final savedId = data['id'] as String;
    final savedName = data['name'] as String;

    // Load subjects before assignments so each assignment links to its subject.
    final subjects = <Subject>[];
    final subjectsById = <String, Subject>{};
    for (final item in data['subjects'] as List<dynamic>) {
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
    for (final item in data['assignments'] as List<dynamic>) {
      final map = item as Map<String, dynamic>;
      final subject = subjectsById[map['subjectId'] as String];
      if (subject == null) throw const FormatException('Missing subject');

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

  Map<String, dynamic> _encodeStudent(Student student) {
    return {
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
  }

  String _formatDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  DateTime _parseDate(String value) {
    final parts = value.split('-');
    if (parts.length != 3) {
      throw FormatException('Invalid date format: $value');
    }
    return DateTime(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
  }
}
