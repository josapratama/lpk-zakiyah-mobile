import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'firebase_options.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

// Core
import 'core/routes/app_routes.dart';
import 'core/services/services_exports.dart';
import 'core/providers/language_provider.dart';

// Features - Auth
import 'features/auth/screens/intro_screen.dart';
import 'features/auth/screens/login_page.dart';
import 'features/auth/screens/register_page.dart';
import 'features/auth/screens/forgot_password_page.dart';
import 'features/auth/screens/pending_approval_page.dart';

// Features - Dashboard
import 'features/dashboard/dashboard_exports.dart';

// Features - Admin
import 'features/admin/admin_exports.dart';

// Features - Instructor
import 'features/instructor/screens/instructor_classes_page.dart';
import 'features/instructor/screens/instructor_debug_page.dart';
import 'features/instructor/screens/instructor_students_page.dart';
import 'features/instructor/screens/instructor_schedule_page.dart';
import 'features/instructor/screens/instructor_attendance_page.dart';
import 'features/instructor/screens/instructor_materials_page.dart';
import 'features/instructor/screens/instructor_messages_page.dart';
import 'features/instructor/screens/absence_approval_page.dart';
import 'features/instructor/screens/instructor_qr_page.dart';

// Features - Student
import 'features/student/screens/absence_request_page.dart';
import 'features/student/screens/qr_attendance_scanner_page.dart';

// Features - Materials
import 'features/materials/screens/user_materials_page.dart';

// Features - Schedules
import 'features/schedules/screens/user_schedules_page.dart';

// Features - Profile
import 'features/profile/screens/account_page.dart';
import 'features/profile/screens/edit_profile_page.dart';
import 'features/profile/screens/change_password_page.dart';

// Features - Settings
import 'features/settings/screens/setting_page.dart';
import 'features/settings/screens/accreditation_page.dart';

// Features - Chat
import 'features/chat/screens/chat_bot_page.dart';

// Features - Public
import 'features/public/screens/public_event_attendance_form_page.dart';

void main() async {
  // Ensure Flutter is initialized
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize date formatting for Indonesian locale
  await initializeDateFormatting('id_ID', null);

  // Initialize Firebase
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await dotenv.load(fileName: ".env");
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => LanguageProvider()..loadSavedLanguage(),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'LPK Zakiyah',
      initialRoute: '/',
      onGenerateRoute: (settings) {
        // Handle /attendance route with query parameters for public access
        if (settings.name?.startsWith('/attendance') == true) {
          final uri = Uri.parse(settings.name ?? '');
          final eventId = uri.queryParameters['event'];

          if (eventId == null || eventId.isEmpty) {
            return MaterialPageRoute(
              builder: (context) => const Scaffold(
                body: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.error_outline, size: 64, color: Colors.red),
                      SizedBox(height: 16),
                      Text(
                        'Invalid Event Link',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text('Event ID tidak ditemukan dalam URL'),
                    ],
                  ),
                ),
              ),
            );
          }

          return MaterialPageRoute(
            builder: (context) =>
                PublicEventAttendanceFormPage(scheduleId: eventId),
          );
        }

        // Check if root path should show public attendance or auth checker
        if (settings.name == '/') {
          // Check URL for attendance route in fragment (for Flutter web)
          final currentUri = Uri.base;
          if (currentUri.fragment.contains('/attendance')) {
            // Extract event ID from fragment
            final fragmentUri = Uri.parse(currentUri.fragment);
            final eventId = fragmentUri.queryParameters['event'];

            if (eventId != null && eventId.isNotEmpty) {
              return MaterialPageRoute(
                builder: (context) =>
                    PublicEventAttendanceFormPage(scheduleId: eventId),
              );
            }
          }

          // Default: show auth checker
          return MaterialPageRoute(builder: (context) => const AuthChecker());
        }

        return null;
      },
      routes: {
        AppRoutes.intro: (context) => IntroScreen(),
        AppRoutes.login: (context) => const LoginPage(),
        '/register': (context) => const RegisterPage(),
        '/forgot-password': (context) => const ForgotPasswordPage(),
        '/pending-approval': (context) => const PendingApprovalPage(),
        '/admin-setup': (context) =>
            const AdminSetupPage(), // 🔧 Setup admin pertama
        '/user/dashboard': (context) => const MainWrapper(),
        '/admin/dashboard': (context) => const AdminDashboardPage(),
        '/instructor/dashboard': (context) => const InstructorDashboardPage(),
        '/instructor/debug': (context) => const InstructorDebugPage(),
        '/instructor/classes': (context) => const InstructorClassesPage(),
        '/instructor/students': (context) => const InstructorStudentsPage(),
        '/instructor/schedule': (context) => const InstructorSchedulePage(),
        '/instructor/attendance': (context) => const InstructorAttendancePage(),
        '/instructor/materials': (context) => const InstructorMaterialsPage(),
        '/instructor/messages': (context) => const InstructorMessagesPage(),
        '/instructor/absence-approval': (context) =>
            const AbsenceApprovalPage(),
        '/instructor/qr-codes': (context) => const InstructorQRPage(),
        '/user/absence-request': (context) => const AbsenceRequestPage(),
        '/user/qr-scanner': (context) => const QRAttendanceScannerPage(),
        '/admin/users': (context) => const UserManagementPage(),
        '/admin/materials': (context) => const MaterialManagementPage(),
        '/admin/schedules': (context) => const EventScheduleManagementPage(),
        '/admin/news': (context) => const NewsManagementPage(),
        '/admin/attendance': (context) => const AttendanceReportPage(),
        '/admin/classes': (context) => const ClassManagementPage(),
        '/admin/rooms': (context) => const RoomManagementPage(),
        '/admin/recurring-schedules': (context) =>
            const RecurringScheduleManagementPage(),
        '/admin/qr-settings': (context) => const QRSettingsPage(),
        '/user/materials': (context) => const UserMaterialsPage(),
        '/user/schedules': (context) => const UserSchedulesPage(),
        '/profile': (context) => const AccountPage(),
        '/settings': (context) => const SettingPage(),
        '/accreditation': (context) => const AccreditationPage(),
        '/chat-bot': (context) => const ChatBotPage(),
        // Profile & Settings Routes
        '/profile/edit': (context) => const EditProfilePage(),
        '/profile/change-password': (context) => const ChangePasswordPage(),
      },
    );
  }
}

