import 'package:cloud_firestore/cloud_firestore.dart';

/// Simple notification service using Firestore
/// For production, use Firebase Cloud Messaging (FCM)
class NotificationService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference get _notificationsCollection =>
      _firestore.collection('notifications');

  // Send notification to user
  Future<void> sendNotification({
    required String userId,
    required String title,
    required String body,
    String? type,
    Map<String, dynamic>? data,
  }) async {
    try {
      await _notificationsCollection.add({
        'userId': userId,
        'title': title,
        'body': body,
        'type': type ?? 'general',
        'data': data,
        'isRead': false,
        'createdAt': Timestamp.fromDate(DateTime.now()),
      });
    } catch (e) {
      throw Exception('Failed to send notification: $e');
    }
  }

  // Send notification to multiple users
  Future<void> sendBulkNotifications({
    required List<String> userIds,
    required String title,
    required String body,
    String? type,
    Map<String, dynamic>? data,
  }) async {
    try {
      final batch = _firestore.batch();
      final now = Timestamp.fromDate(DateTime.now());

      for (var userId in userIds) {
        final docRef = _notificationsCollection.doc();
        batch.set(docRef, {
          'userId': userId,
          'title': title,
          'body': body,
          'type': type ?? 'general',
          'data': data,
          'isRead': false,
          'createdAt': now,
        });
      }

      await batch.commit();
    } catch (e) {
      throw Exception('Failed to send bulk notifications: $e');
    }
  }

  // Get user notifications
  Stream<List<Map<String, dynamic>>> getUserNotifications(String userId) {
    return _notificationsCollection
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .limit(50)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => {
                  'id': doc.id,
                  ...doc.data() as Map<String, dynamic>,
                })
            .toList());
  }

  // Mark notification as read
  Future<void> markAsRead(String notificationId) async {
    try {
      await _notificationsCollection.doc(notificationId).update({
        'isRead': true,
        'readAt': Timestamp.fromDate(DateTime.now()),
      });
    } catch (e) {
      throw Exception('Failed to mark as read: $e');
    }
  }

  // Mark all notifications as read
  Future<void> markAllAsRead(String userId) async {
    try {
      final snapshot = await _notificationsCollection
          .where('userId', isEqualTo: userId)
          .where('isRead', isEqualTo: false)
          .get();

      final batch = _firestore.batch();
      final now = Timestamp.fromDate(DateTime.now());

      for (var doc in snapshot.docs) {
        batch.update(doc.reference, {
          'isRead': true,
          'readAt': now,
        });
      }

      await batch.commit();
    } catch (e) {
      throw Exception('Failed to mark all as read: $e');
    }
  }

  // Get unread count
  Future<int> getUnreadCount(String userId) async {
    try {
      final snapshot = await _notificationsCollection
          .where('userId', isEqualTo: userId)
          .where('isRead', isEqualTo: false)
          .count()
          .get();

      return snapshot.count ?? 0;
    } catch (e) {
      return 0;
    }
  }

  // Delete notification
  Future<void> deleteNotification(String notificationId) async {
    try {
      await _notificationsCollection.doc(notificationId).delete();
    } catch (e) {
      throw Exception('Failed to delete notification: $e');
    }
  }

  // Notification helpers for specific events

  // QR Code generated notification
  Future<void> notifyQRCodeGenerated({
    required String instructorId,
    required String className,
    required DateTime classDate,
  }) async {
    await sendNotification(
      userId: instructorId,
      title: 'QR Code Dibuat',
      body: 'QR code untuk kelas $className telah dibuat',
      type: 'qr_generated',
      data: {
        'className': className,
        'classDate': classDate.toIso8601String(),
      },
    );
  }

  // Absence request submitted notification
  Future<void> notifyAbsenceRequestSubmitted({
    required String instructorId,
    required String studentName,
    required String className,
  }) async {
    await sendNotification(
      userId: instructorId,
      title: 'Permohonan Izin Baru',
      body: '$studentName mengajukan izin untuk kelas $className',
      type: 'absence_request',
      data: {
        'studentName': studentName,
        'className': className,
      },
    );
  }

  // Absence request approved notification
  Future<void> notifyAbsenceRequestApproved({
    required String studentId,
    required String className,
    required String instructorName,
  }) async {
    await sendNotification(
      userId: studentId,
      title: 'Izin Disetujui',
      body: 'Permohonan izin Anda untuk kelas $className telah disetujui',
      type: 'absence_approved',
      data: {
        'className': className,
        'instructorName': instructorName,
      },
    );
  }

  // Absence request rejected notification
  Future<void> notifyAbsenceRequestRejected({
    required String studentId,
    required String className,
    required String instructorName,
    String? reason,
  }) async {
    await sendNotification(
      userId: studentId,
      title: 'Izin Ditolak',
      body:
          'Permohonan izin Anda untuk kelas $className ditolak${reason != null ? ": $reason" : ""}',
      type: 'absence_rejected',
      data: {
        'className': className,
        'instructorName': instructorName,
        'reason': reason,
      },
    );
  }

  // Attendance reminder notification
  Future<void> notifyAttendanceReminder({
    required List<String> studentIds,
    required String className,
    required DateTime classTime,
  }) async {
    await sendBulkNotifications(
      userIds: studentIds,
      title: 'Reminder Presensi',
      body: 'Jangan lupa presensi untuk kelas $className',
      type: 'attendance_reminder',
      data: {
        'className': className,
        'classTime': classTime.toIso8601String(),
      },
    );
  }
}
