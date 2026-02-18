import 'package:shared_preferences/shared_preferences.dart';

/// Service untuk mengelola state authentication
class AuthStateService {
  static const String _keyIsLoggedIn = 'is_logged_in';
  static const String _keyLoginTimestamp = 'login_timestamp';
  static const String _keyUserId = 'user_id';
  static const int _maxDaysLoggedIn = 3; // Auto logout setelah 3 hari

  // Singleton pattern
  static final AuthStateService _instance = AuthStateService._internal();
  factory AuthStateService() => _instance;
  AuthStateService._internal();

  /// Save login state
  Future<void> saveLoginState({
    required String userId,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyIsLoggedIn, true);
    await prefs.setString(_keyUserId, userId);
    await prefs.setInt(
        _keyLoginTimestamp, DateTime.now().millisecondsSinceEpoch);
  }

  /// Check if user is logged in and session is still valid
  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    final isLoggedIn = prefs.getBool(_keyIsLoggedIn) ?? false;

    if (!isLoggedIn) return false;

    // Check if session expired (3 days)
    final loginTimestamp = prefs.getInt(_keyLoginTimestamp);
    if (loginTimestamp == null) return false;

    final loginDate = DateTime.fromMillisecondsSinceEpoch(loginTimestamp);
    final now = DateTime.now();
    final difference = now.difference(loginDate);

    // If more than 3 days, auto logout
    if (difference.inDays >= _maxDaysLoggedIn) {
      await clearLoginState();
      return false;
    }

    return true;
  }

  /// Get saved user ID
  Future<String?> getSavedUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyUserId);
  }

  /// Get days since last login
  Future<int> getDaysSinceLogin() async {
    final prefs = await SharedPreferences.getInstance();
    final loginTimestamp = prefs.getInt(_keyLoginTimestamp);

    if (loginTimestamp == null) return 0;

    final loginDate = DateTime.fromMillisecondsSinceEpoch(loginTimestamp);
    final now = DateTime.now();
    return now.difference(loginDate).inDays;
  }

  /// Clear login state (logout)
  Future<void> clearLoginState() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyIsLoggedIn);
    await prefs.remove(_keyLoginTimestamp);
    await prefs.remove(_keyUserId);
  }

  /// Update login timestamp (refresh session)
  Future<void> refreshSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(
        _keyLoginTimestamp, DateTime.now().millisecondsSinceEpoch);
  }
}
