import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:math';
import '../../models/class_qr_code_model.dart';
import '../../models/recurring_schedule_model.dart';

class ClassQRService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference get _qrCodesCollection =>
      _firestore.collection('class_qr_codes');
  CollectionReference get _settingsCollection =>
      _firestore.collection('qr_settings');

  // Get QR settings
  Future<QRCodeSettings> getQRSettings() async {
    try {
      final doc = await _settingsCollection.doc('default').get();
      if (doc.exists) {
        return QRCodeSettings.fromFirestore(doc);
      }
      // Return default settings if not exists
      return QRCodeSettings(
        id: 'default',
        bufferMinutesBefore: 30,
        bufferMinutesAfter: 0,
        autoGenerate: true,
        updatedAt: DateTime.now(),
        updatedBy: 'system',
      );
    } catch (e) {
      throw Exception('Failed to get QR settings: $e');
    }
  }

  // Update QR settings
  Future<void> updateQRSettings({
    required int bufferMinutesBefore,
    required int bufferMinutesAfter,
    required bool autoGenerate,
    required String updatedBy,
  }) async {
    try {
      final settings = QRCodeSettings(
        id: 'default',
        bufferMinutesBefore: bufferMinutesBefore,
        bufferMinutesAfter: bufferMinutesAfter,
        autoGenerate: autoGenerate,
        updatedAt: DateTime.now(),
        updatedBy: updatedBy,
      );

      await _settingsCollection.doc('default').set(settings.toFirestore());
    } catch (e) {
      throw Exception('Failed to update QR settings: $e');
    }
  }

  // Generate unique QR code data
  String _generateQRCodeData(String classId, DateTime classDate) {
    final random = Random();
    final timestamp = classDate.millisecondsSinceEpoch;
    final randomStr = random.nextInt(999999).toString().padLeft(6, '0');
    return 'CLASS_${classId}_${timestamp}_$randomStr';
  }

  // Generate QR code for a class session
  Future<String> generateQRCodeForClass({
    required String classId,
    required String className,
    required DateTime classDate,
    required DateTime startTime,
    required DateTime endTime,
  }) async {
    try {
      final settings = await getQRSettings();

      // Calculate QR validity period
      final qrValidFrom = startTime.subtract(
        Duration(minutes: settings.bufferMinutesBefore),
      );
      final qrValidUntil = endTime.add(
        Duration(minutes: settings.bufferMinutesAfter),
      );

      // Generate unique QR code data
      final qrCodeData = _generateQRCodeData(classId, classDate);

      final qrCode = ClassQRCodeModel(
        id: '',
        classId: classId,
        className: className,
        classDate: classDate,
        startTime: startTime,
        endTime: endTime,
        qrValidFrom: qrValidFrom,
        qrValidUntil: qrValidUntil,
        qrCodeData: qrCodeData,
        isActive: true,
        createdAt: DateTime.now(),
      );

      final docRef = await _qrCodesCollection.add(qrCode.toFirestore());
      return docRef.id;
    } catch (e) {
      throw Exception('Failed to generate QR code: $e');
    }
  }

  // Get active QR code for a class on specific date
  Future<ClassQRCodeModel?> getActiveQRCodeForClass(
    String classId,
    DateTime date,
  ) async {
    try {
      final startOfDay = DateTime(date.year, date.month, date.day);
      final endOfDay = startOfDay.add(const Duration(days: 1));

      // Query with minimal filters to avoid composite index
      final snapshot = await _qrCodesCollection
          .where('classId', isEqualTo: classId)
          .where('isActive', isEqualTo: true)
          .get();

      // Filter by date in client side
      for (var doc in snapshot.docs) {
        final qrCode = ClassQRCodeModel.fromFirestore(doc);
        if (qrCode.classDate.isAfter(startOfDay) &&
            qrCode.classDate.isBefore(endOfDay)) {
          return qrCode;
        }
      }

      return null;
    } catch (e) {
      throw Exception('Failed to get active QR code: $e');
    }
  }

  // Validate QR code
  Future<Map<String, dynamic>> validateQRCode(String qrCodeData) async {
    try {
      final snapshot = await _qrCodesCollection
          .where('qrCodeData', isEqualTo: qrCodeData)
          .limit(1)
          .get();

      if (snapshot.docs.isEmpty) {
        return {
          'valid': false,
          'message': 'QR Code tidak valid',
        };
      }

      final qrCode = ClassQRCodeModel.fromFirestore(snapshot.docs.first);

      if (!qrCode.isActive) {
        return {
          'valid': false,
          'message': 'QR Code sudah tidak aktif',
        };
      }

      if (!qrCode.isValid) {
        if (qrCode.isExpired) {
          return {
            'valid': false,
            'message': 'QR Code sudah kadaluarsa',
          };
        } else {
          return {
            'valid': false,
            'message': 'QR Code belum berlaku',
          };
        }
      }

      return {
        'valid': true,
        'classId': qrCode.classId,
        'className': qrCode.className,
        'classDate': qrCode.classDate,
        'qrCodeId': qrCode.id,
      };
    } catch (e) {
      throw Exception('Failed to validate QR code: $e');
    }
  }

  // Deactivate QR code
  Future<void> deactivateQRCode(String qrCodeId) async {
    try {
      await _qrCodesCollection.doc(qrCodeId).update({'isActive': false});
    } catch (e) {
      throw Exception('Failed to deactivate QR code: $e');
    }
  }

  // Get all QR codes for a class
  Stream<List<ClassQRCodeModel>> getQRCodesForClass(String classId) {
    return _qrCodesCollection
        .where('classId', isEqualTo: classId)
        .orderBy('classDate', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ClassQRCodeModel.fromFirestore(doc))
            .toList());
  }

  // Auto-generate QR codes for recurring schedule
  Future<void> autoGenerateQRCodesForSchedule(
    RecurringScheduleModel schedule,
    DateTime startDate,
    DateTime endDate,
  ) async {
    try {
      final settings = await getQRSettings();
      if (!settings.autoGenerate) return;

      // Parse start and end times
      final startTimeParts = schedule.startTime.split(':');
      final startHour = int.parse(startTimeParts[0]);
      final startMinute = int.parse(startTimeParts[1]);

      final endTimeParts = schedule.endTime.split(':');
      final endHour = int.parse(endTimeParts[0]);
      final endMinute = int.parse(endTimeParts[1]);

      // Generate QR codes for each class session in the date range
      DateTime currentDate = startDate;
      while (currentDate.isBefore(endDate) ||
          currentDate.isAtSameMomentAs(endDate)) {
        // Check if this day matches the schedule (weekday: 1=Monday, 7=Sunday)
        if (schedule.daysOfWeek.contains(currentDate.weekday)) {
          // Check if date is within schedule validity period
          if (schedule.isValidForDate(currentDate)) {
            // Check if QR code already exists for this date
            final existing = await getActiveQRCodeForClass(
              schedule.classId,
              currentDate,
            );

            if (existing == null) {
              // Create class session times for this date
              final startTime = DateTime(
                currentDate.year,
                currentDate.month,
                currentDate.day,
                startHour,
                startMinute,
              );

              final endTime = DateTime(
                currentDate.year,
                currentDate.month,
                currentDate.day,
                endHour,
                endMinute,
              );

              // Generate QR code
              await generateQRCodeForClass(
                classId: schedule.classId,
                className: schedule.className,
                classDate: currentDate,
                startTime: startTime,
                endTime: endTime,
              );
            }
          }
        }

        currentDate = currentDate.add(const Duration(days: 1));
      }
    } catch (e) {
      throw Exception('Failed to auto-generate QR codes: $e');
    }
  }

  // Clean up expired QR codes (can be run periodically)
  Future<void> cleanupExpiredQRCodes() async {
    try {
      final now = DateTime.now();

      // Get all active QR codes (avoid composite index requirement)
      final snapshot =
          await _qrCodesCollection.where('isActive', isEqualTo: true).get();

      // Filter expired QR codes in client side
      int deactivatedCount = 0;
      for (var doc in snapshot.docs) {
        final qrCode = ClassQRCodeModel.fromFirestore(doc);

        // Check if expired
        if (qrCode.qrValidUntil.isBefore(now)) {
          await doc.reference.update({'isActive': false});
          deactivatedCount++;
        }
      }

      print('Cleanup completed: $deactivatedCount QR codes deactivated');
    } catch (e) {
      throw Exception('Failed to cleanup expired QR codes: $e');
    }
  }

  // Generate QR codes for next N weeks for a recurring schedule
  Future<void> generateQRCodesForNextWeeks(
    RecurringScheduleModel schedule,
    int weeks,
  ) async {
    final startDate = DateTime.now();
    final endDate = startDate.add(Duration(days: weeks * 7));
    await autoGenerateQRCodesForSchedule(schedule, startDate, endDate);
  }

  // Batch generate QR codes for all active recurring schedules
  Future<void> batchGenerateQRCodesForAllSchedules({
    required List<RecurringScheduleModel> schedules,
    int weeksAhead = 2,
  }) async {
    try {
      final startDate = DateTime.now();
      final endDate = startDate.add(Duration(days: weeksAhead * 7));

      for (var schedule in schedules) {
        await autoGenerateQRCodesForSchedule(schedule, startDate, endDate);
      }
    } catch (e) {
      throw Exception('Failed to batch generate QR codes: $e');
    }
  }
}
