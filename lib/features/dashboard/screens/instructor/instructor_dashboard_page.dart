import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/services/services_exports.dart';
import '../../../../core/providers/language_provider.dart';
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

      final classes = await _classService.getInstructorClasses(user.uid);

      int totalStudents = 0;
      for (var classItem in classes) {
        final enrollments =
            await _classService.getClassEnrollments(classItem.id);
        totalStudents += enrollments.length;
      }

      final todaySchedules = classes.length;

      setState(() {
        _myClasses = classes.length;
        _activeStudents = totalStudents;
        _todaySchedules = todaySchedules;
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
                    const InstructorWelcomeSection(),
                    const SizedBox(height: 24),
                    InstructorStatisticsGrid(
                      myClasses: _myClasses,
                      activeStudents: _activeStudents,
                      todaySchedules: _todaySchedules,
                    ),
                    const SizedBox(height: 24),
                    Text(
                      lang.t('quick_actions'),
                      style: const TextStyle(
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
