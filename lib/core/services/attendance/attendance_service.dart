import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/attendance_model.dart';

class AttendanceService {
  final CollectionReference _attendanceCollection =
      FirebaseFirestore.instance.collection('attendance');
  final CollectionReference _qrCodesCollection =
      FirebaseFirestore.instance.collection('qr_codes');

  // ==================== QR CODE MANAGEMENT ====================

  // Generate QR Code (Admin only)
  Future<String> generateQRCode({
    required String title,
    required DateTime validFrom,
    required DateTime validUntil,
    required String adminId,
  }) async {
    try {
      // Generate unique code
      final code = 'LPK_${DateTime.now().millisecondsSinceEpoch}';

      final qrCode = QRCodeModel(
        id: '',
        code: code,
        title: title,
        validFrom: validFrom,
        validUntil: validUntil,
        isActive: true,
        createdBy: adminId,
        createdAt: DateTime.now(),
      );

      await _qrCodesCollection.add(qrCode.toFirestore());

      // Return the generated code
      return code;
    } catch (e) {
      throw Exception('Failed to generate QR Code: $e');
    }
  }

  // Get QR Code by code string
  Future<QRCodeModel?> getQRCodeByCode(String code) async {
    try {
      final querySnapshot = await _qrCodesCollection
          .where('code', isEqualTo: code)
          .limit(1)
          .get();

      if (querySnapshot.docs.isEmpty) return null;

      return QRCodeModel.fromFirestore(querySnapshot.docs.first);
    } catch (e) {
      throw Exception('Failed to get QR Code: $e');
    }
  }

