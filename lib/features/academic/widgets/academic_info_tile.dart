import 'package:flutter/material.dart';
import 'package:lpkzkyh/core/constants/constants.dart';

class AcademicInfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const AcademicInfoTile({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpacing.listItemPadding,
      child: Row(
        children: [
          Container(
            width: AppSpacing.avatarSm,
            height: AppSpacing.avatarSm,
            decoration: BoxDecoration(
              color: AppColors.primarySurface,
              borderRadius: AppSpacing.roundedSm,
            ),
            child:
                Icon(icon, color: AppColors.primary, size: AppSpacing.iconSm),
          ),
          SizedBox(width: AppSpacing.lg - AppSpacing.xs),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: TextStyle(
                        fontSize: AppTypography.labelSmall,
                        color: AppColors.textSecondary)),
                SizedBox(height: AppSpacing.xs / 2),
                Text(value,
                    style: TextStyle(
                        fontSize: AppTypography.titleSmall,
                        fontWeight: AppTypography.medium)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
