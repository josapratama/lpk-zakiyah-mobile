import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart';
import '../../../../core/services/auth_service.dart';
import '../../../../core/services/attendance_service.dart';
import '../../../../core/providers/language_provider.dart';
import '../../../auth/screens/login_page.dart';
import '../../widgets/student/student_app_bar.dart';
import '../../widgets/student/student_header.dart';
import '../../widgets/student/student_attendance_reminder.dart';
import '../../widgets/student/student_statistics_grid.dart';
import '../../widgets/student/student_quick_actions.dart';
import '../../widgets/student/student_news_carousel.dart';
import '../../widgets/student/student_drawer.dart';

class StudentDashboardPage extends StatefulWidget {
  const StudentDashboardPage({super.key});

  @override
  State<StudentDashboardPage> createState() => _StudentDashboardPageState();
}

class _StudentDashboardPageState extends State<StudentDashboardPage> {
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
      appBar: const StudentAppBar(),
      drawer: StudentDrawer(
        authService: _authService,
        onLogout: _showLogoutDialog,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header with Calendar
            StudentHeader(
              selectedDate: _selectedDate,
              onDateTap: _selectDate,
              authService: _authService,
            ),

            // Attendance Reminder Card
            StudentAttendanceReminder(
              hasCheckedInToday: _hasCheckedInToday,
              isLoading: _isLoadingAttendance,
            ),

            // Statistics Cards
            const StudentStatisticsGrid(),

            // Quick Actions
            const StudentQuickActions(),

            // Recent News
            const StudentNewsCarousel(),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
