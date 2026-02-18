import 'package:flutter/material.dart';
import '../../../../core/services/user_management_service.dart';
import '../../../../core/services/attendance_service.dart';
import '../../../../core/services/schedule_service.dart';
import '../../../../core/services/auth_service.dart';
import '../../widgets/admin/admin_app_bar.dart';
import '../../widgets/admin/admin_welcome_section.dart';
import '../../widgets/admin/admin_statistics_grid.dart';
import '../../widgets/admin/admin_quick_actions.dart';
import '../../widgets/admin/admin_drawer.dart';

class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({super.key});

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  final _userManagementService = UserManagementService();
  final _attendanceService = AttendanceService();
  final _scheduleService = ScheduleService();
  final _authService = AuthService();

  Map<String, int> _userStats = {};
  int _todayAttendance = 0;
  int _activeSchedules = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadStatistics();
  }

  Future<void> _loadStatistics() async {
    try {
      // Load user statistics
      final userStats = await _userManagementService.getUserStatistics();

      // Load today's attendance (get first value from stream)
      final attendanceList =
          await _attendanceService.getTodayAttendance().first;

      // Load schedule statistics
      final scheduleStats = await _scheduleService.getScheduleStatistics();

      // Count active schedules (upcoming + scheduled)
      final upcomingCount = scheduleStats['upcoming'] ?? 0;
      final scheduledCount = scheduleStats['scheduled'] ?? 0;
      final activeSchedules = upcomingCount + scheduledCount;

      setState(() {
        _userStats = userStats;
        _todayAttendance = attendanceList.length;
        _activeSchedules = activeSchedules;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal memuat statistik: $e')),
        );
      }
    }
  }

  void _handleRefresh() {
    setState(() => _isLoading = true);
    _loadStatistics();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AdminAppBar(
        onRefresh: _handleRefresh,
        authService: _authService,
      ),
      drawer: AdminDrawer(authService: _authService),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadStatistics,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Welcome Section
                    const AdminWelcomeSection(),
                    const SizedBox(height: 24),

                    // Statistics Cards
                    AdminStatisticsGrid(
                      userStats: _userStats,
                      todayAttendance: _todayAttendance,
                      activeSchedules: _activeSchedules,
                    ),
                    const SizedBox(height: 24),

                    // Quick Actions
                    const Text(
                      'Quick Actions',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const AdminQuickActions(),
                  ],
                ),
              ),
            ),
    );
  }
}
