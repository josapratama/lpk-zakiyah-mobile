import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../firebase/firebase_service.dart';
import 'auth_state_service.dart';
import '../../models/user_model.dart';

/// Service untuk mengelola Authentication
class AuthService {
  final FirebaseService _firebaseService = FirebaseService();
  final GoogleSignIn _googleSignIn = GoogleSignIn();
  final AuthStateService _authStateService = AuthStateService();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get current user
  User? get currentUser => _firebaseService.currentUser;

  // Sign in with email and password
  Future<UserCredential?> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _firebaseService.auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Save login state
      if (credential.user != null) {
        await _authStateService.saveLoginState(userId: credential.user!.uid);
      }

      return credential;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // Register with email and password
  Future<UserCredential?> registerWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final credential =
          await _firebaseService.auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Save login state
      if (credential.user != null) {
        await _authStateService.saveLoginState(userId: credential.user!.uid);
      }

      return credential;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // Sign in with Google
  Future<UserCredential?> signInWithGoogle() async {
    try {
      // Trigger the authentication flow
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

      if (googleUser == null) {
        // User cancelled the sign-in
        return null;
      }

      // Obtain the auth details from the request
      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      // Create a new credential
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // Sign in to Firebase with the Google credential
      final userCredential =
          await _firebaseService.auth.signInWithCredential(credential);

      // Check if this is a new user and create Firestore document
      if (userCredential.user != null) {
        final userId = userCredential.user!.uid;
        final userDoc = await _firestore.collection('users').doc(userId).get();

        // Only create document if it doesn't exist (new user)
        if (!userDoc.exists) {
          final now = DateTime.now();
          await _firestore.collection('users').doc(userId).set({
            'email': userCredential.user!.email,
            'displayName': userCredential.user!.displayName ?? 'User',
            'role': 'user', // Default to user role for Google sign-in
            'status': 'pending', // Waiting for admin approval
            'userType': 'siswa', // Default type
            'phoneNumber': userCredential.user!.phoneNumber ?? '',
            'address': '',
            'photoURL': userCredential.user!.photoURL,
            'registrationDate': Timestamp.fromDate(now),
            'approvedBy': null,
            'approvedAt': null,
            'rejectionReason': null,
            'suspensionReason': null,
            'createdAt': Timestamp.fromDate(now),
            'updatedAt': Timestamp.fromDate(now),
          });
          print('✅ Created new Firestore document for user: $userId');
        } else {
          print('✅ User document already exists for: $userId');
          print('   Role: ${userDoc.data()?['role']}');
          print('   Status: ${userDoc.data()?['status']}');
        }

        // Save login state
        await _authStateService.saveLoginState(userId: userId);
      }

      return userCredential;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      // Handle other errors (network, etc)
      throw Exception(
          'Google Sign-In gagal. Pastikan Google Sign-In sudah di-enable di Firebase Console.');
    }
  }

  // Sign out
  Future<void> signOut() async {
    await _firebaseService.auth.signOut();
    await _googleSignIn.signOut();
    await _authStateService.clearLoginState(); // Clear saved login state
  }

  // Check if user is logged in (from saved state)
  Future<bool> isLoggedIn() async {
    return await _authStateService.isLoggedIn();
  }

  // Get days since last login
  Future<int> getDaysSinceLogin() async {
    return await _authStateService.getDaysSinceLogin();
  }

  // Reset password
  Future<void> resetPassword(String email) async {
    try {
      await _firebaseService.auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // Update profile
  Future<void> updateProfile({String? displayName, String? photoURL}) async {
    try {
      await currentUser?.updateDisplayName(displayName);
      await currentUser?.updatePhotoURL(photoURL);
    } catch (e) {
      throw Exception('Gagal update profile: $e');
    }
  }

  // ========== NEW: Role-Based Features ==========

  /// Get user status from Firestore
  Future<String> getUserStatus(String userId) async {
    try {
      final doc = await _firestore.collection('users').doc(userId).get();
      if (!doc.exists) {
        return 'pending'; // Default for new users
      }
      return doc.data()?['status'] ?? 'pending';
    } catch (e) {
      throw Exception('Gagal mengecek status user: $e');
    }
  }

  /// Check if user can login (status is approved and not suspended)
  Future<bool> canUserLogin(String userId) async {
    try {
      final status = await getUserStatus(userId);
      return status == 'approved';
    } catch (e) {
      return false;
    }
  }

  /// Get user data from Firestore
  Future<UserModel?> getUserData(String userId) async {
    try {
      final doc = await _firestore.collection('users').doc(userId).get();
      if (!doc.exists) {
        return null;
      }
      return UserModel.fromJson(doc.data()!, userId);
    } catch (e) {
      throw Exception('Gagal mengambil data user: $e');
    }
  }

  /// Register with profile (self-registration with pending status)
  Future<UserCredential?> registerWithProfile({
    required String email,
    required String password,
    required String displayName,
    required String phoneNumber,
    required String address,
    required String userType, // 'siswa' | 'karyawan'
  }) async {
    try {
      // Create Firebase Auth user
      final credential =
          await _firebaseService.auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (credential.user != null) {
        // Update display name
        await credential.user!.updateDisplayName(displayName);

        // Determine role based on userType
        // karyawan -> instructor role, siswa -> user role
        final role = userType == 'karyawan' ? 'instructor' : 'user';

        // Create Firestore user document with pending status
        final now = DateTime.now();
        await _firestore.collection('users').doc(credential.user!.uid).set({
          'email': email,
          'displayName': displayName,
          'role': role,
          'status': 'pending', // Waiting for admin approval
          'userType': userType,
          'phoneNumber': phoneNumber,
          'address': address,
          'photoURL': null,
          'registrationDate': Timestamp.fromDate(now),
          'approvedBy': null,
          'approvedAt': null,
          'rejectionReason': null,
          'suspensionReason': null,
          'createdAt': Timestamp.fromDate(now),
          'updatedAt': Timestamp.fromDate(now),
        });

        // Note: Don't save login state yet - user needs approval first
      }

      return credential;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // Handle Firebase Auth exceptions
  String _handleAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'Email tidak terdaftar';
      case 'wrong-password':
        return 'Password salah';
      case 'email-already-in-use':
        return 'Email sudah digunakan';
      case 'weak-password':
        return 'Password terlalu lemah';
      case 'invalid-email':
        return 'Format email tidak valid';
      case 'user-disabled':
        return 'Akun telah dinonaktifkan';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan, coba lagi nanti';
      default:
        return 'Terjadi kesalahan: ${e.message}';
    }
  }
}
