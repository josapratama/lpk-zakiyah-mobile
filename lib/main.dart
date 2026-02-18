import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';

// Core
import 'core/routes/app_routes.dart';
import 'core/services/auth/auth_service.dart';
import 'core/services/auth/route_guard_service.dart';
import 'core/providers/language_provider.dart';

// Features - Auth
import 'features/auth/screens/intro_screen.dart';
import 'features/auth/screens/login_page.dart';
import 'features/auth/screens/register_page.dart';
import 'features/auth/screens/pending_approval_page.dart';

// Features - Dashboard
import 'features/dashboard/screens/main_wrapper.dart';
import 'features/dashboard/screens/admin/admin_dashboard_page.dart';
import 'features/dashboard/screens/instructor/instructor_dashboard_page.dart';

// Features - Admin
import 'features/admin/screens/user_management/user_management_page.dart';
import 'features/admin/screens/material_management/material_management_page.dart';
import 'features/admin/screens/schedule_management/event_schedule_management_page.dart';
import 'features/admin/screens/user_management/admin_setup_page.dart';
import 'features/admin/screens/reports/attendance_report_page.dart';
import 'features/admin/screens/class_management/class_management_page.dart';
import 'features/admin/screens/room_management/room_management_page.dart';
import 'features/admin/screens/schedule_management/recurring_schedule_management_page.dart';
import 'features/admin/screens/news_management/news_management_page.dart';

// Features - Materials
import 'features/materials/screens/user_materials_page.dart';

// Features - Schedules
import 'features/schedules/screens/user_schedules_page.dart';

// Features - Absensi
import 'features/absensi/screens/absensi_karyawan_page.dart';
import 'features/absensi/screens/admin_qr_generator_page.dart';

// Features - Profile
import 'features/profile/screens/akun_page.dart';

// Features - Settings
import 'features/settings/screens/setting_page.dart';
import 'features/settings/screens/admin_settings_page.dart'
    hide AdminUserManagementPage;

// Features - Chat
import 'features/chat/screens/chat_bot_page.dart';

// Features - Public
import 'features/public/screens/public_event_attendance_form_page.dart';

void main() async {
  // Ensure Flutter is initialized
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
            create: (_) => LanguageProvider()..loadSavedLanguage()),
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
      routes: {
        '/': (context) => const AuthChecker(),
        AppRoutes.intro: (context) => IntroScreen(),
        AppRoutes.login: (context) => const LoginPage(),
        '/register': (context) => const RegisterPage(),
        '/pending-approval': (context) => const PendingApprovalPage(),
        '/admin-setup': (context) =>
            const AdminSetupPage(), // 🔧 Setup admin pertama
        '/user/dashboard': (context) => const MainWrapper(),
        '/admin/dashboard': (context) => const AdminDashboardPage(),
        '/instructor/dashboard': (context) => const InstructorDashboardPage(),
        '/admin/users': (context) => const UserManagementPage(),
        '/admin/materials': (context) => const MaterialManagementPage(),
        '/admin/schedules': (context) => const EventScheduleManagementPage(),
        '/admin/news': (context) => const NewsManagementPage(),
        '/admin/attendance': (context) => const AttendanceReportPage(),
        '/admin/classes': (context) => const ClassManagementPage(),
        '/admin/rooms': (context) => const RoomManagementPage(),
        '/admin/recurring-schedules': (context) =>
            const RecurringScheduleManagementPage(),
        '/user/materials': (context) => const UserMaterialsPage(),
        '/user/schedules': (context) => const UserSchedulesPage(),
        // Public attendance form (accessible without login)
        '/attendance': (context) {
          // Get event ID from route arguments
          final args = ModalRoute.of(context)?.settings.arguments
              as Map<String, dynamic>?;
          final eventId = args?['event'] as String?;
          if (eventId == null) {
            return const Scaffold(
              body: Center(child: Text('Invalid event link')),
            );
          }
          return PublicEventAttendanceFormPage(scheduleId: eventId);
        },
        AppRoutes.dashboard: (context) => const MainWrapper(),
        AppRoutes.absensiKaryawan: (context) => AbsensiKaryawanPage(),
        AppRoutes.akun: (context) => AkunPage(),
        AppRoutes.setting: (context) => const SettingPage(),
        AppRoutes.chatBot: (context) => ChatBotPage(),
        '/admin-settings': (context) => const AdminSettingsPage(),
        '/admin-qr-generator': (context) => const AdminQRGeneratorPage(),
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
    // Check if user is logged in and session is still valid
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
            Image.asset(
              'assets/r.png',
              height: 120,
            ),
            const SizedBox(height: 30),
            const CircularProgressIndicator(
              color: Colors.white,
            ),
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
