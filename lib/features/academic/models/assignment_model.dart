enum AssignmentStatus { pending, submitted, graded, overdue }

class AssignmentItem {
  final String id;
  final String title;
  final String subject;
  final String description;
  final DateTime dueDate;
  final AssignmentStatus status;
  final double? score;

  const AssignmentItem({
    required this.id,
    required this.title,
    required this.subject,
    required this.description,
    required this.dueDate,
    required this.status,
    this.score,
  });

  bool get isOverdue =>
      status == AssignmentStatus.pending && dueDate.isBefore(DateTime.now());
}
