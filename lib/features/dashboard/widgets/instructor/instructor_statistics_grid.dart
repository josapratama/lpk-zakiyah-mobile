import 'package:flutter/material.dart';
import 'package:lpkzkyh/core/constants/constants.dart';

class InstructorStatisticsGrid extends StatelessWidget {
  final int myClasses;
  final int activeStudents;
  final int todaySchedules;

  const InstructorStatisticsGrid({
    super.key,
    required this.myClasses,
    required this.activeStudents,
    required this.todaySchedules,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.7,
      children: [
        _StatCard(
          title: 'My Classes',
          value: '$myClasses',
          icon: Icons.class_,
          color: Colors.teal,
        ),
        _StatCard(
          title: 'Active Students',
          value: '$activeStudents',
          icon: Icons.people,
          color: Colors.blue,
        ),
        _StatCard(
          title: 'Today\'s Schedules',
          value: '$todaySchedules',
          icon: Icons.calendar_today,
          color: Colors.orange,
        ),
        _StatCard(
          title: 'Materials',
          value: '0', // Placeholder
          icon: Icons.book,
          color: Colors.green,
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

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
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
            color: Colors.grey.withOpacity(0.1),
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
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: AppSpacing.roundedSm,
            ),
            child: Icon(icon, color: color, size: 18),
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
