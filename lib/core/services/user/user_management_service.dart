import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../models/user_model.dart';

/// Service untuk mengelola User Management (Admin)
class UserManagementService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // ========== User CRUD Operations ==========

  /// Create user manually (admin only)
  Future<String> createUser({
    required String email,
    required String displayName,
    required String role,
    required String userType,
    String? phoneNumber,
    String? address,
  }) async {
    try {
      // Note: Creating user with Firebase Auth requires admin SDK
      // For now, we'll create the Firestore document only
      // The user will need to register themselves or use a temporary password

      final now = DateTime.now();
      final docRef = _firestore.collection('users').doc();

      await docRef.set({
        'email': email,
        'displayName': displayName,
        'role': role,
        'status': 'approved', // Admin-created users are auto-approved
        'userType': userType,
        'phoneNumber': phoneNumber,
        'address': address,
        'photoURL': null,
        'registrationDate': Timestamp.fromDate(now),
        'approvedBy': _auth.currentUser?.uid,
        'approvedAt': Timestamp.fromDate(now),
        'rejectionReason': null,
        'suspensionReason': null,
        'createdAt': Timestamp.fromDate(now),
        'updatedAt': Timestamp.fromDate(now),
      });

      return docRef.id;
    } catch (e) {
      throw Exception('Gagal membuat user: $e');
    }
  }

  /// Update user information
  Future<void> updateUser(String userId, Map<String, dynamic> updates) async {
    try {
      updates['updatedAt'] = Timestamp.fromDate(DateTime.now());
      await _firestore.collection('users').doc(userId).update(updates);
    } catch (e) {
      throw Exception('Gagal update user: $e');
    }
  }

  /// Delete user
  Future<void> deleteUser(String userId) async {
    try {
      await _firestore.collection('users').doc(userId).delete();
      // Note: This doesn't delete the Firebase Auth user
      // That requires admin SDK
    } catch (e) {
      throw Exception('Gagal menghapus user: $e');
    }
  }

  // ========== Approval Workflow ==========

  /// Approve user registration
  Future<void> approveUser(String userId, String approvedBy) async {
    try {
      await _firestore.collection('users').doc(userId).update({
        'status': 'approved',
        'approvedBy': approvedBy,
        'approvedAt': Timestamp.fromDate(DateTime.now()),
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });
    } catch (e) {
      throw Exception('Gagal approve user: $e');
    }
  }

  /// Reject user registration
  Future<void> rejectUser(
      String userId, String rejectedBy, String reason) async {
    try {
      await _firestore.collection('users').doc(userId).update({
        'status': 'rejected',
        'rejectionReason': reason,
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });
    } catch (e) {
      throw Exception('Gagal reject user: $e');
    }
  }

  /// Get pending users
  Future<List<UserModel>> getPendingUsers() async {
    try {
      final snapshot = await _firestore
          .collection('users')
          .where('status', isEqualTo: 'pending')
          .get();

      return snapshot.docs
          .map((doc) => UserModel.fromJson(doc.data(), doc.id))
          .toList();
    } catch (e) {
      throw Exception('Gagal mengambil pending users: $e');
    }
  }

  // ========== Status Management ==========

  /// Suspend user account
  Future<void> suspendUser(String userId, String reason) async {
    try {
      await _firestore.collection('users').doc(userId).update({
        'status': 'suspended',
        'suspensionReason': reason,
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });
    } catch (e) {
      throw Exception('Gagal suspend user: $e');
    }
  }

  /// Activate user account (remove suspension)
  Future<void> activateUser(String userId) async {
    try {
      await _firestore.collection('users').doc(userId).update({
        'status': 'approved',
        'suspensionReason': null,
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });
    } catch (e) {
      throw Exception('Gagal activate user: $e');
    }
  }

  // ========== Role Management ==========

  /// Change user role
  Future<void> changeUserRole(String userId, String newRole) async {
    try {
      await _firestore.collection('users').doc(userId).update({
        'role': newRole,
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });
    } catch (e) {
      throw Exception('Gagal mengubah role user: $e');
    }
  }

  // ========== Query Methods ==========

  /// Get all users (real-time stream)
  Stream<List<UserModel>> getAllUsers() {
    return _firestore.collection('users').snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => UserModel.fromJson(doc.data(), doc.id))
          .toList();
    });
  }

  /// Get users by status (real-time stream)
  Stream<List<UserModel>> getUsersByStatus(String status) {
    return _firestore
        .collection('users')
        .where('status', isEqualTo: status)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => UserModel.fromJson(doc.data(), doc.id))
          .toList();
    });
  }

  /// Get users by role (real-time stream)
  Stream<List<UserModel>> getUsersByRole(String role) {
    return _firestore
        .collection('users')
        .where('role', isEqualTo: role)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => UserModel.fromJson(doc.data(), doc.id))
          .toList();
    });
  }

  /// Get single user by ID
  Future<UserModel?> getUserById(String userId) async {
    try {
      final doc = await _firestore.collection('users').doc(userId).get();
      if (!doc.exists) {
        return null;
      }
      return UserModel.fromJson(doc.data()!, userId);
    } catch (e) {
      throw Exception('Gagal mengambil user: $e');
    }
  }

  /// Get user statistics
  Future<Map<String, int>> getUserStatistics() async {
    try {
      final allUsers = await _firestore.collection('users').get();

      int totalUsers = allUsers.docs.length;
      int pendingUsers = 0;
      int approvedUsers = 0;
      int rejectedUsers = 0;
      int suspendedUsers = 0;
      int adminUsers = 0;
      int regularUsers = 0;

      for (var doc in allUsers.docs) {
        final data = doc.data();
        final status = data['status'] ?? '';
        final role = data['role'] ?? '';

        // Count by status
        if (status == 'pending') pendingUsers++;
        if (status == 'approved') approvedUsers++;
        if (status == 'rejected') rejectedUsers++;
        if (status == 'suspended') suspendedUsers++;

        // Count by role
        if (role == 'admin') adminUsers++;
        if (role == 'user') regularUsers++;
      }

      return {
        'total': totalUsers,
        'pending': pendingUsers,
        'approved': approvedUsers,
        'rejected': rejectedUsers,
        'suspended': suspendedUsers,
        'admin': adminUsers,
        'user': regularUsers,
      };
    } catch (e) {
      throw Exception('Gagal mengambil statistik user: $e');
    }
  }
}
