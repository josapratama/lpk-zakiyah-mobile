import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/services/attendance_service.dart';
import '../../../core/providers/language_provider.dart';
import '../../auth/screens/login_page.dart';
import '../widgets/dashboard_app_bar.dart';
import '../widgets/dashboard_header.dart';
import '../widgets/attendance_reminder_card.dart';
import '../widgets/statistics_section.dart';
import '../widgets/quick_actions_grid.dart';
import '../widgets/recent_news_carousel.dart';
import '../widgets/dashboard_drawer.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final AuthService _authService = AuthService();
  final AttendanceService _attendanceService = AttendanceService();
  DateTime _selectedDate = DateTime.now();
  bool _hasCheckedInToday = false;
  bool _isLoadingAttendance = true;

  @override
  void initState() {
    super.initState();
    _checkAttendanceStatus();
  }

  Future<void> _checkAttendanceStatus() async {
    final user = _authService.currentUser;
    if (user != null) {
      final hasCheckedIn = await _attendanceService.hasCheckedInToday(user.uid);
      setState(() {
        _hasCheckedInToday = hasCheckedIn;
        _isLoadingAttendance = false;
      });
    } else {
      setState(() => _isLoadingAttendance = false);
    }
  }

  void _logout() async {
    try {
      await _authService.signOut();

      if (mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const LoginPage()),
          (Route<dynamic> route) => false,
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal logout: $e')),
        );
      }
    }
  }

  void _selectDate() async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );

    if (pickedDate != null && pickedDate != _selectedDate) {
      setState(() {
        _selectedDate = pickedDate;
      });
    }
  }

  void _showLogoutDialog() {
    final lang = Provider.of<LanguageProvider>(context, listen: false);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Row(
          children: [
            const Icon(Iconsax.logout, color: Colors.red),
            const SizedBox(width: 12),
            Text(lang.t('logout')),
          ],
        ),
        content: const Text('Apakah Anda yakin ingin keluar?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              lang.t('cancel'),
              style: const TextStyle(color: Colors.grey),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _logout();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(lang.t('logout')),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 255, 255, 255),
      appBar: const DashboardAppBar(),
      drawer: DashboardDrawer(
        authService: _authService,
        onLogout: _showLogoutDialog,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header with Calendar
            DashboardHeader(
              selectedDate: _selectedDate,
              onDateTap: _selectDate,
              authService: _authService,
            ),

            // Attendance Reminder Card
            AttendanceReminderCard(
              hasCheckedInToday: _hasCheckedInToday,
              isLoading: _isLoadingAttendance,
            ),

            // Statistics Cards
            const StatisticsSection(),

            // Quick Actions
            const QuickActionsGrid(),

            // Recent News
            const RecentNewsCarousel(),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
