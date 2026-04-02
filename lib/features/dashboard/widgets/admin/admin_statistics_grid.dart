import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/providers/language_provider.dart';
import 'package:lpkzkyh/core/constants/constants.dart';

class AdminStatisticsGrid extends StatelessWidget {
  final Map<String, int> userStats;
  final int todayAttendance;
  final int activeSchedules;

  const AdminStatisticsGrid({
    super.key,
    required this.userStats,
    required this.todayAttendance,
    required this.activeSchedules,
  });

  @override
  Widget build(BuildContext context) {
    final lang = Provider.of<LanguageProvider>(context);

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.7,
      children: [
        _StatCard(
          title: lang.t('total_users'),
          value: '${userStats['total'] ?? 0}',
          icon: Icons.people,
          color: Colors.blue,
        ),
        _StatCard(
          title: lang.t('pending_approvals'),
          value: '${userStats['pending'] ?? 0}',
          icon: Icons.pending_actions,
          color: Colors.orange,
          badge: userStats['pending'] ?? 0,
        ),
        _StatCard(
          title: lang.t('today_attendance'),
          value: '$todayAttendance',
          icon: Icons.check_circle,
          color: Colors.green,
        ),
        _StatCard(
          title: lang.t('active_schedules'),
          value: '$activeSchedules',
          icon: Icons.calendar_today,
          color: AppColors.primary,
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final int? badge;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    this.badge,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: AppSpacing.roundedMd,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            spreadRadius: 1,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: AppSpacing.roundedSm,
                ),
                child: Icon(icon, color: color, size: 18),
              ),
              if (badge != null && badge! > 0)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: AppSpacing.roundedSm,
                  ),
                  child: Text(
                    '$badge',
                    style: const TextStyle(
                      color: AppColors.cardBackground,
                      fontSize: AppTypography.caption,
                      fontWeight: AppTypography.bold,
                    ),
                  ),
                ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontSize: AppTypography.headlineMedium,
                  fontWeight: AppTypography.bold,
                ),
              ),
              Text(
                title,
                style: TextStyle(
                  fontSize: AppTypography.caption,
                  color: AppColors.textSecondary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
