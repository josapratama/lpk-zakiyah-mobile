import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';
import 'package:lpkzkyh/core/constants/constants.dart';
import '../models/assignment_model.dart';

class AssignmentCard extends StatelessWidget {
  final AssignmentItem item;
  final VoidCallback? onTap;

  const AssignmentCard({super.key, required this.item, this.onTap});

  Color get _statusColor {
    switch (item.status) {
      case AssignmentStatus.graded:
        return AppColors.primary;
      case AssignmentStatus.submitted:
        return AppColors.accentBlue;
      case AssignmentStatus.overdue:
        return AppColors.error;
      case AssignmentStatus.pending:
        return item.isOverdue ? AppColors.error : AppColors.accentOrange;
    }
  }

  String get _statusLabel {
    switch (item.status) {
      case AssignmentStatus.graded:
        return 'Dinilai';
      case AssignmentStatus.submitted:
        return 'Dikumpulkan';
      case AssignmentStatus.overdue:
        return 'Terlambat';
      case AssignmentStatus.pending:
        return item.isOverdue ? 'Terlambat' : 'Belum Dikumpulkan';
    }
  }

  IconData get _statusIcon {
    switch (item.status) {
      case AssignmentStatus.graded:
        return Iconsax.medal_star;
      case AssignmentStatus.submitted:
        return Iconsax.tick_circle;
      case AssignmentStatus.overdue:
        return Iconsax.close_circle;
      case AssignmentStatus.pending:
        return item.isOverdue ? Iconsax.close_circle : Iconsax.clock;
    }
  }

  @override
  Widget build(BuildContext context) {
    final daysLeft = item.dueDate.difference(DateTime.now()).inDays;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.only(bottom: AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: AppSpacing.roundedLg,
          boxShadow: AppSpacing.shadowMd,
        ),
        child: Padding(
          padding: AppSpacing.cardPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(item.title, style: AppTypography.cardTitle),
                  ),
                  Container(
                    padding: AppSpacing.chipPadding,
                    decoration: BoxDecoration(
                      color: _statusColor.withValues(alpha: 0.1),
                      borderRadius: AppSpacing.roundedFull,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(_statusIcon,
                            size: AppTypography.labelSmall,
                            color: _statusColor),
                        SizedBox(width: AppSpacing.xs),
                        Text(_statusLabel,
                            style: TextStyle(
                                fontSize: AppTypography.labelSmall,
                                fontWeight: AppTypography.bold,
                                color: _statusColor)),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: AppSpacing.sm - AppSpacing.xs),
              Text(item.subject,
                  style: TextStyle(
                      fontSize: AppTypography.labelMedium,
                      color: AppColors.textSecondary)),
              SizedBox(height: AppSpacing.sm),
              Text(
                item.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    fontSize: AppTypography.bodySmall,
                    color: AppColors.textPrimary,
                    height: AppTypography.lineHeightNormal),
              ),
              SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Icon(Iconsax.calendar_1,
                      size: AppTypography.labelSmall,
                      color: AppColors.textSecondary),
                  SizedBox(width: AppSpacing.xs),
                  Text(
                    'Deadline: ${DateFormat('dd MMM yyyy', 'id_ID').format(item.dueDate)}',
                    style: TextStyle(
                        fontSize: AppTypography.labelMedium,
                        color: AppColors.textSecondary),
                  ),
                  const Spacer(),
                  if (item.status == AssignmentStatus.graded &&
                      item.score != null)
                    Container(
                      padding: AppSpacing.chipPadding,
                      decoration: BoxDecoration(
                        color: AppColors.primarySurface,
                        borderRadius: AppSpacing.roundedFull,
                      ),
                      child: Text(
                        'Nilai: ${item.score!.toStringAsFixed(0)}',
                        style: const TextStyle(
                          fontSize: AppTypography.labelMedium,
                          fontWeight: AppTypography.bold,
                          color: AppColors.primary,
                        ),
                      ),
                    )
                  else if (item.status == AssignmentStatus.pending &&
                      !item.isOverdue)
                    Text(
                      daysLeft == 0 ? 'Hari ini!' : '$daysLeft hari lagi',
                      style: TextStyle(
                        fontSize: AppTypography.labelMedium,
                        fontWeight: AppTypography.semiBold,
                        color: daysLeft <= 2
                            ? AppColors.error
                            : AppColors.accentOrange,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
