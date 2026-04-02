class GradeItem {
  final String subject;
  final double midScore;
  final double finalScore;
  final double taskScore;
  final double attendanceScore;

  const GradeItem({
    required this.subject,
    required this.midScore,
    required this.finalScore,
    required this.taskScore,
    required this.attendanceScore,
  });

  double get average =>
      (midScore * 0.25) +
      (finalScore * 0.35) +
      (taskScore * 0.25) +
      (attendanceScore * 0.15);

  String get letterGrade {
    final avg = average;
    if (avg >= 90) return 'A';
    if (avg >= 80) return 'B';
    if (avg >= 70) return 'C';
    if (avg >= 60) return 'D';
    return 'E';
  }

  String get status => average >= 70 ? 'Lulus' : 'Tidak Lulus';
}
