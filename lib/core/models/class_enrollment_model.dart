import 'package:cloud_firestore/cloud_firestore.dart';

/// Model untuk Enrollment Student ke Kelas
class ClassEnrollmentModel {
  final String id;
  final String classId;
  final String className;
  final String studentId;
  final String studentName;
  final String studentEmail;
  final String status; // enrolled, completed, dropped
  final DateTime enrolledAt;
  final DateTime? completedAt;

  ClassEnrollmentModel({
    required this.id,
    required this.classId,
    required this.className,
    required this.studentId,
    required this.studentName,
    required this.studentEmail,
    required this.status,
    required this.enrolledAt,
    this.completedAt,
  });

  factory ClassEnrollmentModel.fromJson(Map<String, dynamic> json, String id) {
    return ClassEnrollmentModel(
      id: id,
      classId: json['classId'] ?? '',
      className: json['className'] ?? '',
      studentId: json['studentId'] ?? '',
      studentName: json['studentName'] ?? '',
      studentEmail: json['studentEmail'] ?? '',
      status: json['status'] ?? 'enrolled',
      enrolledAt: (json['enrolledAt'] as Timestamp).toDate(),
      completedAt: json['completedAt'] != null
          ? (json['completedAt'] as Timestamp).toDate()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'classId': classId,
      'className': className,
      'studentId': studentId,
      'studentName': studentName,
      'studentEmail': studentEmail,
      'status': status,
      'enrolledAt': Timestamp.fromDate(enrolledAt),
      'completedAt':
          completedAt != null ? Timestamp.fromDate(completedAt!) : null,
    };
  }
}
