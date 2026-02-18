import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../../models/material_model.dart';

/// Service untuk mengelola Learning Materials
class MaterialService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // ========== CRUD Operations ==========

  /// Create new material
  Future<String> createMaterial({
    required String title,
    required String description,
    required String category,
    required String fileUrl,
    required String fileType,
    required String createdBy,
    required String createdByName,
    String? thumbnailUrl,
    bool isPublished = false,
  }) async {
    try {
      final now = DateTime.now();
      final docRef = _firestore.collection('materials').doc();

      await docRef.set({
        'title': title,
        'description': description,
        'category': category,
        'fileUrl': fileUrl,
        'fileType': fileType,
        'thumbnailUrl': thumbnailUrl,
        'createdBy': createdBy,
        'createdByName': createdByName,
        'isPublished': isPublished,
        'viewCount': 0,
        'downloadCount': 0,
        'createdAt': Timestamp.fromDate(now),
        'updatedAt': Timestamp.fromDate(now),
      });

      return docRef.id;
    } catch (e) {
      throw Exception('Gagal membuat material: $e');
    }
  }

  /// Update material
  Future<void> updateMaterial(
      String materialId, Map<String, dynamic> updates) async {
    try {
      updates['updatedAt'] = Timestamp.fromDate(DateTime.now());
      await _firestore.collection('materials').doc(materialId).update(updates);
    } catch (e) {
      throw Exception('Gagal update material: $e');
    }
  }

  /// Delete material
  Future<void> deleteMaterial(String materialId) async {
    try {
      // Get material data to delete files from storage
      final doc =
          await _firestore.collection('materials').doc(materialId).get();
      if (doc.exists) {
        final data = doc.data()!;
        final fileUrl = data['fileUrl'] as String?;
        final thumbnailUrl = data['thumbnailUrl'] as String?;

        // Delete files from storage
        if (fileUrl != null) {
          await deleteMaterialFile(fileUrl);
        }
        if (thumbnailUrl != null) {
          await deleteMaterialFile(thumbnailUrl);
        }
      }

      // Delete Firestore document
      await _firestore.collection('materials').doc(materialId).delete();
    } catch (e) {
      throw Exception('Gagal menghapus material: $e');
    }
  }

  // ========== Publishing Controls ==========

  /// Publish material
  Future<void> publishMaterial(String materialId) async {
    try {
      await _firestore.collection('materials').doc(materialId).update({
        'isPublished': true,
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });
    } catch (e) {
      throw Exception('Gagal publish material: $e');
    }
  }

  /// Unpublish material
  Future<void> unpublishMaterial(String materialId) async {
    try {
      await _firestore.collection('materials').doc(materialId).update({
        'isPublished': false,
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });
    } catch (e) {
      throw Exception('Gagal unpublish material: $e');
    }
  }

  // ========== Query Methods ==========

  /// Get published materials (for users)
  Stream<List<MaterialModel>> getPublishedMaterials() {
    return _firestore
        .collection('materials')
        .where('isPublished', isEqualTo: true)
        .snapshots()
        .map((snapshot) {
      final materials = snapshot.docs
          .map((doc) => MaterialModel.fromJson(doc.data(), doc.id))
          .toList();

      // Sort by createdAt descending (newest first)
      materials.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return materials;
    });
  }

  /// Get all materials (for admin)
  Stream<List<MaterialModel>> getAllMaterials() {
    return _firestore.collection('materials').snapshots().map((snapshot) {
      final materials = snapshot.docs
          .map((doc) => MaterialModel.fromJson(doc.data(), doc.id))
          .toList();

      // Sort by createdAt descending (newest first)
      materials.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return materials;
    });
  }

  /// Get materials by category
  Stream<List<MaterialModel>> getMaterialsByCategory(String category) {
    return _firestore
        .collection('materials')
        .where('category', isEqualTo: category)
        .where('isPublished', isEqualTo: true)
        .snapshots()
        .map((snapshot) {
      final materials = snapshot.docs
          .map((doc) => MaterialModel.fromJson(doc.data(), doc.id))
          .toList();

      // Sort by createdAt descending (newest first)
      materials.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return materials;
    });
  }

  /// Get single material by ID
  Future<MaterialModel?> getMaterialById(String materialId) async {
    try {
      final doc =
          await _firestore.collection('materials').doc(materialId).get();
      if (!doc.exists) {
        return null;
      }
      return MaterialModel.fromJson(doc.data()!, materialId);
    } catch (e) {
      throw Exception('Gagal mengambil material: $e');
    }
  }

  // ========== Statistics ==========

  /// Increment view count
  Future<void> incrementViewCount(String materialId) async {
    try {
      await _firestore.collection('materials').doc(materialId).update({
        'viewCount': FieldValue.increment(1),
      });
    } catch (e) {
      // Silently fail - not critical
      print('Gagal increment view count: $e');
    }
  }

  /// Increment download count
  Future<void> incrementDownloadCount(String materialId) async {
    try {
      await _firestore.collection('materials').doc(materialId).update({
        'downloadCount': FieldValue.increment(1),
      });
    } catch (e) {
      // Silently fail - not critical
      print('Gagal increment download count: $e');
    }
  }

  // ========== File Upload ==========

  /// Upload material file to Firebase Storage
  Future<String> uploadMaterialFile(String filePath, String fileName) async {
    try {
      final file = File(filePath);
      final ref = _storage.ref().child('materials/$fileName');

      // Upload file
      final uploadTask = ref.putFile(file);
      final snapshot = await uploadTask;

      // Get download URL
      final downloadUrl = await snapshot.ref.getDownloadURL();
      return downloadUrl;
    } catch (e) {
      throw Exception('Gagal upload file: $e');
    }
  }

  /// Delete material file from Firebase Storage
  Future<void> deleteMaterialFile(String fileUrl) async {
    try {
      final ref = _storage.refFromURL(fileUrl);
      await ref.delete();
    } catch (e) {
      // Silently fail - file might not exist
      print('Gagal delete file: $e');
    }
  }

  /// Validate file size
  bool validateFileSize(File file, String fileType) {
    final fileSizeInBytes = file.lengthSync();
    final fileSizeInMB = fileSizeInBytes / (1024 * 1024);

    if (fileType == 'pdf' || fileType == 'document') {
      return fileSizeInMB <= 10; // Max 10MB for documents
    } else if (fileType == 'video') {
      return fileSizeInMB <= 100; // Max 100MB for videos
    }

    return true;
  }
}
