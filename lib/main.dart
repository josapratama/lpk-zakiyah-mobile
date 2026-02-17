import 'package:flutter/material.dart';

// Core
import 'core/routes/app_routes.dart';

// Features - Auth
import 'features/auth/screens/intro_screen.dart';
import 'features/auth/screens/login_page.dart';
import 'features/auth/screens/sign_in_screen.dart';

// Features - Dashboard
import 'features/dashboard/screens/dashboard_page.dart';

// Features - Absensi
import 'features/absensi/screens/absensi_karyawan_page.dart';

// Features - Profile
import 'features/profile/screens/akun_page.dart';

// Features - Settings
import 'features/settings/screens/setting_page.dart';

// Features - Chat
import 'features/chat/screens/chat_bot_page.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'LPK Zakiyah',
      initialRoute: AppRoutes.intro,
      routes: {
        AppRoutes.intro: (context) => IntroScreen(),
        AppRoutes.login: (context) => LoginPage(),
        AppRoutes.signIn: (context) => SignInPage(),
        AppRoutes.dashboard: (context) => DashboardPage(),
        AppRoutes.absensiKaryawan: (context) => AbsensiKaryawanPage(),
        AppRoutes.akun: (context) => AkunPage(),
        AppRoutes.setting: (context) => SettingPage(),
        AppRoutes.chatBot: (context) => ChatBotPage(),
      },
    );
  }
}
