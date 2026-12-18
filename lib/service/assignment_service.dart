import '../model/assignment.dart';
import '../model/student.dart';
import '../model/subject.dart';
import '../model/assignment_status.dart';
import '../model/priority.dart';

class AssignmentService {
  Assignment createAssignment({
    required Student student,
    required String id,
    required String title,
    required DateTime dueDate,
    required Subject subject,
    Priority priority = Priority.medium,
  }) {
    return student.addAssignment(
      Assignment(
        id: id,
        title: title,
        dueDate: dueDate,
        subject: subject,
        priority: priority,
      ),
    );
  }

  Assignment editAssignment({
    required Student student,
    required String assignmentId,
    required String title,
    required DateTime dueDate,
    required Subject subject,
    Priority? priority,
  }) {
    return student.editAssignment(
      assignmentId: assignmentId,
      title: title,
      dueDate: dueDate,
      subject: subject,
      priority: priority,
    );
  }

  void updateStatus({
    required Student student,
    required String assignmentId,
    required AssignmentStatus status,
  }) {
    final assignment = student.assignmentById(assignmentId);
    switch (status) {
      case AssignmentStatus.completed:
        assignment.markCompleted();
      case AssignmentStatus.pending:
        assignment.markPending();
    }
  }

  void deleteAssignment({
    required Student student,
    required String assignmentId,
  }) {
    student.removeAssignment(student.assignmentById(assignmentId));
  }
}
