import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_service.dart';

/// Service untuk mengelola Firestore Database operations
class FirestoreService {
  final FirebaseService _firebaseService = FirebaseService();

  // Get Firestore instance
  FirebaseFirestore get _firestore => _firebaseService.firestore;

  // ==================== USERS ====================

  /// Create or update user data
  Future<void> saveUser({
    required String userId,
    required Map<String, dynamic> userData,
  }) async {
    try {
      await _firestore.collection('users').doc(userId).set(
            userData,
            SetOptions(merge: true),
          );
    } catch (e) {
      throw Exception('Gagal menyimpan data user: $e');
    }
  }

  /// Get user data
  Future<Map<String, dynamic>?> getUser(String userId) async {
    try {
      final doc = await _firestore.collection('users').doc(userId).get();
      return doc.data();
    } catch (e) {
      throw Exception('Gagal mengambil data user: $e');
    }
  }

  /// Stream user data
  Stream<DocumentSnapshot<Map<String, dynamic>>> streamUser(String userId) {
    return _firestore.collection('users').doc(userId).snapshots();
  }

  // ==================== ABSENSI ====================

  /// Create absensi
  Future<String> createAbsensi(Map<String, dynamic> absensiData) async {
    try {
      final docRef = await _firestore.collection('absensi').add(absensiData);
      return docRef.id;
    } catch (e) {
      throw Exception('Gagal membuat absensi: $e');
    }
  }

  /// Get absensi by user
  Future<List<Map<String, dynamic>>> getAbsensiByUser(String userId) async {
    try {
      final querySnapshot = await _firestore
          .collection('absensi')
          .where('userId', isEqualTo: userId)
          .orderBy('date', descending: true)
          .get();

      return querySnapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();
    } catch (e) {
      throw Exception('Gagal mengambil data absensi: $e');
    }
  }

  /// Stream absensi by user
  Stream<QuerySnapshot<Map<String, dynamic>>> streamAbsensiByUser(
      String userId) {
    return _firestore
        .collection('absensi')
        .where('userId', isEqualTo: userId)
        .orderBy('date', descending: true)
        .snapshots();
  }

  /// Get absensi by date range
  Future<List<Map<String, dynamic>>> getAbsensiByDateRange({
    required String userId,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      final querySnapshot = await _firestore
          .collection('absensi')
          .where('userId', isEqualTo: userId)
          .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(startDate))
          .where('date', isLessThanOrEqualTo: Timestamp.fromDate(endDate))
          .orderBy('date', descending: true)
          .get();

      return querySnapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();
    } catch (e) {
      throw Exception('Gagal mengambil data absensi: $e');
    }
  }

  // ==================== JADWAL ====================

  /// Create jadwal
  Future<String> createJadwal(Map<String, dynamic> jadwalData) async {
    try {
      final docRef = await _firestore.collection('jadwal').add(jadwalData);
      return docRef.id;
    } catch (e) {
      throw Exception('Gagal membuat jadwal: $e');
    }
  }

  /// Get all jadwal
  Future<List<Map<String, dynamic>>> getAllJadwal() async {
    try {
      final querySnapshot = await _firestore
          .collection('jadwal')
          .orderBy('date', descending: false)
          .get();

      return querySnapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();
    } catch (e) {
      throw Exception('Gagal mengambil data jadwal: $e');
    }
  }

  /// Stream jadwal
  Stream<QuerySnapshot<Map<String, dynamic>>> streamJadwal() {
    return _firestore
        .collection('jadwal')
        .orderBy('date', descending: false)
        .snapshots();
  }

  // ==================== BERITA ====================

  /// Create berita
  Future<String> createBerita(Map<String, dynamic> beritaData) async {
    try {
      final docRef = await _firestore.collection('berita').add(beritaData);
      return docRef.id;
    } catch (e) {
      throw Exception('Gagal membuat berita: $e');
    }
  }

  /// Get all berita
  Future<List<Map<String, dynamic>>> getAllBerita() async {
    try {
      final querySnapshot = await _firestore
          .collection('berita')
          .orderBy('createdAt', descending: true)
          .get();

      return querySnapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();
    } catch (e) {
      throw Exception('Gagal mengambil data berita: $e');
    }
  }

  /// Stream berita
  Stream<QuerySnapshot<Map<String, dynamic>>> streamBerita() {
    return _firestore
        .collection('berita')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  /// Get berita by ID
  Future<Map<String, dynamic>?> getBerita(String beritaId) async {
    try {
      final doc = await _firestore.collection('berita').doc(beritaId).get();
      if (doc.exists) {
        final data = doc.data();
        data?['id'] = doc.id;
        return data;
      }
      return null;
    } catch (e) {
      throw Exception('Gagal mengambil data berita: $e');
    }
  }

  // ==================== CHAT ====================

  /// Send message
  Future<String> sendMessage(Map<String, dynamic> messageData) async {
    try {
      final docRef = await _firestore.collection('chat').add(messageData);
      return docRef.id;
    } catch (e) {
      throw Exception('Gagal mengirim pesan: $e');
    }
  }

  /// Get chat messages between two users
  Stream<QuerySnapshot<Map<String, dynamic>>> streamChatMessages({
    required String userId1,
    required String userId2,
  }) {
    return _firestore
        .collection('chat')
        .where('senderId', whereIn: [userId1, userId2])
        .where('receiverId', whereIn: [userId1, userId2])
        .orderBy('timestamp', descending: false)
        .snapshots();
  }

  // ==================== GENERIC OPERATIONS ====================

  /// Update document
  Future<void> updateDocument({
    required String collection,
    required String docId,
    required Map<String, dynamic> data,
  }) async {
    try {
      await _firestore.collection(collection).doc(docId).update(data);
    } catch (e) {
      throw Exception('Gagal update document: $e');
    }
  }

  /// Delete document
  Future<void> deleteDocument({
    required String collection,
    required String docId,
  }) async {
    try {
      await _firestore.collection(collection).doc(docId).delete();
    } catch (e) {
      throw Exception('Gagal delete document: $e');
    }
  }
}