  // Get active QR Codes
  Stream<List<QRCodeModel>> getActiveQRCodes() {
    return _qrCodesCollection
        .where('isActive', isEqualTo: true)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => QRCodeModel.fromFirestore(doc))
            .toList());
  }

  // Deactivate QR Code
  Future<void> deactivateQRCode(String qrCodeId) async {
    try {
      await _qrCodesCollection.doc(qrCodeId).update({'isActive': false});
    } catch (e) {
      throw Exception('Failed to deactivate QR Code: $e');
    }
  }

  // ==================== ATTENDANCE MANAGEMENT ====================

  // Check in (Scan QR Code)
  Future<void> checkIn({
    required String userId,
    required String userName,
    required String userEmail,
    required String qrCodeId,
    String? notes,
    String? photoUrl,
    GeoPoint? location,
  }) async {
    try {
      // Check if already checked in today
      final today = DateTime.now();

      // SIMPLEST query - only where, no orderBy to avoid index requirement
      final existingAttendance =
          await _attendanceCollection.where('userId', isEqualTo: userId).get();

      // Check manually if any record is from today
      for (var doc in existingAttendance.docs) {
        final data = doc.data() as Map<String, dynamic>;
        final checkInTime = (data['checkInTime'] as Timestamp).toDate();

        // Check if same day
        if (checkInTime.year == today.year &&
            checkInTime.month == today.month &&
            checkInTime.day == today.day) {
          throw Exception('Anda sudah absen hari ini');
        }
      }

      // Determine status based on time
      final now = DateTime.now();
      final hour = now.hour;
      String status = 'hadir';

      // Example: Late if after 8 AM
      if (hour >= 8) {
        status = 'terlambat';
      }

      final attendance = AttendanceModel(
        id: '',
        userId: userId,
        userName: userName,
        userEmail: userEmail,
        checkInTime: now,
        status: status,
        notes: notes,
        photoUrl: photoUrl,
        location: location,
        qrCodeId: qrCodeId,
      );

      await _attendanceCollection.add(attendance.toFirestore());
    } catch (e) {
      throw Exception('Failed to check in: $e');
    }
  }

  // Get user attendance history
  Stream<List<AttendanceModel>> getUserAttendance(String userId) {
    return _attendanceCollection
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
      final attendances = snapshot.docs
          .map((doc) => AttendanceModel.fromFirestore(doc))
          .toList();

      // Sort in client side to avoid index requirement
      attendances.sort((a, b) => b.checkInTime.compareTo(a.checkInTime));

      return attendances;
    });
  }

  // Get today's attendance (for admin)
  Stream<List<AttendanceModel>> getTodayAttendance() {
    return _attendanceCollection.snapshots().map((snapshot) {
      final today = DateTime.now();

      // Get all and filter + sort in client side
      final attendances = snapshot.docs
          .map((doc) => AttendanceModel.fromFirestore(doc))
          .where((attendance) {
        return attendance.checkInTime.year == today.year &&
            attendance.checkInTime.month == today.month &&
            attendance.checkInTime.day == today.day;
      }).toList();

      // Sort by checkInTime descending
      attendances.sort((a, b) => b.checkInTime.compareTo(a.checkInTime));

      return attendances;
    });
  }

  // Get attendance by specific date (for admin)
  Stream<List<AttendanceModel>> getAttendanceByDate(DateTime date) {
    return _attendanceCollection.snapshots().map((snapshot) {
      // Get all and filter + sort in client side
      final attendances = snapshot.docs
          .map((doc) => AttendanceModel.fromFirestore(doc))
          .where((attendance) {
        return attendance.checkInTime.year == date.year &&
            attendance.checkInTime.month == date.month &&
            attendance.checkInTime.day == date.day;
      }).toList();

      // Sort by checkInTime ascending
      attendances.sort((a, b) => a.checkInTime.compareTo(b.checkInTime));

      return attendances;
    });
  }

  // Get attendance statistics
  Future<Map<String, dynamic>> getAttendanceStats(String userId) async {
    try {
      final snapshot =
          await _attendanceCollection.where('userId', isEqualTo: userId).get();

      final total = snapshot.docs.length;
      final hadir =
          snapshot.docs.where((doc) => doc['status'] == 'hadir').length;
      final terlambat =
          snapshot.docs.where((doc) => doc['status'] == 'terlambat').length;
      final izin = snapshot.docs.where((doc) => doc['status'] == 'izin').length;
      final sakit =
          snapshot.docs.where((doc) => doc['status'] == 'sakit').length;

      final percentage = total > 0 ? ((hadir / total) * 100).toInt() : 0;

      return {
        'total': total,
        'hadir': hadir,
        'terlambat': terlambat,
        'izin': izin,
        'sakit': sakit,
        'percentage': percentage,
      };
    } catch (e) {
      throw Exception('Failed to get attendance stats: $e');
    }
  }

  // Check if user has checked in today
  Future<bool> hasCheckedInToday(String userId) async {
    try {
      final today = DateTime.now();

      // SIMPLEST query - only where, no orderBy
      final snapshot =
          await _attendanceCollection.where('userId', isEqualTo: userId).get();

      // Check manually if any record is from today
      for (var doc in snapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;
        final checkInTime = (data['checkInTime'] as Timestamp).toDate();

        // Check if same day
        if (checkInTime.year == today.year &&
            checkInTime.month == today.month &&
            checkInTime.day == today.day) {
          return true;
        }
      }

      return false;
    } catch (e) {
      return false;
    }
  }

  // Record class attendance (for class QR code system)
  Future<void> recordClassAttendance({
    required String userId,
    required String userName,
    required String userEmail,
    required String classId,
    required String className,
    required String qrCodeId,
    required DateTime classDate,
  }) async {
    try {
      // Check if already attended this class session
      final existingAttendance = await _attendanceCollection
          .where('userId', isEqualTo: userId)
          .where('qrCodeId', isEqualTo: qrCodeId)
          .limit(1)
          .get();

      if (existingAttendance.docs.isNotEmpty) {
        throw Exception('Anda sudah presensi untuk kelas ini');
      }

      // Record attendance
      final now = DateTime.now();
      await _attendanceCollection.add({
        'userId': userId,
        'userName': userName,
        'userEmail': userEmail,
        'classId': classId,
        'className': className,
        'qrCodeId': qrCodeId,
        'classDate': Timestamp.fromDate(classDate),
        'checkInTime': Timestamp.fromDate(now),
        'status': 'hadir',
        'createdAt': Timestamp.fromDate(now),
      });
    } catch (e) {
      throw Exception('Failed to record class attendance: $e');
    }
  }
}
