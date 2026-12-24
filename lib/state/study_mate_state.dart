import '../model/assignment.dart';
import '../model/assignment_status.dart';
import '../model/priority.dart';
import '../model/progress_summary.dart';
import '../model/student.dart';
import '../model/subject.dart';
import '../storage/local_storage.dart';
import '../storage/write_queue.dart';
import '../service/assignment_service.dart';
import '../service/deadline_service.dart';
import '../service/progress_service.dart';
import '../service/subject_service.dart';

class StudyMateState {
  final Student student;
  final LocalStorage? storage;
  final WriteQueue _writes = WriteQueue();

  StudyMateState({Student? student, this.storage})
    : student = student ?? Student(id: 'ST01', name: 'Student One');

  final AssignmentService assignmentService = AssignmentService();
  final SubjectService subjectService = SubjectService();
  final ProgressService progressService = ProgressService();
  final DeadlineService deadlineService = DeadlineService();

  List<Assignment> get assignments {
    return student.assignments;
  }

  List<Subject> get subjects {
    return student.subjects;
  }

  Assignment? findAssignmentById(String assignmentId) {
    for (final task in student.assignments) {
      if (task.id == assignmentId) return task;
    }
    return null;
  }

  List<Assignment> get overdueAssignments {
    return deadlineService.getOverdueAssignments(assignments);
  }

  List<Assignment> get upcomingAssignments {
    final upcoming = assignments.where((task) {
      return !task.isCompleted && !deadlineService.isOverdue(task);
    }).toList();

    upcoming.sort((a, b) {
      return a.dueDate.compareTo(b.dueDate);
    });

    return upcoming;
  }

  ProgressSummary get progress {
    return progressService.calculateProgress(student);
  }

  String getStatus(Assignment task) {
    if (task.isCompleted) {
      return 'Completed';
    } else if (deadlineService.isOverdue(task)) {
      return 'Overdue';
    } else if (deadlineService.isUrgent(task)) {
      return 'Urgent';
    } else {
      return 'Upcoming';
    }
  }

  /// Persists the current in-memory [student] snapshot through the write queue.
  Future<void> saveCurrentState() {
    final localStorage = storage;
    if (localStorage == null) return Future<void>.value();
    return _writes.enqueue(() => localStorage.save(_cloneStudent()));
  }

  Future<Subject> addSubject(String name) {
    return _commit((target) {
      return subjectService.addSubject(
        student: target,
        id: _nextSubjectId(target),
        name: name,
      );
    });
  }

  Future<void> renameSubject({
    required String subjectId,
    required String newName,
  }) {
    return _commit((target) {
      subjectService.renameSubject(
        student: target,
        subjectId: subjectId,
        newName: newName,
      );
    });
  }

  Future<void> deleteSubject(String subjectId) {
    return _commit((target) {
      subjectService.deleteSubject(student: target, subjectId: subjectId);
    });
  }

  Future<Assignment> createAssignment({
    required String title,
    required DateTime dueDate,
    required Subject subject,
    Priority priority = Priority.medium,
  }) {
    return _commit((target) {
      return assignmentService.createAssignment(
        student: target,
        id: _nextAssignmentId(target),
        title: title,
        dueDate: dueDate,
        subject: subject,
        priority: priority,
      );
    });
  }

  Future<Assignment> editAssignment({
    required String assignmentId,
    required String title,
    required DateTime dueDate,
    required Subject subject,
    Priority? priority,
  }) {
    return _commit((target) {
      return assignmentService.editAssignment(
        student: target,
        assignmentId: assignmentId,
        title: title,
        dueDate: dueDate,
        subject: subject,
        priority: priority,
      );
    });
  }

  Future<void> toggleAssignmentStatus(Assignment task) {
    return _commit((target) {
      final current = target.assignmentById(task.id);
      final newStatus = current.isCompleted
          ? AssignmentStatus.pending
          : AssignmentStatus.completed;
      assignmentService.updateStatus(
        student: target,
        assignmentId: current.id,
        status: newStatus,
      );
    });
  }

