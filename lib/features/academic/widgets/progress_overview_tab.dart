import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:lpkzkyh/core/constants/constants.dart';
import '../models/progress_model.dart';

class ProgressOverviewTab extends StatelessWidget {
  final List<ActivityItem> recentActivity;
  final List<TargetItem> monthlyTargets;

  const ProgressOverviewTab({
    super.key,
    required this.recentActivity,
    required this.monthlyTargets,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpacing.pagePadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('Statistik Minggu Ini'),
          SizedBox(height: AppSpacing.md),
          const _WeeklyStats(),
          SizedBox(height: AppSpacing.xxl),
          _sectionTitle('Aktivitas Terbaru'),
          SizedBox(height: AppSpacing.md),
          ...recentActivity.map(_ActivityTile.new),
          SizedBox(height: AppSpacing.xxl),
          _sectionTitle('Target Bulan Ini'),
          SizedBox(height: AppSpacing.md),
          ...monthlyTargets.map(_TargetRow.new),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) =>
      Text(title, style: AppTypography.sectionTitle);
}

class _WeeklyStats extends StatelessWidget {
  const _WeeklyStats();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Expanded(
            child: _WeekCard(
                label: 'Hadir',
                value: '5/5',
                color: AppColors.primary,
                icon: Iconsax.clipboard_tick,
                delta: '+2%')),
        SizedBox(width: AppSpacing.md),
        Expanded(
            child: _WeekCard(
                label: 'Tugas',
                value: '3/4',
                color: AppColors.accentOrange,
                icon: Iconsax.document_text,
                delta: '-1')),
        SizedBox(width: AppSpacing.md),
        Expanded(
            child: _WeekCard(
                label: 'Nilai',
                value: '88',
                color: AppColors.accentBlue,
                icon: Iconsax.medal_star,
                delta: '+3')),
      ],
    );
  }
}

class _WeekCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final IconData icon;
  final String delta;

  const _WeekCard({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
    required this.delta,
  });

  @override
  Widget build(BuildContext context) {
    final isPositive = delta.startsWith('+');
    return Container(
      padding: AppSpacing.cardPadding,
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: AppSpacing.roundedLg,
        boxShadow: AppSpacing.shadowMd,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: AppSpacing.iconMd),
          SizedBox(height: AppSpacing.sm),
          Text(value,
              style: TextStyle(
                  fontSize: AppTypography.headlineMedium,
                  fontWeight: AppTypography.bold,
                  color: color)),
          Text(label,
              style: TextStyle(
                  fontSize: AppTypography.labelSmall,
                  color: AppColors.textSecondary)),
          SizedBox(height: AppSpacing.xs),
          Container(
            padding: EdgeInsets.symmetric(
                horizontal: AppSpacing.sm, vertical: AppSpacing.xs / 2),
            decoration: BoxDecoration(
              color: (isPositive ? AppColors.success : AppColors.error)
                  .withValues(alpha: 0.1),
              borderRadius: AppSpacing.roundedXs,
            ),
            child: Text(
              delta,
              style: TextStyle(
                  fontSize: AppTypography.caption,
                  fontWeight: AppTypography.bold,
                  color: isPositive ? AppColors.success : AppColors.error),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActivityTile extends StatelessWidget {
  final ActivityItem item;

  const _ActivityTile(this.item);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: AppSpacing.sm + AppSpacing.xs),
      padding: AppSpacing.cardPadding,
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: AppSpacing.roundedLg,
        boxShadow: AppSpacing.shadowSm,
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(AppSpacing.sm + AppSpacing.xs),
            decoration: BoxDecoration(
              color: item.color.withValues(alpha: 0.1),
              borderRadius: AppSpacing.roundedSm,
            ),
            child: Icon(item.icon, color: item.color, size: AppSpacing.iconSm),
          ),
          SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.title, style: AppTypography.cardTitle),
                SizedBox(height: AppSpacing.xs / 2),
                Text(item.time,
                    style: TextStyle(
                        fontSize: AppTypography.labelSmall,
                        color: AppColors.textSecondary)),
              ],
            ),
          ),
          Icon(Iconsax.arrow_right_3,
              size: AppSpacing.iconXs, color: AppColors.textSecondary),
        ],
      ),
    );
  }
}

class _TargetRow extends StatelessWidget {
  final TargetItem item;

  const _TargetRow(this.item);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: AppSpacing.md),
      padding: AppSpacing.cardPadding,
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: AppSpacing.roundedLg,
        boxShadow: AppSpacing.shadowSm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(item.label, style: AppTypography.cardTitle),
              Text('${(item.value * 100).toInt()}%',
                  style: TextStyle(
                      fontSize: AppTypography.bodySmall,
                      fontWeight: AppTypography.bold,
                      color: item.color)),
            ],
          ),
          SizedBox(height: AppSpacing.sm),
          ClipRRect(
            borderRadius: AppSpacing.roundedSm,
            child: LinearProgressIndicator(
              value: item.value,
              minHeight: 8,
              backgroundColor: item.color.withValues(alpha: 0.15),
              valueColor: AlwaysStoppedAnimation(item.color),
            ),
          ),
        ],
      ),
    );
  }
}
