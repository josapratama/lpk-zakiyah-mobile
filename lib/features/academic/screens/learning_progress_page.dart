import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import '../models/progress_model.dart';
import '../widgets/progress_hero_card.dart';
import '../widgets/progress_tab_bar.dart';
import '../widgets/progress_overview_tab.dart';
import '../widgets/progress_subjects_tab.dart';
import 'package:lpkzkyh/core/constants/constants.dart';

class LearningProgressPage extends StatefulWidget {
  const LearningProgressPage({super.key});

  @override
  State<LearningProgressPage> createState() => _LearningProgressPageState();
}

class _LearningProgressPageState extends State<LearningProgressPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _fadeAnim;
  int _selectedTab = 0;

  // Mock data - replace with real service calls
  static const double _overallProgress = 0.72;
  static const double _attendanceRate = 0.95;
  static const double _assignmentRate = 0.80;
  static const double _gradeAvg = 85.0;

  final List<SubjectProgress> _subjects = [
    SubjectProgress(
        'Bahasa Jepang', 0.88, AppColors.primary, Iconsax.language_square),
    SubjectProgress(
        'Budaya Kerja', 0.75, AppColors.accentTeal, Iconsax.briefcase),
    SubjectProgress(
        'Keselamatan Kerja', 0.92, Colors.orange, Iconsax.shield_tick),
    SubjectProgress('Komunikasi', 0.65, Colors.blue, Iconsax.message),
    SubjectProgress('Teknik Dasar', 0.70, Colors.purple, Iconsax.cpu),
    SubjectProgress('Etika Profesi', 0.83, Colors.red, Iconsax.star),
  ];

  final List<ActivityItem> _recentActivity = [
    ActivityItem('Tugas Bahasa Jepang dikumpulkan', '2 jam lalu',
        Iconsax.document_upload, AppColors.primary),
    ActivityItem('Absensi hari ini tercatat', '5 jam lalu',
        Iconsax.clipboard_tick, Colors.green),
    ActivityItem('Nilai Budaya Kerja diperbarui', '1 hari lalu',
        Iconsax.medal_star, Colors.orange),
    ActivityItem(
        'Materi baru tersedia', '2 hari lalu', Iconsax.book, Colors.blue),
    ActivityItem('Kuis Keselamatan Kerja selesai', '3 hari lalu',
        Iconsax.task_square, AppColors.accentTeal),
  ];

  final List<TargetItem> _monthlyTargets = [
    TargetItem('Kehadiran 90%+', _attendanceRate, AppColors.primary),
    TargetItem('Selesaikan 10 Tugas', 0.80, Colors.orange),
    TargetItem('Nilai Rata-rata 80+', 0.85, Colors.blue),
  ];

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundGrey,
      appBar: AppBar(
        title: const Text('Progress Belajar',
            style: TextStyle(fontWeight: AppTypography.bold)),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
              icon: const Icon(Iconsax.share),
              onPressed: () {},
              tooltip: 'Bagikan'),
        ],
      ),
      body: FadeTransition(
        opacity: _fadeAnim,
        child: SingleChildScrollView(
          child: Column(
            children: [
              ProgressHeroCard(
                overallProgress: _overallProgress,
                attendanceRate: _attendanceRate,
                assignmentRate: _assignmentRate,
                gradeAvg: _gradeAvg,
              ),
              ProgressTabBar(
                selectedIndex: _selectedTab,
                onTabChanged: (i) => setState(() => _selectedTab = i),
                tabs: const ['Ringkasan', 'Per Mata Pelajaran'],
              ),
              _selectedTab == 0
                  ? ProgressOverviewTab(
                      recentActivity: _recentActivity,
                      monthlyTargets: _monthlyTargets,
                    )
                  : ProgressSubjectsTab(subjects: _subjects),
              SizedBox(height: AppSpacing.xxl),
            ],
          ),
        ),
      ),
    );
  }
}
