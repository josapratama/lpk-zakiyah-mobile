import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:lpkzkyh/core/constants/constants.dart';
import '../models/grade_model.dart';
import '../widgets/grade_card.dart';

class CheckGradesPage extends StatefulWidget {
  const CheckGradesPage({super.key});

  @override
  State<CheckGradesPage> createState() => _CheckGradesPageState();
}

class _CheckGradesPageState extends State<CheckGradesPage> {
  String _selectedPeriod = '2025';
  final List<String> _periods = ['2023', '2024', '2025'];

  // Mock data - replace with real service
  final List<GradeItem> _grades = const [
    GradeItem(
        subject: 'Bahasa Jepang',
        midScore: 88,
        finalScore: 90,
        taskScore: 85,
        attendanceScore: 95),
    GradeItem(
        subject: 'Budaya Kerja',
        midScore: 75,
        finalScore: 78,
        taskScore: 80,
        attendanceScore: 90),
    GradeItem(
        subject: 'Keselamatan Kerja',
        midScore: 92,
        finalScore: 88,
        taskScore: 90,
        attendanceScore: 100),
    GradeItem(
        subject: 'Komunikasi',
        midScore: 65,
        finalScore: 70,
        taskScore: 72,
        attendanceScore: 85),
    GradeItem(
        subject: 'Teknik Dasar',
        midScore: 70,
        finalScore: 75,
        taskScore: 68,
        attendanceScore: 90),
    GradeItem(
        subject: 'Etika Profesi',
        midScore: 83,
        finalScore: 85,
        taskScore: 88,
        attendanceScore: 95),
  ];

  double get _overallAverage =>
      _grades.fold(0.0, (sum, g) => sum + g.average) / _grades.length;

  int get _passCount => _grades.where((g) => g.status == 'Lulus').length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundGrey,
      appBar: AppBar(
        title:
            const Text('Nilai', style: AppTypography.appBarTitle),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Column(
        children: [
          _buildSummaryHeader(),
          Expanded(
            child: ListView(
              padding: AppSpacing.pagePadding,
              children: [
                _buildPeriodSelector(),
                SizedBox(height: AppSpacing.lg),
                ..._grades.map((g) => GradeCard(item: g)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryHeader() {
    return Container(
      color: AppColors.primary,
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Row(
        children: [
          _buildSummaryStat('Rata-rata', _overallAverage.toStringAsFixed(1),
              Iconsax.medal_star),
          _buildDivider(),
          _buildSummaryStat(
              'Lulus', '$_passCount/${_grades.length}', Iconsax.tick_circle),
          _buildDivider(),
          _buildSummaryStat('Periode', _selectedPeriod, Iconsax.calendar_1),
        ],
      ),
    );
  }

  Widget _buildSummaryStat(String label, String value, IconData icon) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: Colors.white70, size: 18),
          const SizedBox(height: 6),
          Text(value,
              style: const TextStyle(
                  color: AppColors.cardBackground,
                  fontSize: AppTypography.headlineSmall,
                  fontWeight: AppTypography.bold)),
          Text(label,
              style: const TextStyle(color: Colors.white70, fontSize: AppTypography.labelSmall)),
        ],
      ),
    );
  }

  Widget _buildDivider() => Container(
        height: 40,
        width: 1,
        color: Colors.white.withValues(alpha: 0.3),
      );

  Widget _buildPeriodSelector() {
    return Row(
      children: [
        const Text('Periode:',
            style: TextStyle(fontWeight: AppTypography.semiBold, fontSize: AppTypography.titleSmall)),
        SizedBox(width: AppSpacing.md),
        ..._periods.map((p) => Padding(
              padding: const EdgeInsets.only(right: 8),
              child: GestureDetector(
                onTap: () => setState(() => _selectedPeriod = p),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color:
                        _selectedPeriod == p ? AppColors.primary : Colors.white,
                    borderRadius: AppSpacing.roundedFull,
                    border: Border.all(
                      color: _selectedPeriod == p
                          ? AppColors.primary
                          : AppColors.divider!,
                    ),
                  ),
                  child: Text(
                    p,
                    style: TextStyle(
                      color: _selectedPeriod == p
                          ? Colors.white
                          : AppColors.textPrimary,
                      fontWeight: AppTypography.semiBold,
                      fontSize: AppTypography.bodySmall,
                    ),
                  ),
                ),
              ),
            )),
      ],
    );
  }
}
