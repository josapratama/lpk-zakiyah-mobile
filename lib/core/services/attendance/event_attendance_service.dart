import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/event_attendance_model.dart';
import '../../models/schedule_model.dart';

/// Service for managing event attendance (public/guest attendees)
class EventAttendanceService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Check if QR code is valid for attendance
  /// QR is valid from 30 minutes before start time until end time
  bool isQRCodeValid(ScheduleModel schedule) {
    final now = DateTime.now();

    // Parse start and end times
    final startTimeParts = schedule.startTime.split(':');
    final startHour = int.parse(startTimeParts[0]);
    final startMinute = int.parse(startTimeParts[1]);

    final endTimeParts = schedule.endTime.split(':');
    final endHour = int.parse(endTimeParts[0]);
    final endMinute = int.parse(endTimeParts[1]);

    // Create DateTime for start and end
    final startDateTime = DateTime(
      schedule.date.year,
      schedule.date.month,
      schedule.date.day,
      startHour,
      startMinute,
    );

    final endDateTime = DateTime(
      schedule.date.year,
      schedule.date.month,
      schedule.date.day,
      endHour,
      endMinute,
    );

    // QR valid from 30 minutes before start until end
    final qrValidFrom = startDateTime.subtract(const Duration(minutes: 30));
    final qrValidUntil = endDateTime;

    return now.isAfter(qrValidFrom) && now.isBefore(qrValidUntil);
  }

  /// Get QR validity time range
  Map<String, DateTime> getQRValidityRange(ScheduleModel schedule) {
    final startTimeParts = schedule.startTime.split(':');
    final startHour = int.parse(startTimeParts[0]);
    final startMinute = int.parse(startTimeParts[1]);

    final endTimeParts = schedule.endTime.split(':');
    final endHour = int.parse(endTimeParts[0]);
    final endMinute = int.parse(endTimeParts[1]);

    final startDateTime = DateTime(
      schedule.date.year,
      schedule.date.month,
      schedule.date.day,
      startHour,
      startMinute,
    );

    final endDateTime = DateTime(
      schedule.date.year,
      schedule.date.month,
      schedule.date.day,
      endHour,
      endMinute,
    );

    return {
      'validFrom': startDateTime.subtract(const Duration(minutes: 30)),
      'validUntil': endDateTime,
    };
  }

  /// Record attendance
  Future<String> recordAttendance({
    required String scheduleId,
    required String scheduleName,
    required String fullName,
    required String email,
    required String phoneNumber,
    required String address,
    required String schoolOrigin,
    required String birthPlace,
    required DateTime birthDate,
    String? notes,
  }) async {
    try {
      // Check if already attended
      final existing = await _firestore
          .collection('event_attendances')
          .where('scheduleId', isEqualTo: scheduleId)
          .where('email', isEqualTo: email)
          .get();

      if (existing.docs.isNotEmpty) {
        throw Exception('Email ini sudah melakukan absensi untuk event ini');
      }

      final now = DateTime.now();
      final docRef = _firestore.collection('event_attendances').doc();

      final attendance = EventAttendanceModel(
        id: docRef.id,
        scheduleId: scheduleId,
        scheduleName: scheduleName,
        fullName: fullName,
        email: email,
        phoneNumber: phoneNumber,
        address: address,
        schoolOrigin: schoolOrigin,
        birthPlace: birthPlace,
        birthDate: birthDate,
        attendedAt: now,
        notes: notes,
        certificateEligible: true,
        createdAt: now,
      );

      await docRef.set(attendance.toJson());
      return docRef.id;
    } catch (e) {
      throw Exception('Gagal mencatat kehadiran: $e');
    }
  }

  /// Get all attendances for a schedule
  Stream<List<EventAttendanceModel>> getScheduleAttendances(String scheduleId) {
    return _firestore
        .collection('event_attendances')
        .where('scheduleId', isEqualTo: scheduleId)
        .snapshots()
        .map((snapshot) {
      final attendances = snapshot.docs
          .map((doc) => EventAttendanceModel.fromJson(doc.data(), doc.id))
          .toList();

      // Sort in client-side to avoid index requirement
      attendances.sort((a, b) => b.attendedAt.compareTo(a.attendedAt));

      return attendances;
    });
  }

  /// Get attendance count for a schedule
  Future<int> getAttendanceCount(String scheduleId) async {
    try {
      final snapshot = await _firestore
          .collection('event_attendances')
          .where('scheduleId', isEqualTo: scheduleId)
          .get();
      return snapshot.docs.length;
    } catch (e) {
      throw Exception('Gagal menghitung kehadiran: $e');
    }
  }

  /// Check if email already attended
  Future<bool> hasAttended(String scheduleId, String email) async {
    try {
      final snapshot = await _firestore
          .collection('event_attendances')
          .where('scheduleId', isEqualTo: scheduleId)
          .where('email', isEqualTo: email)
          .get();
      return snapshot.docs.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  /// Get attendance by ID
  Future<EventAttendanceModel?> getAttendanceById(String attendanceId) async {
    try {
      final doc = await _firestore
          .collection('event_attendances')
          .doc(attendanceId)
          .get();
      if (!doc.exists) return null;
      return EventAttendanceModel.fromJson(doc.data()!, attendanceId);
    } catch (e) {
      throw Exception('Gagal mengambil data kehadiran: $e');
    }
  }

  /// Delete attendance
  Future<void> deleteAttendance(String attendanceId) async {
    try {
      await _firestore
          .collection('event_attendances')
          .doc(attendanceId)
          .delete();
    } catch (e) {
      throw Exception('Gagal menghapus kehadiran: $e');
    }
  }

  /// Export attendances to list (for certificate generation)
  Future<List<EventAttendanceModel>> exportAttendances(
      String scheduleId) async {
    try {
      final snapshot = await _firestore
          .collection('event_attendances')
          .where('scheduleId', isEqualTo: scheduleId)
          .where('certificateEligible', isEqualTo: true)
          .get();

      final attendances = snapshot.docs
          .map((doc) => EventAttendanceModel.fromJson(doc.data(), doc.id))
          .toList();

      // Sort by name in client-side to avoid index requirement
      attendances.sort((a, b) => a.fullName.compareTo(b.fullName));

      return attendances;
    } catch (e) {
      throw Exception('Gagal export kehadiran: $e');
    }
  }
}
