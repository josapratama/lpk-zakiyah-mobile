import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/absence_request_model.dart';
import '../firebase/storage_service.dart';
import 'dart:io';

class AbsenceRequestService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final StorageService _storageService = StorageService();

  CollectionReference get _absenceRequestsCollection =>
      _firestore.collection('absence_requests');

  // Submit absence request
  Future<String> submitAbsenceRequest({
    required String studentId,
    required String studentName,
    required String classId,
    required String className,
    required DateTime absenceDate,
    required String reason,
    required String description,
    File? proofImage,
  }) async {
    try {
      String? imageUrl;

      // Upload proof image if provided
      if (proofImage != null) {
        imageUrl = await _storageService.uploadFile(
          file: proofImage,
          path:
              'absence_proofs/$studentId/${DateTime.now().millisecondsSinceEpoch}',
        );
      }

      final request = AbsenceRequestModel(
        id: '',
        studentId: studentId,
        studentName: studentName,
        classId: classId,
        className: className,
        absenceDate: absenceDate,
        reason: reason,
        description: description,
        proofImageUrl: imageUrl,
        status: 'pending',
        createdAt: DateTime.now(),
      );

      final docRef =
          await _absenceRequestsCollection.add(request.toFirestore());
      return docRef.id;
    } catch (e) {
      throw Exception('Failed to submit absence request: $e');
    }
  }

  // Get absence requests for student
  Stream<List<AbsenceRequestModel>> getStudentAbsenceRequests(
      String studentId) {
    return _absenceRequestsCollection
        .where('studentId', isEqualTo: studentId)
        .orderBy('absenceDate', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => AbsenceRequestModel.fromFirestore(doc))
            .toList());
  }

  // Get pending absence requests for instructor's classes
  Stream<List<AbsenceRequestModel>> getPendingAbsenceRequestsForInstructor(
      List<String> classIds) {
    if (classIds.isEmpty) {
      return Stream.value([]);
    }

    // Query without orderBy to avoid composite index requirement
    // We'll sort in client side
    return _absenceRequestsCollection
        .where('classId', whereIn: classIds)
        .where('status', isEqualTo: 'pending')
        .snapshots()
        .map((snapshot) {
      final requests = snapshot.docs
          .map((doc) => AbsenceRequestModel.fromFirestore(doc))
          .toList();

      // Sort by createdAt descending in client side
      requests.sort((a, b) => b.createdAt.compareTo(a.createdAt));

      return requests;
    });
  }

  // Get all absence requests for a class
  Stream<List<AbsenceRequestModel>> getClassAbsenceRequests(String classId) {
    return _absenceRequestsCollection
        .where('classId', isEqualTo: classId)
        .orderBy('absenceDate', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => AbsenceRequestModel.fromFirestore(doc))
            .toList());
  }

  // Approve absence request
  Future<void> approveAbsenceRequest({
    required String requestId,
    required String reviewedBy,
    required String reviewedByName,
    String? reviewNote,
  }) async {
    try {
      await _absenceRequestsCollection.doc(requestId).update({
        'status': 'approved',
        'reviewedBy': reviewedBy,
        'reviewedByName': reviewedByName,
        'reviewedAt': Timestamp.fromDate(DateTime.now()),
        'reviewNote': reviewNote,
      });
    } catch (e) {
      throw Exception('Failed to approve absence request: $e');
    }
  }

  // Reject absence request
  Future<void> rejectAbsenceRequest({
    required String requestId,
    required String reviewedBy,
    required String reviewedByName,
    required String reviewNote,
  }) async {
    try {
      await _absenceRequestsCollection.doc(requestId).update({
        'status': 'rejected',
        'reviewedBy': reviewedBy,
        'reviewedByName': reviewedByName,
        'reviewedAt': Timestamp.fromDate(DateTime.now()),
        'reviewNote': reviewNote,
      });
    } catch (e) {
      throw Exception('Failed to reject absence request: $e');
    }
  }

  // Get absence request by ID
  Future<AbsenceRequestModel?> getAbsenceRequestById(String requestId) async {
    try {
      final doc = await _absenceRequestsCollection.doc(requestId).get();
      if (doc.exists) {
        return AbsenceRequestModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get absence request: $e');
    }
  }

  // Check if student has pending request for date
  Future<bool> hasPendingRequestForDate(String studentId, DateTime date) async {
    try {
      final startOfDay = DateTime(date.year, date.month, date.day);
      final endOfDay = startOfDay.add(const Duration(days: 1));

      final snapshot = await _absenceRequestsCollection
          .where('studentId', isEqualTo: studentId)
          .where('absenceDate',
              isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
          .where('absenceDate', isLessThan: Timestamp.fromDate(endOfDay))
          .where('status', isEqualTo: 'pending')
          .limit(1)
          .get();

      return snapshot.docs.isNotEmpty;
    } catch (e) {
      throw Exception('Failed to check pending request: $e');
    }
  }

  // Get statistics for instructor
  Future<Map<String, int>> getAbsenceStatistics(List<String> classIds) async {
    try {
      if (classIds.isEmpty) {
        return {
          'pending': 0,
          'approved': 0,
          'rejected': 0,
          'total': 0,
        };
      }

      final snapshot = await _absenceRequestsCollection
          .where('classId', whereIn: classIds)
          .get();

      int pending = 0;
      int approved = 0;
      int rejected = 0;

      for (var doc in snapshot.docs) {
        final data = doc.data() as Map<String, dynamic>?;
        final status = data?['status'] ?? '';
        if (status == 'pending') pending++;
        if (status == 'approved') approved++;
        if (status == 'rejected') rejected++;
      }

      return {
        'pending': pending,
        'approved': approved,
        'rejected': rejected,
        'total': snapshot.docs.length,
      };
    } catch (e) {
      throw Exception('Failed to get absence statistics: $e');
    }
  }
}
