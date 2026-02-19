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

  // Get user by ID
  Future<UserModel?> getUserById(String userId) async {
    try {
      final doc = await _usersCollection.doc(userId).get();
      if (!doc.exists) return null;

      return UserModel.fromJson(
        doc.data() as Map<String, dynamic>,
        doc.id,
      );
    } catch (e) {
      throw Exception('Failed to get user: $e');
    }
  }

  // Update user profile
  Future<void> updateUserProfile(
    String userId, {
    String? displayName,
    String? phoneNumber,
    String? address,
    String? photoURL,
  }) async {
    try {
      final Map<String, dynamic> updates = {
        'updatedAt': FieldValue.serverTimestamp(),
      };

      if (displayName != null) updates['displayName'] = displayName;
      if (phoneNumber != null) updates['phoneNumber'] = phoneNumber;
      if (address != null) updates['address'] = address;
      if (photoURL != null) updates['photoURL'] = photoURL;

      await _usersCollection.doc(userId).update(updates);
    } catch (e) {
      throw Exception('Failed to update user profile: $e');
    }
  }

  // Check if username is available
  Future<bool> isUsernameAvailable(String username) async {
    try {
      final snapshot = await _usersCollection
          .where('username', isEqualTo: username.toLowerCase())
          .limit(1)
          .get();
      return snapshot.docs.isEmpty;
    } catch (e) {
      throw Exception('Failed to check username: $e');
    }
  }

  // Update username (max 2 times)
  Future<void> updateUsername(String userId, String newUsername) async {
    try {
      // Check if username is available
      final isAvailable = await isUsernameAvailable(newUsername);
      if (!isAvailable) {
        throw Exception('Username sudah digunakan');
      }

      // Get current user data
      final userData = await getUserById(userId);
      if (userData == null) {
        throw Exception('User tidak ditemukan');
      }

      // Check if user can change username
      if (!userData.canChangeUsername) {
        throw Exception(
            'Anda sudah mencapai batas maksimal perubahan username (2x)');
      }

      // Update username and increment counter
      await _usersCollection.doc(userId).update({
        'username': newUsername.toLowerCase(),
        'usernameChangeCount': FieldValue.increment(1),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to update username: $e');
    }
  }

  // Update last password change date
  Future<void> updateLastPasswordChange(String userId) async {
    try {
      await _usersCollection.doc(userId).update({
        'lastPasswordChange': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to update password change date: $e');
    }
  }

  // Upload profile photo
  Future<String> uploadProfilePhoto(String userId, String imagePath) async {
    try {
      // This is a placeholder - you'll need to implement Firebase Storage upload
      // For now, we'll just return the local path
      // In production, upload to Firebase Storage and return the download URL
      return imagePath;
    } catch (e) {
      throw Exception('Failed to upload photo: $e');
    }
  }
}
