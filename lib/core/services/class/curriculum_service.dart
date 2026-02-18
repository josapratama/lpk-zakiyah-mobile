import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/curriculum_model.dart';

class CurriculumService {
  final CollectionReference _curriculumCollection =
      FirebaseFirestore.instance.collection('curriculums');
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Create curriculum and auto-assign instructor to class
  Future<void> createCurriculum(CurriculumModel curriculum) async {
    try {
      await _curriculumCollection.add(curriculum.toJson());

      // Auto-assign instructor to class if not already assigned
      await _autoAssignInstructorToClass(
        curriculum.classId,
        curriculum.instructorId,
        curriculum.instructorName,
      );
    } catch (e) {
      throw Exception('Failed to create curriculum: $e');
    }
  }

  // Auto-assign instructor to class
  Future<void> _autoAssignInstructorToClass(
    String classId,
    String instructorId,
    String instructorName,
  ) async {
    try {
      final classDoc =
          await _firestore.collection('classes').doc(classId).get();

      if (!classDoc.exists) return;

      final classData = classDoc.data();
      final currentInstructorId = classData?['instructorId'] ?? '';

      // Only update if class doesn't have an instructor yet
      // or if the current instructor is empty
      if (currentInstructorId.isEmpty) {
        await _firestore.collection('classes').doc(classId).update({
          'instructorId': instructorId,
          'instructorName': instructorName,
          'updatedAt': Timestamp.now(),
        });
      }
    } catch (e) {
      // Silently fail - not critical
      print('Failed to auto-assign instructor: $e');
    }
  }

  // Get curriculums by class
  Stream<List<CurriculumModel>> getCurriculumsByClass(String classId) {
    return _curriculumCollection
        .where('classId', isEqualTo: classId)
        .snapshots()
        .map((snapshot) {
      final curriculums = snapshot.docs
          .map((doc) => CurriculumModel.fromJson(
              doc.data() as Map<String, dynamic>, doc.id))
          .toList();

      // Sort by order
      curriculums.sort((a, b) => a.order.compareTo(b.order));
      return curriculums;
    });
  }

  // Update curriculum
  Future<void> updateCurriculum(
      String curriculumId, Map<String, dynamic> data) async {
    try {
      data['updatedAt'] = Timestamp.now();
      await _curriculumCollection.doc(curriculumId).update(data);
    } catch (e) {
      throw Exception('Failed to update curriculum: $e');
    }
  }

  // Delete curriculum
  Future<void> deleteCurriculum(String curriculumId) async {
    try {
      await _curriculumCollection.doc(curriculumId).delete();
    } catch (e) {
      throw Exception('Failed to delete curriculum: $e');
    }
  }

  // Get curriculum by ID
  Future<CurriculumModel?> getCurriculumById(String curriculumId) async {
    try {
      final doc = await _curriculumCollection.doc(curriculumId).get();
      if (!doc.exists) return null;
      return CurriculumModel.fromJson(
          doc.data() as Map<String, dynamic>, doc.id);
    } catch (e) {
      throw Exception('Failed to get curriculum: $e');
    }
  }
}
