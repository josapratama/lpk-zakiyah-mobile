import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/recurring_schedule_model.dart';

class RecurringScheduleService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'recurring_schedules';

  /// Create recurring schedule
  Future<String> createRecurringSchedule({
    required String classId,
    required String className,
    required String instructorId,
    required String instructorName,
    String? roomId,
    String? roomName,
    required List<int> daysOfWeek,
    required String startTime,
    required String endTime,
    required DateTime validFrom,
    required DateTime validUntil,
  }) async {
    try {
      final now = DateTime.now();
      final docRef = await _firestore.collection(_collection).add({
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
        'status': 'active',
        'createdAt': Timestamp.fromDate(now),
        'updatedAt': Timestamp.fromDate(now),
      });

      return docRef.id;
    } catch (e) {
      throw Exception('Failed to create recurring schedule: $e');
    }
  }

  /// Update recurring schedule
  Future<void> updateRecurringSchedule({
    required String scheduleId,
    required String classId,
    required String className,
    required String instructorId,
    required String instructorName,
    String? roomId,
    String? roomName,
    required List<int> daysOfWeek,
    required String startTime,
    required String endTime,
    required DateTime validFrom,
    required DateTime validUntil,
  }) async {
    try {
      await _firestore.collection(_collection).doc(scheduleId).update({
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
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });
    } catch (e) {
      throw Exception('Failed to update recurring schedule: $e');
    }
  }

  /// Delete recurring schedule
  Future<void> deleteRecurringSchedule(String scheduleId) async {
    try {
      await _firestore.collection(_collection).doc(scheduleId).delete();
    } catch (e) {
      throw Exception('Failed to delete recurring schedule: $e');
    }
  }

  /// Get schedule by ID
  Future<RecurringScheduleModel?> getScheduleById(String scheduleId) async {
    try {
      final doc =
          await _firestore.collection(_collection).doc(scheduleId).get();
      if (!doc.exists) return null;
      return RecurringScheduleModel.fromJson(doc.data()!, doc.id);
    } catch (e) {
      throw Exception('Failed to get schedule: $e');
    }
  }

  /// Get all recurring schedules
  Stream<List<RecurringScheduleModel>> getAllRecurringSchedules() {
    return _firestore
        .collection(_collection)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => RecurringScheduleModel.fromJson(doc.data(), doc.id))
          .toList();
    });
  }

  /// Get active recurring schedules
  Stream<List<RecurringScheduleModel>> getActiveRecurringSchedules() {
    return _firestore
        .collection(_collection)
        .where('status', isEqualTo: 'active')
        .orderBy('validFrom')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => RecurringScheduleModel.fromJson(doc.data(), doc.id))
          .toList();
    });
  }

  /// Get recurring schedules by class
  Stream<List<RecurringScheduleModel>> getRecurringSchedulesByClass(
      String classId) {
    return _firestore
        .collection(_collection)
        .where('classId', isEqualTo: classId)
        .snapshots()
        .map((snapshot) {
      // Get all and sort in client side to avoid index requirement
      final schedules = snapshot.docs
          .map((doc) => RecurringScheduleModel.fromJson(doc.data(), doc.id))
          .toList();

      // Sort by validFrom
      schedules.sort((a, b) => a.validFrom.compareTo(b.validFrom));

      return schedules;
    });
  }

  /// Alias for getRecurringSchedulesByClass
  Stream<List<RecurringScheduleModel>> getSchedulesByClass(String classId) {
    return getRecurringSchedulesByClass(classId);
  }

  /// Get schedules for specific date
  Future<List<RecurringScheduleModel>> getSchedulesForDate(
      DateTime date) async {
    try {
      final snapshot = await _firestore
          .collection(_collection)
          .where('status', isEqualTo: 'active')
          .where('validFrom', isLessThanOrEqualTo: Timestamp.fromDate(date))
          .where('validUntil', isGreaterThanOrEqualTo: Timestamp.fromDate(date))
          .get();

      final schedules = snapshot.docs
          .map((doc) => RecurringScheduleModel.fromJson(doc.data(), doc.id))
          .where((schedule) => schedule.isValidForDate(date))
          .toList();

      // Sort by start time
      schedules.sort((a, b) => a.startTime.compareTo(b.startTime));

      return schedules;
    } catch (e) {
      throw Exception('Failed to get schedules for date: $e');
    }
  }

  /// Get schedules for date range
  Future<Map<DateTime, List<RecurringScheduleModel>>> getSchedulesForDateRange(
    DateTime startDate,
    DateTime endDate,
  ) async {
    try {
      final snapshot = await _firestore
          .collection(_collection)
          .where('status', isEqualTo: 'active')
          .get();

      final schedules = snapshot.docs
          .map((doc) => RecurringScheduleModel.fromJson(doc.data(), doc.id))
          .toList();

      final Map<DateTime, List<RecurringScheduleModel>> result = {};

      // Iterate through each date in range
      DateTime currentDate = startDate;
      while (currentDate.isBefore(endDate) ||
          currentDate.isAtSameMomentAs(endDate)) {
        final daySchedules = schedules
            .where((schedule) => schedule.isValidForDate(currentDate))
            .toList();

        if (daySchedules.isNotEmpty) {
          // Sort by start time
          daySchedules.sort((a, b) => a.startTime.compareTo(b.startTime));
          result[currentDate] = daySchedules;
        }

        currentDate = currentDate.add(const Duration(days: 1));
      }

      return result;
    } catch (e) {
      throw Exception('Failed to get schedules for date range: $e');
    }
  }

  /// Update schedule status
  Future<void> updateScheduleStatus(String scheduleId, String status) async {
    try {
      await _firestore.collection(_collection).doc(scheduleId).update({
        'status': status,
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });
    } catch (e) {
      throw Exception('Failed to update schedule status: $e');
    }
  }

  /// Check for schedule conflicts
  Future<bool> hasConflict({
    required String? roomId,
    required List<int> daysOfWeek,
    required String startTime,
    required String endTime,
    required DateTime validFrom,
    required DateTime validUntil,
    String? excludeScheduleId,
  }) async {
    try {
      if (roomId == null) return false; // No room, no conflict

      var query = _firestore
          .collection(_collection)
          .where('roomId', isEqualTo: roomId)
          .where('status', isEqualTo: 'active');

      final snapshot = await query.get();

      for (var doc in snapshot.docs) {
        if (excludeScheduleId != null && doc.id == excludeScheduleId) {
          continue; // Skip current schedule when updating
        }

        final schedule = RecurringScheduleModel.fromJson(doc.data(), doc.id);

        // Check if date ranges overlap
        if (!(validUntil.isBefore(schedule.validFrom) ||
            validFrom.isAfter(schedule.validUntil))) {
          // Check if days overlap
          final daysOverlap =
              daysOfWeek.any((day) => schedule.daysOfWeek.contains(day));

          if (daysOverlap) {
            // Check if time overlaps
            if (_timeOverlaps(
                startTime, endTime, schedule.startTime, schedule.endTime)) {
              return true; // Conflict found
            }
          }
        }
      }

      return false; // No conflict
    } catch (e) {
      throw Exception('Failed to check schedule conflict: $e');
    }
  }

  /// Check if two time ranges overlap
  bool _timeOverlaps(String start1, String end1, String start2, String end2) {
    final s1 = _timeToMinutes(start1);
    final e1 = _timeToMinutes(end1);
    final s2 = _timeToMinutes(start2);
    final e2 = _timeToMinutes(end2);

    return (s1 < e2 && e1 > s2);
  }

  /// Convert time string to minutes
  int _timeToMinutes(String time) {
    final parts = time.split(':');
    return int.parse(parts[0]) * 60 + int.parse(parts[1]);
  }
}
