import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/class_enrollment_model.dart';
import '../../models/class_model.dart';

class ClassEnrollmentService {
  final CollectionReference _enrollmentCollection =
      FirebaseFirestore.instance.collection('class_enrollments');
  final CollectionReference _classCollection =
      FirebaseFirestore.instance.collection('classes');

  // Enroll student to class
  Future<void> enrollStudent({
    required String classId,
    required String className,
    required String studentId,
    required String studentName,
    required String studentEmail,
  }) async {
    try {
      // Check if class is full
      final classDoc = await _classCollection.doc(classId).get();
      final classData = ClassModel.fromJson(
          classDoc.data() as Map<String, dynamic>, classDoc.id);

      if (classData.isFull) {
        throw Exception('Class is full');
      }

      // Check if already enrolled
      final existing = await _enrollmentCollection
          .where('classId', isEqualTo: classId)
          .where('studentId', isEqualTo: studentId)
          .get();

      if (existing.docs.isNotEmpty) {
        throw Exception('Student already enrolled in this class');
      }

      // Create enrollment
      final enrollment = ClassEnrollmentModel(
        id: '',
        classId: classId,
        className: className,
        studentId: studentId,
        studentName: studentName,
        studentEmail: studentEmail,
        status: 'enrolled',
        enrolledAt: DateTime.now(),
      );

      await _enrollmentCollection.add(enrollment.toJson());

      // Update class enrolled count and students list
      await _classCollection.doc(classId).update({
        'enrolledCount': FieldValue.increment(1),
        'enrolledStudents': FieldValue.arrayUnion([studentId]),
      });
    } catch (e) {
      throw Exception('Failed to enroll student: $e');
    }
  }

  // Remove student from class
  Future<void> removeStudent(
      String enrollmentId, String classId, String studentId) async {
    try {
      await _enrollmentCollection.doc(enrollmentId).delete();

      // Update class enrolled count and students list
      await _classCollection.doc(classId).update({
        'enrolledCount': FieldValue.increment(-1),
        'enrolledStudents': FieldValue.arrayRemove([studentId]),
      });
    } catch (e) {
      throw Exception('Failed to remove student: $e');
    }
  }

  // Get enrollments by class
  Stream<List<ClassEnrollmentModel>> getClassEnrollments(String classId) {
    return _enrollmentCollection
        .where('classId', isEqualTo: classId)
        .where('status', isEqualTo: 'enrolled')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ClassEnrollmentModel.fromJson(
                doc.data() as Map<String, dynamic>, doc.id))
            .toList());
  }

  // Get enrollments by student
  Stream<List<ClassEnrollmentModel>> getStudentEnrollments(String studentId) {
    return _enrollmentCollection
        .where('studentId', isEqualTo: studentId)
        .where('status', isEqualTo: 'enrolled')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ClassEnrollmentModel.fromJson(
                doc.data() as Map<String, dynamic>, doc.id))
            .toList());
  }

  // Check if student is enrolled in class
  Future<bool> isStudentEnrolled(String classId, String studentId) async {
    try {
      final snapshot = await _enrollmentCollection
          .where('classId', isEqualTo: classId)
          .where('studentId', isEqualTo: studentId)
          .where('status', isEqualTo: 'enrolled')
          .get();

      return snapshot.docs.isNotEmpty;
    } catch (e) {
      return false;
    }
  }
}
