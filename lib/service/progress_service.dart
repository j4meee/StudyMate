import '../model/student.dart';

/// A calculated snapshot of a student's assignment progress.
///
/// This is a service result, not a domain entity. It is calculated on demand
/// from existing assignments and is not stored on the student.
class ProgressSummary {
  final int total;
  final int completed;
  final int pending;
  final double percentage;

  const ProgressSummary({
    required this.total,
    required this.completed,
    required this.pending,
    required this.percentage,
  });
}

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
