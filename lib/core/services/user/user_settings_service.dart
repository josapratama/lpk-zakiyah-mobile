import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/user_settings_model.dart';

class UserSettingsService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference get _settingsCollection =>
      _firestore.collection('user_settings');

  // Get user settings
  Future<UserSettingsModel> getUserSettings(String userId) async {
    try {
      final doc = await _settingsCollection.doc(userId).get();

      if (doc.exists) {
        return UserSettingsModel.fromFirestore(doc);
      } else {
        // Create default settings if not exists
        final defaultSettings = UserSettingsModel.defaults(userId);
        await _settingsCollection
            .doc(userId)
            .set(defaultSettings.toFirestore());
        return defaultSettings;
      }
    } catch (e) {
      throw Exception('Failed to get user settings: $e');
    }
  }

  // Get user settings stream
  Stream<UserSettingsModel> getUserSettingsStream(String userId) {
    return _settingsCollection.doc(userId).snapshots().map((doc) {
      if (doc.exists) {
        return UserSettingsModel.fromFirestore(doc);
      } else {
        return UserSettingsModel.defaults(userId);
      }
    });
  }

  // Update notification settings
  Future<void> updateNotificationSettings(
    String userId,
    NotificationSettings notifications,
  ) async {
    try {
      await _settingsCollection.doc(userId).set({
        'notifications': notifications.toMap(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      throw Exception('Failed to update notification settings: $e');
    }
  }

  // Update privacy settings
  Future<void> updatePrivacySettings(
    String userId,
    PrivacySettings privacy,
  ) async {
    try {
      await _settingsCollection.doc(userId).set({
        'privacy': privacy.toMap(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      throw Exception('Failed to update privacy settings: $e');
    }
  }

  // Toggle specific notification
  Future<void> toggleNotification(
    String userId,
    String notificationType,
    bool enabled,
  ) async {
    try {
      await _settingsCollection.doc(userId).set({
        'notifications.$notificationType': enabled,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      throw Exception('Failed to toggle notification: $e');
    }
  }

  // Toggle chat enabled
  Future<void> toggleChat(String userId, bool enabled) async {
    try {
      await _settingsCollection.doc(userId).set({
        'privacy.chatEnabled': enabled,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      throw Exception('Failed to toggle chat: $e');
    }
  }

  // Delete user settings
  Future<void> deleteUserSettings(String userId) async {
    try {
      await _settingsCollection.doc(userId).delete();
    } catch (e) {
      throw Exception('Failed to delete user settings: $e');
    }
  }
}