/// Widget untuk mengecek status login saat app start
class AuthChecker extends StatefulWidget {
  const AuthChecker({super.key});

  @override
  State<AuthChecker> createState() => _AuthCheckerState();
}

class _AuthCheckerState extends State<AuthChecker> {
  final AuthService _authService = AuthService();
  final RouteGuardService _routeGuard = RouteGuardService();

  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }

  Future<void> _checkLoginStatus() async {
    // IMPORTANT: Check if this is a public attendance URL FIRST
    // This must be checked BEFORE any authentication logic
    final currentUri = Uri.base;

    // Check both path and fragment for /attendance route
    final isPublicAttendance = currentUri.path.contains('/attendance') ||
        currentUri.fragment.contains('/attendance');

    if (isPublicAttendance) {
      // Extract event ID from URL
      String? eventId;

      // Try to get from fragment first (Flutter web uses hash routing)
      if (currentUri.fragment.contains('/attendance')) {
        final fragmentPath = currentUri.fragment;
        final queryStart = fragmentPath.indexOf('?');
        if (queryStart != -1) {
          final queryString = fragmentPath.substring(queryStart + 1);
          final params = Uri.splitQueryString(queryString);
          eventId = params['event'];
        }
      }

      // Try to get from path query parameters
      if (eventId == null) {
        eventId = currentUri.queryParameters['event'];
      }

      if (eventId != null && eventId.isNotEmpty && mounted) {
        // Navigate to public attendance form WITHOUT authentication
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) =>
                PublicEventAttendanceFormPage(scheduleId: eventId!),
          ),
        );
        return;
      }
    }

    // Normal authentication flow for other routes
    final isLoggedIn = await _authService.isLoggedIn();

    if (!mounted) return;

    if (!isLoggedIn) {
      // User is not logged in or session expired, go to intro
      Navigator.pushReplacementNamed(context, AppRoutes.intro);
      return;
    }

    // User is logged in, check their status and role
    final currentUser = _authService.currentUser;
    if (currentUser == null) {
      Navigator.pushReplacementNamed(context, AppRoutes.intro);
      return;
    }

    try {
      // Get initial route based on user status and role
      final initialRoute = await _routeGuard.getInitialRoute(currentUser.uid);

      if (mounted) {
        Navigator.pushReplacementNamed(context, initialRoute);
      }
    } catch (e) {
      // On error, go to login
      if (mounted) {
        Navigator.pushReplacementNamed(context, AppRoutes.login);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Show loading screen while checking
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 130, 160, 130),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset('assets/r.png', height: 120),
            const SizedBox(height: 30),
            const CircularProgressIndicator(color: Colors.white),
            const SizedBox(height: 20),
            const Text(
              'LPK Zakiyah',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
