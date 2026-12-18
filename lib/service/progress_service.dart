import '../model/progress_summary.dart';
import '../model/student.dart';

class ProgressService {
  ProgressSummary calculateProgress(Student student) {
    final assignments = student.assignments;
    final total = assignments.length;
    final completed = assignments.where((a) => a.isCompleted).length;

    final percentage = total == 0 ? 0.0 : (completed / total) * 100;

    return ProgressSummary(
      total: total,
      completed: completed,
      pending: total - completed,
      percentage: percentage,
    );
  }
}
