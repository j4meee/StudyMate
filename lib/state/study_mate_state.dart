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
  final Student student = Student(id: 'ST01', name: 'Student One');

  final AssignmentService assignmentService = AssignmentService();
  final SubjectService subjectService = SubjectService();
  final ProgressService progressService = ProgressService();
  final DeadlineService deadlineService = DeadlineService();

  List<Assignment> get assignments {
    return student.assignments;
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
  }

  void loadSampleData() {
    final subject = subjectService.addSubject(
      student: student,
      id: 'S01',
      name: 'Mobile Development',
    );
    assignmentService.createAssignment(
      student: student,
      id: 'A01',
      title: 'Complete Milestone 2',
      dueDate: DateTime.now().add(const Duration(days: 1)),
      subject: subject,
      priority: Priority.high,
    );
  }
}
