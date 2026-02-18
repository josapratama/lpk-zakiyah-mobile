import 'package:cloud_firestore/cloud_firestore.dart';

class ScheduleModel {
  final String id;
  final String title;
  final String description;
  final String instructor;
  final String instructorId;
  final DateTime date;
  final String startTime;
  final String endTime;
  final String location;
  final String type; // 'online' | 'offline'
  final String? meetingLink;
  final List<String> participants;
  final int maxParticipants;
  final String status; // 'scheduled' | 'ongoing' | 'completed' | 'cancelled'
  final String? cancellationReason;
  final String createdBy;
  final DateTime createdAt;
  final DateTime updatedAt;

  ScheduleModel({
    required this.id,
    required this.title,
    required this.description,
    required this.instructor,
    required this.instructorId,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.location,
    required this.type,
    this.meetingLink,
    required this.participants,
    required this.maxParticipants,
    required this.status,
    this.cancellationReason,
    required this.createdBy,
    required this.createdAt,
    required this.updatedAt,
  });

  // Computed properties
  bool get isFull => participants.length >= maxParticipants;
  bool get isUpcoming => date.isAfter(DateTime.now()) && status == 'scheduled';
  bool get isPast => date.isBefore(DateTime.now());

  // JSON serialization
  factory ScheduleModel.fromJson(Map<String, dynamic> json, String id) {
    return ScheduleModel(
      id: id,
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      instructor: json['instructor'] ?? '',
      instructorId: json['instructorId'] ?? '',
      date: json['date'] != null
          ? (json['date'] as Timestamp).toDate()
          : DateTime.now(),
      startTime: json['startTime'] ?? '',
      endTime: json['endTime'] ?? '',
      location: json['location'] ?? '',
      type: json['type'] ?? 'offline',
      meetingLink: json['meetingLink'],
      participants: List<String>.from(json['participants'] ?? []),
      maxParticipants: json['maxParticipants'] ?? 30,
      status: json['status'] ?? 'scheduled',
      cancellationReason: json['cancellationReason'],
      createdBy: json['createdBy'] ?? '',
      createdAt: json['createdAt'] != null
          ? (json['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? (json['updatedAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'description': description,
      'instructor': instructor,
      'instructorId': instructorId,
      'date': Timestamp.fromDate(date),
      'startTime': startTime,
      'endTime': endTime,
      'location': location,
      'type': type,
      'meetingLink': meetingLink,
      'participants': participants,
      'maxParticipants': maxParticipants,
      'status': status,
      'cancellationReason': cancellationReason,
      'createdBy': createdBy,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  // Copy with method
  ScheduleModel copyWith({
    String? id,
    String? title,
    String? description,
    String? instructor,
    String? instructorId,
    DateTime? date,
    String? startTime,
    String? endTime,
    String? location,
    String? type,
    String? meetingLink,
    List<String>? participants,
    int? maxParticipants,
    String? status,
    String? cancellationReason,
    String? createdBy,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ScheduleModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      instructor: instructor ?? this.instructor,
      instructorId: instructorId ?? this.instructorId,
      date: date ?? this.date,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      location: location ?? this.location,
      type: type ?? this.type,
      meetingLink: meetingLink ?? this.meetingLink,
      participants: participants ?? this.participants,
      maxParticipants: maxParticipants ?? this.maxParticipants,
      status: status ?? this.status,
      cancellationReason: cancellationReason ?? this.cancellationReason,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
