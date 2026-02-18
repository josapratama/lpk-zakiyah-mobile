import 'package:cloud_firestore/cloud_firestore.dart';

/// Model untuk Curriculum/Materi dalam Kelas
/// Curriculum = Material + Instructor + Recurring Schedule
class CurriculumModel {
  final String id;
  final String classId;
  final String materialId; // Link ke materials collection
  final String materialTitle; // Nama material
  final String instructorId; // Instructor untuk materi ini
  final String instructorName; // Nama instructor
  final String scheduleId; // Link ke recurring_schedules collection
  final int order; // Urutan materi (1, 2, 3, dst)
  final String status; // active, completed
  final DateTime createdAt;
  final DateTime updatedAt;

  CurriculumModel({
    required this.id,
    required this.classId,
    required this.materialId,
    required this.materialTitle,
    required this.instructorId,
    required this.instructorName,
    required this.scheduleId,
    required this.order,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  factory CurriculumModel.fromJson(Map<String, dynamic> json, String id) {
    return CurriculumModel(
      id: id,
      classId: json['classId'] ?? '',
      materialId: json['materialId'] ?? '',
      materialTitle: json['materialTitle'] ?? '',
      instructorId: json['instructorId'] ?? '',
      instructorName: json['instructorName'] ?? '',
      scheduleId: json['scheduleId'] ?? '',
      order: json['order'] ?? 0,
      status: json['status'] ?? 'active',
      createdAt: (json['createdAt'] as Timestamp).toDate(),
      updatedAt: (json['updatedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'classId': classId,
      'materialId': materialId,
      'materialTitle': materialTitle,
      'instructorId': instructorId,
      'instructorName': instructorName,
      'scheduleId': scheduleId,
      'order': order,
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }
}
