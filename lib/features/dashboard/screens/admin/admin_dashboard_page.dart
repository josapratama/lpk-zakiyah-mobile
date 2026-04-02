import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/services/services_exports.dart';
import '../../../../core/providers/language_provider.dart';
import '../../widgets/admin/admin_app_bar.dart';
import '../../widgets/admin/admin_welcome_section.dart';
import '../../widgets/admin/admin_statistics_grid.dart';
import '../../widgets/admin/admin_quick_actions.dart';
import '../../widgets/admin/admin_drawer.dart';
import 'package:lpkzkyh/core/constants/constants.dart';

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
      final userStats = await _userManagementService.getUserStatistics();
      final attendanceList =
          await _attendanceService.getTodayAttendance().first;
      final scheduleStats = await _scheduleService.getScheduleStatistics();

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
        final lang = Provider.of<LanguageProvider>(context, listen: false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${lang.t('failed_to_load_stats')}: $e')),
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
    final lang = Provider.of<LanguageProvider>(context);

    return Scaffold(
      backgroundColor: AppColors.backgroundGrey,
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
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const AdminWelcomeSection(),
                    SizedBox(height: AppSpacing.xxl),
                    AdminStatisticsGrid(
                      userStats: _userStats,
                      todayAttendance: _todayAttendance,
                      activeSchedules: _activeSchedules,
                    ),
                    SizedBox(height: AppSpacing.xxl),
                    Text(
                      lang.t('quick_actions'),
                      style: const TextStyle(
                        fontSize: AppTypography.headlineMedium,
                        fontWeight: AppTypography.bold,
                      ),
                    ),
                    SizedBox(height: AppSpacing.lg),
                    const AdminQuickActions(),
                  ],
                ),
              ),
            ),
    );
  }
}
