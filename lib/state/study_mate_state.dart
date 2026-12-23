import '../model/assignment.dart';
import '../model/priority.dart';
import '../model/progress_summary.dart';
import '../model/student.dart';
import '../service/assignment_service.dart';
import '../service/deadline_service.dart';
import '../service/progress_service.dart';
import '../service/subject_service.dart';
import '../model/assignment_status.dart';

class StudyMateState {
  final Student student;
  final void Function()? onChanged;

  StudyMateState({Student? student, this.onChanged})
    : student = student ?? Student(id: 'ST01', name: 'Student One');

  final AssignmentService assignmentService = AssignmentService();
  final SubjectService subjectService = SubjectService();
  final ProgressService progressService = ProgressService();
  final DeadlineService deadlineService = DeadlineService();

  List<Assignment> get assignments {
    return student.assignments;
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

  void toggleAssignmentStatus(Assignment task) {
    final newStatus = task.isCompleted
        ? AssignmentStatus.pending
        : AssignmentStatus.completed;

    assignmentService.updateStatus(
      student: student,
      assignmentId: task.id,
      status: newStatus,
    );
    onChanged?.call();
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
