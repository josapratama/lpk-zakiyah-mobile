import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/curriculum_model.dart';

class CurriculumService {
  final CollectionReference _curriculumCollection =
      FirebaseFirestore.instance.collection('curriculums');

  // Create curriculum
  Future<void> createCurriculum(CurriculumModel curriculum) async {
    try {
      await _curriculumCollection.add(curriculum.toJson());
    } catch (e) {
      throw Exception('Failed to create curriculum: $e');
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
