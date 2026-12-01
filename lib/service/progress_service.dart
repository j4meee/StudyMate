import '../model/assignment_status.dart';
import '../model/progress_summary.dart';
import '../model/student.dart';

class ProgressService {
  ProgressSummary calculateProgress(Student student) {
    final total = student.assignments.length;

    final completed = student.assignments
        .where((a) => a.status == AssignmentStatus.completed)
        .length;

    final pending = student.assignments
        .where((a) => a.status == AssignmentStatus.pending)
        .length;

    final percentage = total == 0
        ? 0.0
        : (completed / total) * 100;

    return ProgressSummary(
      total: total,
      completed: completed,
      pending: pending,
      percentage: percentage,
    );
  }
}
