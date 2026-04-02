import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:lpkzkyh/core/constants/constants.dart';

class ProgressHeroCard extends StatelessWidget {
  final double overallProgress;
  final double attendanceRate;
  final double assignmentRate;
  final double gradeAvg;

  const ProgressHeroCard({
    super.key,
    required this.overallProgress,
    required this.attendanceRate,
    required this.assignmentRate,
    required this.gradeAvg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(AppSpacing.radiusXxl),
          bottomRight: Radius.circular(AppSpacing.radiusXxl),
        ),
      ),
      padding: EdgeInsets.fromLTRB(
          AppSpacing.xxl, AppSpacing.sm, AppSpacing.xxl, AppSpacing.xxxl),
      child: Column(
        children: [
          Row(
            children: [
              _buildCircularProgress(),
              SizedBox(width: AppSpacing.xl),
              Expanded(child: _buildDescription()),
            ],
          ),
          SizedBox(height: AppSpacing.xl),
          _buildMiniStats(),
        ],
      ),
    );
  }

  Widget _buildCircularProgress() {
    return SizedBox(
      width: 110,
      height: 110,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: 110,
            height: 110,
            child: CircularProgressIndicator(
              value: overallProgress,
              strokeWidth: 10,
              backgroundColor: AppColors.background.withValues(alpha: 0.3),
              valueColor: const AlwaysStoppedAnimation(Colors.white),
              strokeCap: StrokeCap.round,
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${(overallProgress * 100).toInt()}%',
                style: TextStyle(
                  color: AppColors.cardBackground,
                  fontSize: AppTypography.displaySmall,
                  fontWeight: AppTypography.bold,
                ),
              ),
              Text(
                'Overall',
                style: TextStyle(
                    color: Colors.white70, fontSize: AppTypography.labelSmall),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDescription() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Progress Keseluruhan',
          style: TextStyle(
            color: AppColors.cardBackground,
            fontSize: AppTypography.titleLarge,
            fontWeight: AppTypography.bold,
          ),
        ),
        SizedBox(height: AppSpacing.xs),
        Text(
          'Semester ini kamu sudah menyelesaikan ${(overallProgress * 100).toInt()}% dari target belajar.',
          style: TextStyle(
            color: Colors.white70,
            fontSize: AppTypography.labelMedium,
            height: AppTypography.lineHeightNormal,
          ),
        ),
        SizedBox(height: AppSpacing.md),
        const _ProgressBadge(label: 'On Track', icon: Iconsax.tick_circle),
      ],
    );
  }

  Widget _buildMiniStats() {
    return Row(
      children: [
        _MiniStat(
            label: 'Kehadiran',
            value: '${(attendanceRate * 100).toInt()}%',
            icon: Iconsax.clipboard_tick),
        const _MiniDivider(),
        _MiniStat(
            label: 'Tugas',
            value: '${(assignmentRate * 100).toInt()}%',
            icon: Iconsax.task_square),
        const _MiniDivider(),
        _MiniStat(
            label: 'Rata Nilai',
            value: '${gradeAvg.toInt()}',
            icon: Iconsax.medal_star),
      ],
    );
  }
}

class _ProgressBadge extends StatelessWidget {
  final String label;
  final IconData icon;

  const _ProgressBadge({required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: AppSpacing.chipPadding,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.2),
        borderRadius: AppSpacing.roundedFull,
        border: Border.all(color: Colors.white.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: AppColors.cardBackground, size: AppTypography.labelSmall),
          SizedBox(width: AppSpacing.xs),
          Text(label,
              style: TextStyle(
                  color: AppColors.cardBackground, fontSize: AppTypography.labelMedium)),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _MiniStat(
      {required this.label, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: Colors.white70, size: AppSpacing.iconSm),
          SizedBox(height: AppSpacing.xs),
          Text(value,
              style: TextStyle(
                  color: AppColors.cardBackground,
                  fontWeight: AppTypography.bold,
                  fontSize: AppTypography.titleLarge)),
          Text(label,
              style: TextStyle(
                  color: Colors.white70, fontSize: AppTypography.labelSmall)),
        ],
      ),
    );
  }
}

class _MiniDivider extends StatelessWidget {
  const _MiniDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 40,
      width: 1,
      color: Colors.white.withValues(alpha: 0.3),
    );
  }
}
