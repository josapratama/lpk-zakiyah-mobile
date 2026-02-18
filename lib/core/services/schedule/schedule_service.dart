import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/schedule_model.dart';

/// Service untuk mengelola Class Schedules
class ScheduleService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ========== CRUD Operations ==========

  /// Create new schedule
  Future<String> createSchedule({
    required String title,
    required String description,
    required String instructor,
    required String instructorId,
    required DateTime date,
    required String startTime,
    required String endTime,
    required String location,
    required String type,
    required int maxParticipants,
    required String createdBy,
    String? meetingLink,
    List<String>? initialParticipants,
  }) async {
    try {
      final now = DateTime.now();
      final docRef = _firestore.collection('schedules').doc();

      await docRef.set({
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
        'participants': initialParticipants ?? [],
        'maxParticipants': maxParticipants,
        'status': 'scheduled',
        'cancellationReason': null,
        'createdBy': createdBy,
        'createdAt': Timestamp.fromDate(now),
        'updatedAt': Timestamp.fromDate(now),
      });

      return docRef.id;
    } catch (e) {
      throw Exception('Gagal membuat schedule: $e');
    }
  }

  /// Update schedule
  Future<void> updateSchedule(
      String scheduleId, Map<String, dynamic> updates) async {
    try {
      // Convert DateTime to Timestamp if present
      if (updates.containsKey('date') && updates['date'] is DateTime) {
        updates['date'] = Timestamp.fromDate(updates['date']);
      }

      updates['updatedAt'] = Timestamp.fromDate(DateTime.now());
      await _firestore.collection('schedules').doc(scheduleId).update(updates);
    } catch (e) {
      throw Exception('Gagal update schedule: $e');
    }
  }

  /// Delete schedule
  Future<void> deleteSchedule(String scheduleId) async {
    try {
      await _firestore.collection('schedules').doc(scheduleId).delete();
    } catch (e) {
      throw Exception('Gagal menghapus schedule: $e');
    }
  }

  // ========== Status Management ==========

  /// Cancel schedule
  Future<void> cancelSchedule(String scheduleId, String reason) async {
    try {
      await _firestore.collection('schedules').doc(scheduleId).update({
        'status': 'cancelled',
        'cancellationReason': reason,
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });
    } catch (e) {
      throw Exception('Gagal cancel schedule: $e');
    }
  }

  /// Complete schedule
  Future<void> completeSchedule(String scheduleId) async {
    try {
      await _firestore.collection('schedules').doc(scheduleId).update({
        'status': 'completed',
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });
    } catch (e) {
      throw Exception('Gagal complete schedule: $e');
    }
  }

  /// Validate status transition
  bool canTransitionStatus(String currentStatus, String newStatus) {
    // Valid transitions:
    // scheduled -> ongoing, completed, cancelled
    // ongoing -> completed, cancelled
    // completed -> (no transitions)
    // cancelled -> (no transitions)

    if (currentStatus == 'scheduled') {
      return ['ongoing', 'completed', 'cancelled'].contains(newStatus);
    } else if (currentStatus == 'ongoing') {
      return ['completed', 'cancelled'].contains(newStatus);
    }
    return false;
  }

  // ========== Participant Management ==========

  /// Add participant to schedule
  Future<void> addParticipant(String scheduleId, String userId) async {
    try {
      // Check if schedule is full
      final schedule = await getScheduleById(scheduleId);
      if (schedule == null) {
        throw Exception('Schedule tidak ditemukan');
      }

      if (schedule.isFull) {
        throw Exception('Schedule sudah penuh');
      }

      // Add participant
      await _firestore.collection('schedules').doc(scheduleId).update({
        'participants': FieldValue.arrayUnion([userId]),
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });
    } catch (e) {
      throw Exception('Gagal menambah participant: $e');
    }
  }

  /// Remove participant from schedule
  Future<void> removeParticipant(String scheduleId, String userId) async {
    try {
      await _firestore.collection('schedules').doc(scheduleId).update({
        'participants': FieldValue.arrayRemove([userId]),
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });
    } catch (e) {
      throw Exception('Gagal menghapus participant: $e');
    }
  }

  /// Get participants list
  Future<List<String>> getParticipants(String scheduleId) async {
    try {
      final doc =
          await _firestore.collection('schedules').doc(scheduleId).get();
      if (!doc.exists) {
        return [];
      }
      return List<String>.from(doc.data()?['participants'] ?? []);
    } catch (e) {
      throw Exception('Gagal mengambil participants: $e');
    }
  }

  // ========== Query Methods ==========

  /// Get all schedules (for admin)
  Stream<List<ScheduleModel>> getAllSchedules() {
    return _firestore.collection('schedules').snapshots().map((snapshot) {
      final schedules = snapshot.docs
          .map((doc) => ScheduleModel.fromJson(doc.data(), doc.id))
          .toList();

      // Sort by date ascending (earliest first)
      schedules.sort((a, b) => a.date.compareTo(b.date));
      return schedules;
    });
  }

  /// Get upcoming schedules
  Stream<List<ScheduleModel>> getUpcomingSchedules() {
    final now = DateTime.now();

    return _firestore
        .collection('schedules')
        .where('status', isEqualTo: 'scheduled')
        .snapshots()
        .map((snapshot) {
      final schedules = snapshot.docs
          .map((doc) => ScheduleModel.fromJson(doc.data(), doc.id))
          .where((schedule) => schedule.date.isAfter(now))
          .toList();

      // Sort by date ascending (earliest first)
      schedules.sort((a, b) => a.date.compareTo(b.date));
      return schedules;
    });
  }

  /// Get user's schedules (where user is participant)
  Stream<List<ScheduleModel>> getUserSchedules(String userId) {
    return _firestore
        .collection('schedules')
        .where('participants', arrayContains: userId)
        .snapshots()
        .map((snapshot) {
      final schedules = snapshot.docs
          .map((doc) => ScheduleModel.fromJson(doc.data(), doc.id))
          .toList();

      // Sort by date ascending (earliest first)
      schedules.sort((a, b) => a.date.compareTo(b.date));
      return schedules;
    });
  }

  /// Get schedules by date
  Stream<List<ScheduleModel>> getSchedulesByDate(DateTime date) {
    // Get start and end of day
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = DateTime(date.year, date.month, date.day, 23, 59, 59);

    return _firestore.collection('schedules').snapshots().map((snapshot) {
      final schedules = snapshot.docs
          .map((doc) => ScheduleModel.fromJson(doc.data(), doc.id))
          .where((schedule) =>
              schedule.date.isAfter(startOfDay) &&
              schedule.date.isBefore(endOfDay))
          .toList();

      // Sort by startTime
      schedules.sort((a, b) => a.startTime.compareTo(b.startTime));
      return schedules;
    });
  }

  /// Get single schedule by ID
  Future<ScheduleModel?> getScheduleById(String scheduleId) async {
    try {
      final doc =
          await _firestore.collection('schedules').doc(scheduleId).get();
      if (!doc.exists) {
        return null;
      }
      return ScheduleModel.fromJson(doc.data()!, scheduleId);
    } catch (e) {
      throw Exception('Gagal mengambil schedule: $e');
    }
  }

  /// Get today's schedules
  Stream<List<ScheduleModel>> getTodaySchedules() {
    return getSchedulesByDate(DateTime.now());
  }

  /// Get this week's schedules
  Stream<List<ScheduleModel>> getThisWeekSchedules() {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final endOfWeek = startOfWeek.add(const Duration(days: 6));

    return _firestore.collection('schedules').snapshots().map((snapshot) {
      final schedules = snapshot.docs
          .map((doc) => ScheduleModel.fromJson(doc.data(), doc.id))
          .where((schedule) =>
              schedule.date.isAfter(startOfWeek) &&
              schedule.date.isBefore(endOfWeek))
          .toList();

      // Sort by date ascending
      schedules.sort((a, b) => a.date.compareTo(b.date));
      return schedules;
    });
  }

  /// Get schedule statistics
  Future<Map<String, int>> getScheduleStatistics() async {
    try {
      final allSchedules = await _firestore.collection('schedules').get();

      int totalSchedules = allSchedules.docs.length;
      int scheduledCount = 0;
      int ongoingCount = 0;
      int completedCount = 0;
      int cancelledCount = 0;
      int upcomingCount = 0;

      final now = DateTime.now();

      for (var doc in allSchedules.docs) {
        final schedule = ScheduleModel.fromJson(doc.data(), doc.id);

        // Count by status
        if (schedule.status == 'scheduled') scheduledCount++;
        if (schedule.status == 'ongoing') ongoingCount++;
        if (schedule.status == 'completed') completedCount++;
        if (schedule.status == 'cancelled') cancelledCount++;

        // Count upcoming
        if (schedule.isUpcoming) upcomingCount++;
      }

      return {
        'total': totalSchedules,
        'scheduled': scheduledCount,
        'ongoing': ongoingCount,
        'completed': completedCount,
        'cancelled': cancelledCount,
        'upcoming': upcomingCount,
      };
    } catch (e) {
      throw Exception('Gagal mengambil statistik schedule: $e');
    }
  }
}
