import 'package:flutter/material.dart';
import 'package:lpkzkyh/core/constants/constants.dart';
import '../models/progress_model.dart';

class ProgressSubjectsTab extends StatelessWidget {
  final List<SubjectProgress> subjects;

  const ProgressSubjectsTab({super.key, required this.subjects});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpacing.pagePadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Progress Per Mata Pelajaran',
              style: AppTypography.sectionTitle),
          SizedBox(height: AppSpacing.md),
          ...subjects.map(_SubjectCard.new),
        ],
      ),
    );
  }
}

class _SubjectCard extends StatelessWidget {
  final SubjectProgress subject;

  const _SubjectCard(this.subject);

  String _label(double v) {
    if (v >= 0.9) return 'Sangat Baik';
    if (v >= 0.75) return 'Baik';
    if (v >= 0.6) return 'Cukup';
    return 'Perlu Ditingkatkan';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: AppSpacing.md),
      padding: AppSpacing.cardPadding,
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: AppSpacing.roundedLg,
        boxShadow: AppSpacing.shadowMd,
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(AppSpacing.sm + AppSpacing.xs),
            decoration: BoxDecoration(
              color: subject.color.withValues(alpha: 0.1),
              borderRadius: AppSpacing.roundedMd,
            ),
            child: Icon(subject.icon,
                color: subject.color, size: AppSpacing.iconMd),
          ),
          SizedBox(width: AppSpacing.lg - AppSpacing.xs),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(subject.name, style: AppTypography.cardTitle),
                    Text(
                      '${(subject.progress * 100).toInt()}%',
                      style: TextStyle(
                          fontSize: AppTypography.bodySmall,
                          fontWeight: AppTypography.bold,
                          color: subject.color),
                    ),
                  ],
                ),
                SizedBox(height: AppSpacing.sm),
                ClipRRect(
                  borderRadius: AppSpacing.roundedSm,
                  child: LinearProgressIndicator(
                    value: subject.progress,
                    minHeight: 7,
                    backgroundColor: subject.color.withValues(alpha: 0.15),
                    valueColor: AlwaysStoppedAnimation(subject.color),
                  ),
                ),
                SizedBox(height: AppSpacing.sm - AppSpacing.xs),
                Text(
                  _label(subject.progress),
                  style: TextStyle(
                      fontSize: AppTypography.labelSmall,
                      color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
