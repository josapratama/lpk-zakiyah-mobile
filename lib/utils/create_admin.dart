import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Script untuk membuat admin pertama
///
/// CARA PENGGUNAAN:
/// 1. Panggil fungsi ini dari main.dart atau dari button di UI
/// 2. Atau buat temporary page untuk menjalankan script ini
///
/// PENTING: Hapus atau disable script ini setelah admin pertama dibuat!

class CreateAdminScript {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Buat admin dengan email dan password
  Future<void> createAdminWithEmail({
    required String email,
    required String password,
    required String displayName,
    String phoneNumber = '',
    String address = '',
  }) async {
    try {
      print('🔧 Creating admin account...');

      // 1. Create Firebase Auth user
      UserCredential credential;
      try {
        credential = await _auth.createUserWithEmailAndPassword(
          email: email,
          password: password,
        );
        print('✅ Firebase Auth user created: ${credential.user!.uid}');
      } catch (e) {
        // If user already exists, try to sign in
        print('⚠️ User might already exist, trying to sign in...');
        credential = await _auth.signInWithEmailAndPassword(
          email: email,
          password: password,
        );
        print('✅ Signed in as existing user: ${credential.user!.uid}');
      }

      // 2. Update display name
      await credential.user!.updateDisplayName(displayName);
      print('✅ Display name updated');

      // 3. Create/Update Firestore document with admin role
      final userId = credential.user!.uid;
      final now = DateTime.now();

      await _firestore.collection('users').doc(userId).set({
        'email': email,
        'displayName': displayName,
        'role': 'admin', // 👈 ADMIN ROLE
        'status': 'approved', // 👈 APPROVED STATUS
        'userType': 'karyawan',
        'phoneNumber': phoneNumber,
        'address': address,
        'photoURL': null,
        'registrationDate': Timestamp.fromDate(now),
        'approvedBy': 'system',
        'approvedAt': Timestamp.fromDate(now),
        'rejectionReason': null,
        'suspensionReason': null,
        'createdAt': Timestamp.fromDate(now),
        'updatedAt': Timestamp.fromDate(now),
      }, SetOptions(merge: true)); // merge: true untuk update jika sudah ada

      print('✅ Firestore document created/updated with admin role');
      print('');
      print('🎉 ADMIN ACCOUNT CREATED SUCCESSFULLY!');
      print('📧 Email: $email');
      print('👤 Name: $displayName');
      print('🔑 UID: $userId');
      print('');
      print('⚠️ IMPORTANT: Please sign out and sign in again to apply changes');
    } catch (e) {
      print('❌ Error creating admin: $e');
      rethrow;
    }
  }

  /// Upgrade existing user to admin (by email)
  Future<void> upgradeUserToAdmin(String email) async {
    try {
      print('🔧 Upgrading user to admin...');

      // Find user by email
      final querySnapshot = await _firestore
          .collection('users')
          .where('email', isEqualTo: email)
          .limit(1)
          .get();

      if (querySnapshot.docs.isEmpty) {
        throw Exception('User with email $email not found in Firestore');
      }

      final userId = querySnapshot.docs.first.id;
      final now = DateTime.now();

      // Update to admin
      await _firestore.collection('users').doc(userId).update({
        'role': 'admin',
        'status': 'approved',
        'approvedBy': 'system',
        'approvedAt': Timestamp.fromDate(now),
        'updatedAt': Timestamp.fromDate(now),
      });

      print('✅ User upgraded to admin successfully!');
      print('📧 Email: $email');
      print('🔑 UID: $userId');
      print('');
      print(
          '⚠️ IMPORTANT: User must sign out and sign in again to apply changes');
    } catch (e) {
      print('❌ Error upgrading user: $e');
      rethrow;
    }
  }

  /// Upgrade existing user to admin (by UID)
  Future<void> upgradeUserToAdminByUid(String userId) async {
    try {
      print('🔧 Upgrading user to admin...');

      // Check if user exists
      final doc = await _firestore.collection('users').doc(userId).get();
      if (!doc.exists) {
        throw Exception('User with UID $userId not found in Firestore');
      }

      final now = DateTime.now();

      // Update to admin
      await _firestore.collection('users').doc(userId).update({
        'role': 'admin',
        'status': 'approved',
        'approvedBy': 'system',
        'approvedAt': Timestamp.fromDate(now),
        'updatedAt': Timestamp.fromDate(now),
      });

      print('✅ User upgraded to admin successfully!');
      print('🔑 UID: $userId');
      print('📧 Email: ${doc.data()?['email']}');
      print('');
      print(
          '⚠️ IMPORTANT: User must sign out and sign in again to apply changes');
    } catch (e) {
      print('❌ Error upgrading user: $e');
      rethrow;
    }
  }

  /// Get current user info
  Future<void> getCurrentUserInfo() async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        print('❌ No user is currently signed in');
        return;
      }

      print('📋 Current User Info:');
      print('   UID: ${user.uid}');
      print('   Email: ${user.email}');
      print('   Display Name: ${user.displayName}');
      print('');

      // Get Firestore data
      final doc = await _firestore.collection('users').doc(user.uid).get();
      if (doc.exists) {
        print('📋 Firestore Data:');
        print('   Role: ${doc.data()?['role']}');
        print('   Status: ${doc.data()?['status']}');
        print('   User Type: ${doc.data()?['userType']}');
      } else {
        print('⚠️ No Firestore document found for this user');
      }
    } catch (e) {
      print('❌ Error getting user info: $e');
    }
  }
}
