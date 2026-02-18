import 'package:cloud_firestore/cloud_firestore.dart';

/// Model untuk Jadwal Recurring (Senin/Rabu/Jumat, dll)
class RecurringScheduleModel {
  final String id;
  final String classId;
  final String className;
  final String instructorId;
  final String instructorName;
  final String? roomId;
  final String? roomName;
  final List<int> daysOfWeek; // 1=Senin, 2=Selasa, ..., 7=Minggu
  final String startTime; // Format: "HH:mm" (e.g., "09:00")
  final String endTime; // Format: "HH:mm" (e.g., "11:00")
  final DateTime validFrom; // Mulai tanggal berapa
  final DateTime validUntil; // Sampai tanggal berapa
  final String status; // active, inactive, completed
  final DateTime createdAt;
  final DateTime updatedAt;

  RecurringScheduleModel({
    required this.id,
    required this.classId,
    required this.className,
    required this.instructorId,
    required this.instructorName,
    this.roomId,
    this.roomName,
    required this.daysOfWeek,
    required this.startTime,
    required this.endTime,
    required this.validFrom,
    required this.validUntil,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  factory RecurringScheduleModel.fromJson(
      Map<String, dynamic> json, String id) {
    return RecurringScheduleModel(
      id: id,
      classId: json['classId'] ?? '',
      className: json['className'] ?? '',
      instructorId: json['instructorId'] ?? '',
      instructorName: json['instructorName'] ?? '',
      roomId: json['roomId'],
      roomName: json['roomName'],
      daysOfWeek: List<int>.from(json['daysOfWeek'] ?? []),
      startTime: json['startTime'] ?? '',
      endTime: json['endTime'] ?? '',
      validFrom: (json['validFrom'] as Timestamp).toDate(),
      validUntil: (json['validUntil'] as Timestamp).toDate(),
      status: json['status'] ?? 'active',
      createdAt: (json['createdAt'] as Timestamp).toDate(),
      updatedAt: (json['updatedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'classId': classId,
      'className': className,
      'instructorId': instructorId,
      'instructorName': instructorName,
      'roomId': roomId,
      'roomName': roomName,
      'daysOfWeek': daysOfWeek,
      'startTime': startTime,
      'endTime': endTime,
      'validFrom': Timestamp.fromDate(validFrom),
      'validUntil': Timestamp.fromDate(validUntil),
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  bool get isActive => status == 'active';

  /// Get day names in Indonesian
  String getDayNamesIndonesian() {
    const dayNames = {
      1: 'Senin',
      2: 'Selasa',
      3: 'Rabu',
      4: 'Kamis',
      5: 'Jumat',
      6: 'Sabtu',
      7: 'Minggu',
    };
    return daysOfWeek.map((day) => dayNames[day] ?? '').join(', ');
  }

  /// Get day names in English
  String getDayNamesEnglish() {
    const dayNames = {
      1: 'Monday',
      2: 'Tuesday',
      3: 'Wednesday',
      4: 'Thursday',
      5: 'Friday',
      6: 'Saturday',
      7: 'Sunday',
    };
    return daysOfWeek.map((day) => dayNames[day] ?? '').join(', ');
  }

  /// Get days of week as text (short version)
  String get daysOfWeekText {
    const days = ['', 'Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
    return daysOfWeek.map((d) => days[d]).join(', ');
  }

  /// Check if schedule is valid for a specific date
  bool isValidForDate(DateTime date) {
    if (date.isBefore(validFrom) || date.isAfter(validUntil)) {
      return false;
    }
    // DateTime.weekday: 1=Monday, 7=Sunday (same as our daysOfWeek)
    return daysOfWeek.contains(date.weekday);
  }
}
