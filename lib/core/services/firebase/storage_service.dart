import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'firebase_service.dart';

/// Service untuk mengelola Firebase Storage operations
class StorageService {
  final FirebaseService _firebaseService = FirebaseService();

  // Get Storage instance
  FirebaseStorage get _storage => _firebaseService.storage;

  /// Upload file to Firebase Storage
  /// Returns download URL
  Future<String> uploadFile({
    required File file,
    required String path,
    Function(double)? onProgress,
  }) async {
    try {
      final ref = _storage.ref().child(path);
      final uploadTask = ref.putFile(file);

      // Listen to upload progress
      if (onProgress != null) {
        uploadTask.snapshotEvents.listen((TaskSnapshot snapshot) {
          final progress = snapshot.bytesTransferred / snapshot.totalBytes;
          onProgress(progress);
        });
      }

      // Wait for upload to complete
      final snapshot = await uploadTask;

      // Get download URL
      final downloadUrl = await snapshot.ref.getDownloadURL();
      return downloadUrl;
    } catch (e) {
      throw Exception('Gagal upload file: $e');
    }
  }

  /// Upload avatar/profile picture
  Future<String> uploadAvatar({
    required File file,
    required String userId,
    Function(double)? onProgress,
  }) async {
    final path = 'avatars/$userId.jpg';
    return await uploadFile(file: file, path: path, onProgress: onProgress);
  }

  /// Upload absensi photo
  Future<String> uploadAbsensiPhoto({
    required File file,
    required String absensiId,
    Function(double)? onProgress,
  }) async {
    final path = 'absensi/$absensiId.jpg';
    return await uploadFile(file: file, path: path, onProgress: onProgress);
  }

  /// Upload berita image
  Future<String> uploadBeritaImage({
    required File file,
    required String beritaId,
    Function(double)? onProgress,
  }) async {
    final path = 'berita/$beritaId.jpg';
    return await uploadFile(file: file, path: path, onProgress: onProgress);
  }

  /// Upload news image
  Future<String> uploadNewsImage({
    required File file,
    required String newsId,
    Function(double)? onProgress,
  }) async {
    final path = 'news/$newsId.jpg';
    return await uploadFile(file: file, path: path, onProgress: onProgress);
  }

  /// Upload document
  Future<String> uploadDocument({
    required File file,
    required String documentId,
    required String extension,
    Function(double)? onProgress,
  }) async {
    final path = 'documents/$documentId.$extension';
    return await uploadFile(file: file, path: path, onProgress: onProgress);
  }

  /// Delete file from Firebase Storage
  Future<void> deleteFile(String path) async {
    try {
      final ref = _storage.ref().child(path);
      await ref.delete();
    } catch (e) {
      throw Exception('Gagal delete file: $e');
    }
  }

  /// Delete file by URL
  Future<void> deleteFileByUrl(String url) async {
    try {
      final ref = _storage.refFromURL(url);
      await ref.delete();
    } catch (e) {
      throw Exception('Gagal delete file: $e');
    }
  }

  /// Get download URL from path
  Future<String> getDownloadUrl(String path) async {
    try {
      final ref = _storage.ref().child(path);
      return await ref.getDownloadURL();
    } catch (e) {
      throw Exception('Gagal get download URL: $e');
    }
  }
}
