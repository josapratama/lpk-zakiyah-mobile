import 'package:flutter/material.dart';
import '../../../../core/services/auth_service.dart';
import '../../../../core/services/class_service.dart';
import '../../../../core/services/attendance_service.dart';
import '../../widgets/instructor/instructor_app_bar.dart';
import '../../widgets/instructor/instructor_welcome_section.dart';
import '../../widgets/instructor/instructor_statistics_grid.dart';
import '../../widgets/instructor/instructor_quick_actions.dart';
import '../../widgets/instructor/instructor_drawer.dart';

class InstructorDashboardPage extends StatefulWidget {
  const InstructorDashboardPage({super.key});

  @override
  State<InstructorDashboardPage> createState() =>
      _InstructorDashboardPageState();
}

class _InstructorDashboardPageState extends State<InstructorDashboardPage> {
  final _authService = AuthService();
  final _classService = ClassService();
  final _attendanceService = AttendanceService();

  int _myClasses = 0;
  int _activeStudents = 0;
  int _todaySchedules = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadStatistics();
  }

  Future<void> _loadStatistics() async {
    try {
      final user = _authService.currentUser;
      if (user == null) return;

      // Load instructor's classes
      final classes = await _classService.getInstructorClasses(user.uid);

      // Count active students across all classes
      int totalStudents = 0;
      for (var classItem in classes) {
        final enrollments =
            await _classService.getClassEnrollments(classItem.id);
        totalStudents += enrollments.length;
      }

      // Load today's schedules (simplified - you may need to adjust)
      final todaySchedules = classes.length; // Placeholder

      setState(() {
        _myClasses = classes.length;
        _activeStudents = totalStudents;
        _todaySchedules = todaySchedules;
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
      appBar: InstructorAppBar(
        onRefresh: _handleRefresh,
        authService: _authService,
      ),
      drawer: InstructorDrawer(authService: _authService),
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
                    const InstructorWelcomeSection(),
                    const SizedBox(height: 24),

                    // Statistics Cards
                    InstructorStatisticsGrid(
                      myClasses: _myClasses,
                      activeStudents: _activeStudents,
                      todaySchedules: _todaySchedules,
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
                    const InstructorQuickActions(),
                  ],
                ),
              ),
            ),
    );
  }
}
