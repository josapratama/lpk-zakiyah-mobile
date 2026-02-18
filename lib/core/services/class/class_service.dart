import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/class_model.dart';

class ClassService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'classes';

  /// Create new class
  Future<String> createClass({
    required String name,
    required String description,
    required String instructorId,
    required String instructorName,
    required String roomId, // WAJIB - tidak nullable
    required String roomName, // WAJIB - tidak nullable
    required int capacity,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      final now = DateTime.now();
      final docRef = await _firestore.collection(_collection).add({
        'name': name,
        'description': description,
        'instructorId': instructorId,
        'instructorName': instructorName,
        'roomId': roomId,
        'roomName': roomName,
        'capacity': capacity,
        'enrolledCount': 0,
        'enrolledStudents': [],
        'status': 'active',
        'startDate': Timestamp.fromDate(startDate),
        'endDate': Timestamp.fromDate(endDate),
        'createdAt': Timestamp.fromDate(now),
        'updatedAt': Timestamp.fromDate(now),
      });

      return docRef.id;
    } catch (e) {
      throw Exception('Failed to create class: $e');
    }
  }

  /// Update class
  Future<void> updateClass({
    required String classId,
    required String name,
    required String description,
    required String instructorId,
    required String instructorName,
    required String roomId, // WAJIB - tidak nullable
    required String roomName, // WAJIB - tidak nullable
    required int capacity,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      await _firestore.collection(_collection).doc(classId).update({
        'name': name,
        'description': description,
        'instructorId': instructorId,
        'instructorName': instructorName,
        'roomId': roomId,
        'roomName': roomName,
        'capacity': capacity,
        'startDate': Timestamp.fromDate(startDate),
        'endDate': Timestamp.fromDate(endDate),
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });
    } catch (e) {
      throw Exception('Failed to update class: $e');
    }
  }

  /// Delete class
  Future<void> deleteClass(String classId) async {
    try {
      await _firestore.collection(_collection).doc(classId).delete();
    } catch (e) {
      throw Exception('Failed to delete class: $e');
    }
  }

  /// Get all classes
  Stream<List<ClassModel>> getAllClasses() {
    return _firestore
        .collection(_collection)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => ClassModel.fromJson(doc.data(), doc.id))
          .toList();
    });
  }

  /// Get active classes
  /// Get active classes
  Stream<List<ClassModel>> getActiveClasses() {
    return _firestore.collection(_collection).snapshots().map((snapshot) {
      // Get all classes, filter and sort in client side to avoid index requirement
      final classes = snapshot.docs
          .map((doc) => ClassModel.fromJson(doc.data(), doc.id))
          .where((classItem) => classItem.status == 'active')
          .toList();

      // Sort by startDate
      classes.sort((a, b) => a.startDate.compareTo(b.startDate));

      return classes;
    });
  }

  /// Get class by ID
  Future<ClassModel?> getClassById(String classId) async {
    try {
      final doc = await _firestore.collection(_collection).doc(classId).get();
      if (!doc.exists) return null;
      return ClassModel.fromJson(doc.data()!, doc.id);
    } catch (e) {
      throw Exception('Failed to get class: $e');
    }
  }

  /// Update class status
  Future<void> updateClassStatus(String classId, String status) async {
    try {
      await _firestore.collection(_collection).doc(classId).update({
        'status': status,
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });
    } catch (e) {
      throw Exception('Failed to update class status: $e');
    }
  }

  /// Get classes by instructor ID
  Future<List<ClassModel>> getInstructorClasses(String instructorId) async {
    try {
      final snapshot = await _firestore
          .collection(_collection)
          .where('instructorId', isEqualTo: instructorId)
          .get();

      return snapshot.docs
          .map((doc) => ClassModel.fromJson(doc.data(), doc.id))
          .toList();
    } catch (e) {
      throw Exception('Failed to get instructor classes: $e');
    }
  }

  /// Get class enrollments (students in a class)
  Future<List<String>> getClassEnrollments(String classId) async {
    try {
      final classDoc =
          await _firestore.collection(_collection).doc(classId).get();
      if (!classDoc.exists) return [];

      final enrolledStudents =
          classDoc.data()?['enrolledStudents'] as List<dynamic>? ?? [];
      return enrolledStudents.map((e) => e.toString()).toList();
    } catch (e) {
      throw Exception('Failed to get class enrollments: $e');
    }
  }

  /// Get classes where student is enrolled
  Future<List<ClassModel>> getStudentClasses(String studentId) async {
    try {
      final snapshot = await _firestore
          .collection(_collection)
          .where('enrolledStudents', arrayContains: studentId)
          .where('status', isEqualTo: 'active')
          .get();

      return snapshot.docs
          .map((doc) => ClassModel.fromJson(doc.data(), doc.id))
          .toList();
    } catch (e) {
      throw Exception('Failed to get student classes: $e');
    }
  }
}
