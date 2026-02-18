import 'auth_service.dart';

/// Service untuk mengelola route access control
class RouteGuardService {
  final AuthService _authService = AuthService();

  // Admin-only routes
  static const List<String> adminRoutes = [
    '/admin/dashboard',
    '/admin/users',
    '/admin/materials',
    '/admin/schedules',
    '/admin/qr-generator',
    '/admin/reports',
  ];

  // User-only routes
  static const List<String> userRoutes = [
    '/user/dashboard',
    '/user/materials',
    '/user/schedules',
    '/user/attendance',
  ];

  /// Check if user can access a specific route
  Future<bool> canAccessRoute(String route, String userId) async {
    try {
      final userData = await _authService.getUserData(userId);
      if (userData == null) return false;

      // Check if user can login
      if (!userData.canLogin) return false;

      // Admin can access all routes
      if (userData.isAdmin) return true;

      // Check if route is admin-only
      if (isAdminRoute(route)) return false;

      // User can access user routes
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Get initial route based on user role and status
  Future<String> getInitialRoute(String userId) async {
    try {
      final userData = await _authService.getUserData(userId);

      // If user data doesn't exist, return to pending approval
      // (This shouldn't happen with the new Google Sign-In logic, but as a safety net)
      if (userData == null) {
        return '/pending-approval';
      }

      // Check status first
      if (userData.isPending) {
        return '/pending-approval';
      }

      if (userData.isRejected) {
        return '/registration-rejected';
      }

      if (userData.isSuspended) {
        return '/account-suspended';
      }

      // Route based on role
      if (userData.isAdmin) {
        return '/admin/dashboard';
      } else if (userData.isInstructor) {
        return '/instructor/dashboard';
      } else {
        return '/user/dashboard';
      }
    } catch (e) {
      return '/login';
    }
  }

  /// Check if route is admin-only
  bool isAdminRoute(String route) {
    return adminRoutes.any((adminRoute) => route.startsWith(adminRoute));
  }

  /// Check if route is user-only
  bool isUserRoute(String route) {
    return userRoutes.any((userRoute) => route.startsWith(userRoute));
  }

  /// Get user role from Firebase
  Future<String?> getUserRole(String userId) async {
    try {
      final userData = await _authService.getUserData(userId);
      return userData?.role;
    } catch (e) {
      return null;
    }
  }
}
