import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:lpkzkyh/core/constants/constants.dart';
import '../models/schedule_model.dart';

class ScheduleClassCard extends StatelessWidget {
  final ScheduleItem item;

  const ScheduleClassCard({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: AppSpacing.lg - AppSpacing.xs),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: AppSpacing.roundedXl,
        boxShadow: AppSpacing.coloredShadow(item.color),
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            Container(
              width: 5,
              decoration: BoxDecoration(
                color: item.color,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(AppSpacing.radiusXl),
                  bottomLeft: Radius.circular(AppSpacing.radiusXl),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: AppSpacing.cardPadding,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(item.subject,
                              style: AppTypography.cardTitle.copyWith(
                                  fontSize: AppTypography.titleMedium)),
                        ),
                        Container(
                          padding: AppSpacing.chipPadding,
                          decoration: BoxDecoration(
                            color: item.color.withValues(alpha: 0.1),
                            borderRadius: AppSpacing.roundedFull,
                          ),
                          child: Text(
                            '${item.startTime} - ${item.endTime}',
                            style: TextStyle(
                              fontSize: AppTypography.labelSmall,
                              fontWeight: AppTypography.semiBold,
                              color: item.color,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: AppSpacing.sm + AppSpacing.xs),
                    Row(
                      children: [
                        _InfoChip(
                            icon: Iconsax.teacher, label: item.instructor),
                        SizedBox(width: AppSpacing.md),
                        _InfoChip(icon: Iconsax.location, label: item.room),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _InfoChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon,
            size: AppTypography.labelSmall, color: AppColors.textSecondary),
        SizedBox(width: AppSpacing.xs),
        Text(label,
            style: TextStyle(
                fontSize: AppTypography.labelMedium,
                color: AppColors.textSecondary)),
      ],
    );
  }
}