  Future<void> deleteAssignment(String assignmentId) {
    return _commit((target) {
      assignmentService.deleteAssignment(
        student: target,
        assignmentId: assignmentId,
      );
    });
  }

  /// Validates [apply] on a cloned [Student], persists the candidate snapshot
  /// via [LocalStorage], and only commits to [student] after storage succeeds.
  ///
  /// When [storage] is `null` (such as in standalone widget tests), [apply]
  /// runs synchronously in memory.
  Future<T> _commit<T>(T Function(Student target) apply) {
    final localStorage = storage;
    if (localStorage == null) {
      final result = apply(student);
      return Future<T>.value(result);
    }

    return _writes.enqueue(() async {
      final candidate = _cloneStudent();
      apply(candidate);
      await localStorage.save(candidate);
      return apply(student);
    });
  }

  Student _cloneStudent() {
    final subjectsById = <String, Subject>{};
    final copiedSubjects = <Subject>[];
    for (final s in student.subjects) {
      final copy = Subject(id: s.id, name: s.name, studentId: s.studentId);
      copiedSubjects.add(copy);
      subjectsById[copy.id] = copy;
    }

    final copiedAssignments = <Assignment>[];
    for (final a in student.assignments) {
      copiedAssignments.add(
        Assignment(
          id: a.id,
          title: a.title,
          dueDate: a.dueDate,
          priority: a.priority,
          status: a.status,
          subject: subjectsById[a.subject.id]!,
        ),
      );
    }

    return Student(
      id: student.id,
      name: student.name,
      subjects: copiedSubjects,
      assignments: copiedAssignments,
    );
  }

  String _nextSubjectId(Student target) {
    var maxNumber = 0;
    for (final existing in target.subjects) {
      if (existing.id.startsWith('S')) {
        final parsed = int.tryParse(existing.id.substring(1));
        if (parsed != null && parsed > maxNumber) {
          maxNumber = parsed;
        }
      }
    }
    return 'S${maxNumber + 1}';
  }

  String _nextAssignmentId(Student target) {
    var maxNumber = 0;
    for (final existing in target.assignments) {
      if (existing.id.startsWith('A')) {
        final parsed = int.tryParse(existing.id.substring(1));
        if (parsed != null && parsed > maxNumber) {
          maxNumber = parsed;
        }
      }
    }
    return 'A${maxNumber + 1}';
  }

  void loadSampleData() {
    final mobile = subjectService.addSubject(
      student: student,
      id: 'S01',
      name: 'Mobile Development',
    );
    final database = subjectService.addSubject(
      student: student,
      id: 'S02',
      name: 'Database Systems',
    );

    final design = subjectService.addSubject(
      student: student,
      id: 'S03',
      name: 'Interaction Design',
    );

    final network = subjectService.addSubject(
      student: student,
      id: 'S04',
      name: 'Computer Networks',
    );

    assignmentService.createAssignment(
      student: student,
      id: 'A01',
      title: 'Complete Milestone 2',
      dueDate: DateTime.now().add(const Duration(days: 1)),
      subject: mobile,
      priority: Priority.high,
    );

    assignmentService.createAssignment(
      student: student,
      id: 'A02',
      title: 'Normalize the library schema',
      dueDate: DateTime.now().subtract(const Duration(days: 2)),
      subject: database,
      priority: Priority.high,
    );

    assignmentService.createAssignment(
      student: student,
      id: 'A03',
      title: 'Submit usability test notes',
      dueDate: DateTime.now(),
      subject: design,
      priority: Priority.medium,
    );

    assignmentService.createAssignment(
      student: student,
      id: 'A04',
      title: 'Configure static routing',
      dueDate: DateTime.now().add(const Duration(days: 3)),
      subject: network,
      priority: Priority.medium,
    );

    assignmentService.createAssignment(
      student: student,
      id: 'A05',
      title: 'Write SQL join queries',
      dueDate: DateTime.now().add(const Duration(days: 5)),
      subject: database,
      priority: Priority.low,
    );

    assignmentService.updateStatus(
      student: student,
      assignmentId: 'A05',
      status: AssignmentStatus.completed,
    );
  }
}
