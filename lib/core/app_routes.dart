import 'package:flutter/material.dart';

// Auth
import '../features/auth/screens/intro_screen.dart';
import '../features/auth/screens/login_page.dart';
import '../features/auth/screens/register_page.dart';
import '../features/auth/screens/forgot_password_page.dart';
import '../features/auth/screens/pending_approval_page.dart';

// Dashboard
import '../features/dashboard/dashboard_exports.dart';

// Admin
import '../features/admin/admin_exports.dart';

// Instructor
import '../features/instructor/screens/instructor_classes_page.dart';
import '../features/instructor/screens/instructor_debug_page.dart';
import '../features/instructor/screens/instructor_students_page.dart';
import '../features/instructor/screens/instructor_schedule_page.dart';
import '../features/instructor/screens/instructor_attendance_page.dart';
import '../features/instructor/screens/instructor_materials_page.dart';
import '../features/instructor/screens/instructor_messages_page.dart';
import '../features/instructor/screens/absence_approval_page.dart';
import '../features/instructor/screens/instructor_qr_page.dart';

// Student
import '../features/student/screens/absence_request_page.dart';
import '../features/student/screens/qr_attendance_scanner_page.dart';

// Materials & Schedules
import '../features/materials/screens/user_materials_page.dart';
import '../features/schedules/screens/user_schedules_page.dart';

// Profile
import '../features/profile/screens/account_page.dart';
import '../features/profile/screens/edit_profile_page.dart';
import '../features/profile/screens/change_password_page.dart';

// Settings
import '../features/settings/screens/setting_page.dart';
import '../features/settings/screens/accreditation_page.dart';

// Chat
import '../features/chat/screens/chat_bot_page.dart';

/// Centralized route name constants.
/// Use these instead of hardcoded strings throughout the app.
class AppRoutes {
  AppRoutes._();

  // ─── Auth ────────────────────────────────────────────────────────────────
  static const String intro = '/intro';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String pendingApproval = '/pending-approval';

  // ─── Admin ───────────────────────────────────────────────────────────────
  static const String adminSetup = '/admin-setup';
  static const String adminDashboard = '/admin/dashboard';
  static const String adminUsers = '/admin/users';
  static const String adminMaterials = '/admin/materials';
  static const String adminSchedules = '/admin/schedules';
  static const String adminNews = '/admin/news';
  static const String adminAttendance = '/admin/attendance';
  static const String adminClasses = '/admin/classes';
  static const String adminRooms = '/admin/rooms';
  static const String adminRecurringSchedules = '/admin/recurring-schedules';
  static const String adminQrSettings = '/admin/qr-settings';

  // ─── Instructor ──────────────────────────────────────────────────────────
  static const String instructorDashboard = '/instructor/dashboard';
  static const String instructorDebug = '/instructor/debug';
  static const String instructorClasses = '/instructor/classes';
  static const String instructorStudents = '/instructor/students';
  static const String instructorSchedule = '/instructor/schedule';
  static const String instructorAttendance = '/instructor/attendance';
  static const String instructorMaterials = '/instructor/materials';
  static const String instructorMessages = '/instructor/messages';
  static const String instructorAbsenceApproval =
      '/instructor/absence-approval';
  static const String instructorQrCodes = '/instructor/qr-codes';

  // ─── User / Student ──────────────────────────────────────────────────────
  static const String userDashboard = '/user/dashboard';
  static const String userAbsenceRequest = '/user/absence-request';
  static const String userQrScanner = '/user/qr-scanner';
  static const String userMaterials = '/user/materials';
  static const String userSchedules = '/user/schedules';

  // ─── Profile ─────────────────────────────────────────────────────────────
  static const String profile = '/profile';
  static const String profileEdit = '/profile/edit';
  static const String profileChangePassword = '/profile/change-password';

  // ─── Settings ────────────────────────────────────────────────────────────
  static const String settings = '/settings';
  static const String accreditation = '/accreditation';

  // ─── Chat ─────────────────────────────────────────────────────────────────
  static const String chatBot = '/chat-bot';

  // ─── Route Map ───────────────────────────────────────────────────────────
  /// Pass this to [MaterialApp.routes].
  static Map<String, WidgetBuilder> get routes => {
        intro: (_) => IntroScreen(),
        login: (_) => const LoginPage(),
        register: (_) => const RegisterPage(),
        forgotPassword: (_) => const ForgotPasswordPage(),
        pendingApproval: (_) => const PendingApprovalPage(),
        adminSetup: (_) => const AdminSetupPage(),
        userDashboard: (_) => const MainWrapper(),
        adminDashboard: (_) => const AdminDashboardPage(),
        instructorDashboard: (_) => const InstructorDashboardPage(),
        instructorDebug: (_) => const InstructorDebugPage(),
        instructorClasses: (_) => const InstructorClassesPage(),
        instructorStudents: (_) => const InstructorStudentsPage(),
        instructorSchedule: (_) => const InstructorSchedulePage(),
        instructorAttendance: (_) => const InstructorAttendancePage(),
        instructorMaterials: (_) => const InstructorMaterialsPage(),
        instructorMessages: (_) => const InstructorMessagesPage(),
        instructorAbsenceApproval: (_) => const AbsenceApprovalPage(),
        instructorQrCodes: (_) => const InstructorQRPage(),
        userAbsenceRequest: (_) => const AbsenceRequestPage(),
        userQrScanner: (_) => const QRAttendanceScannerPage(),
        adminUsers: (_) => const UserManagementPage(),
        adminMaterials: (_) => const MaterialManagementPage(),
        adminSchedules: (_) => const EventScheduleManagementPage(),
        adminNews: (_) => const NewsManagementPage(),
        adminAttendance: (_) => const AttendanceReportPage(),
        adminClasses: (_) => const ClassManagementPage(),
        adminRooms: (_) => const RoomManagementPage(),
        adminRecurringSchedules: (_) => const RecurringScheduleManagementPage(),
        adminQrSettings: (_) => const QRSettingsPage(),
        userMaterials: (_) => const UserMaterialsPage(),
        userSchedules: (_) => const UserSchedulesPage(),
        profile: (_) => const AccountPage(),
        settings: (_) => const SettingPage(),
        accreditation: (_) => const AccreditationPage(),
        chatBot: (_) => const ChatBotPage(),
        profileEdit: (_) => const EditProfilePage(),
        profileChangePassword: (_) => const ChangePasswordPage(),
      };
}
