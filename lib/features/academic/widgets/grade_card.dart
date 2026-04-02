import 'package:flutter/material.dart';
import 'package:lpkzkyh/core/constants/constants.dart';
import '../models/grade_model.dart';

class GradeCard extends StatelessWidget {
  final GradeItem item;

  const GradeCard({super.key, required this.item});

  Color get _gradeColor {
    final avg = item.average;
    if (avg >= 85) return AppColors.primary;
    if (avg >= 70) return AppColors.accentOrange;
    return AppColors.error;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: AppSpacing.roundedLg,
        boxShadow: AppSpacing.shadowMd,
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: EdgeInsets.symmetric(
              horizontal: AppSpacing.lg, vertical: AppSpacing.xs),
          childrenPadding: EdgeInsets.fromLTRB(
              AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.lg),
          leading: Container(
            width: AppSpacing.avatarSm,
            height: AppSpacing.avatarSm,
            decoration: BoxDecoration(
              color: _gradeColor.withValues(alpha: 0.1),
              borderRadius: AppSpacing.roundedMd,
            ),
            child: Center(
              child: Text(
                item.letterGrade,
                style: TextStyle(
                  fontSize: AppTypography.headlineSmall,
                  fontWeight: AppTypography.bold,
                  color: _gradeColor,
                ),
              ),
            ),
          ),
          title: Text(item.subject, style: AppTypography.cardTitle),
          subtitle: Row(
            children: [
              Text(
                'Rata-rata: ${item.average.toStringAsFixed(1)}',
                style: TextStyle(
                    fontSize: AppTypography.labelMedium,
                    color: AppColors.textSecondary),
              ),
              SizedBox(width: AppSpacing.sm),
              Container(
                padding: EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm, vertical: AppSpacing.xs / 2),
                decoration: BoxDecoration(
                  color: (item.status == 'Lulus'
                          ? AppColors.primary
                          : AppColors.error)
                      .withValues(alpha: 0.1),
                  borderRadius: AppSpacing.roundedFull,
                ),
                child: Text(
                  item.status,
                  style: TextStyle(
                    fontSize: AppTypography.caption,
                    fontWeight: AppTypography.bold,
                    color: item.status == 'Lulus'
                        ? AppColors.primary
                        : AppColors.error,
                  ),
                ),
              ),
            ],
          ),
          children: [
            const Divider(height: 1),
            SizedBox(height: AppSpacing.md),
            _buildScoreRow('UTS (25%)', item.midScore),
            _buildScoreRow('UAS (35%)', item.finalScore),
            _buildScoreRow('Tugas (25%)', item.taskScore),
            _buildScoreRow('Kehadiran (15%)', item.attendanceScore),
          ],
        ),
      ),
    );
  }

  Widget _buildScoreRow(String label, double score) {
    final color = score >= 70 ? AppColors.primary : AppColors.error;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: [
          Expanded(
            child: Text(label,
                style: TextStyle(
                    fontSize: AppTypography.bodySmall,
                    color: AppColors.textSecondary)),
          ),
          SizedBox(
            width: 120,
            child: ClipRRect(
              borderRadius: AppSpacing.roundedXs,
              child: LinearProgressIndicator(
                value: score / 100,
                minHeight: 6,
                backgroundColor: color.withValues(alpha: 0.15),
                valueColor: AlwaysStoppedAnimation(color),
              ),
            ),
          ),
          SizedBox(width: AppSpacing.sm + AppSpacing.xs),
          SizedBox(
            width: 36,
            child: Text(
              score.toStringAsFixed(0),
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: AppTypography.bodySmall,
                fontWeight: AppTypography.bold,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
