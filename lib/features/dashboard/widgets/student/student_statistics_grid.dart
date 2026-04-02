import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart';
import '../../../../core/providers/language_provider.dart';
import 'package:lpkzkyh/core/constants/constants.dart';

class StudentStatisticsGrid extends StatelessWidget {
  const StudentStatisticsGrid({super.key});

  @override
  Widget build(BuildContext context) {
    final lang = Provider.of<LanguageProvider>(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            lang.t('your_statistics'),
            style: const TextStyle(
              fontSize: AppTypography.headlineSmall,
              fontWeight: AppTypography.bold,
            ),
          ),
          SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  icon: Iconsax.clipboard_tick,
                  title: lang.t('attendance'),
                  value: '95%',
                  color: Colors.green,
                ),
              ),
              SizedBox(width: AppSpacing.md),
              Expanded(
                child: _StatCard(
                  icon: Iconsax.medal_star,
                  title: lang.t('average_grade'),
                  value: '85',
                  color: Colors.blue,
                ),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  icon: Iconsax.task_square,
                  title: lang.t('completed_assignments'),
                  value: '12/15',
                  color: AppColors.accentTeal,
                ),
              ),
              SizedBox(width: AppSpacing.md),
              Expanded(
                child: _StatCard(
                  icon: Iconsax.chart,
                  title: lang.t('progress'),
                  value: '80%',
                  color: Colors.orange,
                ),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.xl),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: AppSpacing.roundedLg,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: AppSpacing.roundedSm,
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          SizedBox(height: AppSpacing.md),
          Text(
            title,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: AppTypography.labelMedium,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          SizedBox(height: AppSpacing.xs),
          Text(
            value,
            style: TextStyle(
              fontSize: AppTypography.headlineMedium,
              fontWeight: AppTypography.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
