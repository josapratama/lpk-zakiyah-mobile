import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/user_model.dart';

class UserService {
  final CollectionReference _usersCollection =
      FirebaseFirestore.instance.collection('users');

  // Set user as admin
  Future<void> setUserAsAdmin(String userId) async {
    try {
      await _usersCollection.doc(userId).set({
        'role': 'admin',
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      throw Exception('Failed to set user as admin: $e');
    }
  }

  // Remove admin role
  Future<void> removeAdminRole(String userId) async {
    try {
      await _usersCollection.doc(userId).set({
        'role': 'user',
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      throw Exception('Failed to remove admin role: $e');
    }
  }

  // Check if user is admin
  Future<bool> isAdmin(String userId) async {
    try {
      final doc = await _usersCollection.doc(userId).get();
      if (!doc.exists) return false;

      final data = doc.data() as Map<String, dynamic>?;
      return data?['role'] == 'admin';
    } catch (e) {
      return false;
    }
  }

  // Get user role
  Future<String> getUserRole(String userId) async {
    try {
      final doc = await _usersCollection.doc(userId).get();
      if (!doc.exists) return 'user';

      final data = doc.data() as Map<String, dynamic>?;
      return data?['role'] ?? 'user';
    } catch (e) {
      return 'user';
    }
  }

  // Create or update user profile
  Future<void> createOrUpdateUser({
    required String userId,
    required String email,
    String? displayName,
    String? photoURL,
    String? phoneNumber,
  }) async {
    try {
      await _usersCollection.doc(userId).set({
        'email': email,
        'displayName': displayName,
        'photoURL': photoURL,
        'phoneNumber': phoneNumber,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      throw Exception('Failed to create/update user: $e');
    }
  }

  // Get all users (admin only)
  Future<List<UserModel>> getAllUsers() async {
    try {
      final snapshot = await _usersCollection.get();
      return snapshot.docs
          .map((doc) =>
              UserModel.fromJson(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    } catch (e) {
      throw Exception('Failed to get all users: $e');
    }
  }

  // Get all users stream (admin only)
  Stream<List<Map<String, dynamic>>> getAllUsersStream() {
    return _usersCollection.snapshots().map((snapshot) => snapshot.docs
        .map((doc) => {
              'id': doc.id,
              ...doc.data() as Map<String, dynamic>,
            })
        .toList());
  }
}
