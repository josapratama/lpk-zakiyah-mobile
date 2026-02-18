import 'package:cloud_firestore/cloud_firestore.dart';

/// Model for event attendance (for public/guest attendees)
class EventAttendanceModel {
  final String id;
  final String scheduleId;
  final String scheduleName;

  // Attendee Information
  final String fullName;
  final String email;
  final String phoneNumber;
  final String address;
  final String schoolOrigin; // Asal sekolah
  final String birthPlace;
  final DateTime birthDate;

  // Attendance Info
  final DateTime attendedAt;
  final String? notes;
  final bool certificateEligible; // For certificate generation

  final DateTime createdAt;

  EventAttendanceModel({
    required this.id,
    required this.scheduleId,
    required this.scheduleName,
    required this.fullName,
    required this.email,
    required this.phoneNumber,
    required this.address,
    required this.schoolOrigin,
    required this.birthPlace,
    required this.birthDate,
    required this.attendedAt,
    this.notes,
    this.certificateEligible = true,
    required this.createdAt,
  });

  // JSON serialization
  factory EventAttendanceModel.fromJson(Map<String, dynamic> json, String id) {
    return EventAttendanceModel(
      id: id,
      scheduleId: json['scheduleId'] ?? '',
      scheduleName: json['scheduleName'] ?? '',
      fullName: json['fullName'] ?? '',
      email: json['email'] ?? '',
      phoneNumber: json['phoneNumber'] ?? '',
      address: json['address'] ?? '',
      schoolOrigin: json['schoolOrigin'] ?? '',
      birthPlace: json['birthPlace'] ?? '',
      birthDate: json['birthDate'] != null
          ? (json['birthDate'] as Timestamp).toDate()
          : DateTime.now(),
      attendedAt: json['attendedAt'] != null
          ? (json['attendedAt'] as Timestamp).toDate()
          : DateTime.now(),
      notes: json['notes'],
      certificateEligible: json['certificateEligible'] ?? true,
      createdAt: json['createdAt'] != null
          ? (json['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'scheduleId': scheduleId,
      'scheduleName': scheduleName,
      'fullName': fullName,
      'email': email,
      'phoneNumber': phoneNumber,
      'address': address,
      'schoolOrigin': schoolOrigin,
      'birthPlace': birthPlace,
      'birthDate': Timestamp.fromDate(birthDate),
      'attendedAt': Timestamp.fromDate(attendedAt),
      'notes': notes,
      'certificateEligible': certificateEligible,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  // Copy with method
  EventAttendanceModel copyWith({
    String? id,
    String? scheduleId,
    String? scheduleName,
    String? fullName,
    String? email,
    String? phoneNumber,
    String? address,
    String? schoolOrigin,
    String? birthPlace,
    DateTime? birthDate,
    DateTime? attendedAt,
    String? notes,
    bool? certificateEligible,
    DateTime? createdAt,
  }) {
    return EventAttendanceModel(
      id: id ?? this.id,
      scheduleId: scheduleId ?? this.scheduleId,
      scheduleName: scheduleName ?? this.scheduleName,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      address: address ?? this.address,
      schoolOrigin: schoolOrigin ?? this.schoolOrigin,
      birthPlace: birthPlace ?? this.birthPlace,
      birthDate: birthDate ?? this.birthDate,
      attendedAt: attendedAt ?? this.attendedAt,
      notes: notes ?? this.notes,
      certificateEligible: certificateEligible ?? this.certificateEligible,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
