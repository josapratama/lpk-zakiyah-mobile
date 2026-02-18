import 'package:cloud_firestore/cloud_firestore.dart';

/// Model untuk Kelas/Course
class ClassModel {
  final String id;
  final String name;
  final String description;
  final String instructorId;
  final String instructorName;
  final String roomId; // WAJIB - tidak nullable lagi
  final String roomName;
  final int capacity;
  final int enrolledCount; // Jumlah student yang sudah enrolled
  final List<String> enrolledStudents; // List of student IDs
  final String status; // active, inactive, completed
  final DateTime startDate;
  final DateTime endDate;
  final DateTime createdAt;
  final DateTime updatedAt;

  ClassModel({
    required this.id,
    required this.name,
    required this.description,
    required this.instructorId,
    required this.instructorName,
    required this.roomId, // WAJIB
    required this.roomName,
    required this.capacity,
    this.enrolledCount = 0,
    this.enrolledStudents = const [],
    required this.status,
    required this.startDate,
    required this.endDate,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ClassModel.fromJson(Map<String, dynamic> json, String id) {
    return ClassModel(
      id: id,
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      instructorId: json['instructorId'] ?? '',
      instructorName: json['instructorName'] ?? '',
      roomId: json['roomId'] ?? '', // WAJIB
      roomName: json['roomName'] ?? '',
      capacity: json['capacity'] ?? 0,
      enrolledCount: json['enrolledCount'] ?? 0,
      enrolledStudents: List<String>.from(json['enrolledStudents'] ?? []),
      status: json['status'] ?? 'active',
      startDate: (json['startDate'] as Timestamp).toDate(),
      endDate: (json['endDate'] as Timestamp).toDate(),
      createdAt: (json['createdAt'] as Timestamp).toDate(),
      updatedAt: (json['updatedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description,
      'instructorId': instructorId,
      'instructorName': instructorName,
      'roomId': roomId,
      'roomName': roomName,
      'capacity': capacity,
      'enrolledCount': enrolledCount,
      'enrolledStudents': enrolledStudents,
      'status': status,
      'startDate': Timestamp.fromDate(startDate),
      'endDate': Timestamp.fromDate(endDate),
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  bool get isActive => status == 'active';
  bool get isCompleted => status == 'completed';
  bool get isFull => enrolledCount >= capacity;
  int get availableSlots => capacity - enrolledCount;
}
