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
