import 'package:flutter/material.dart';
import 'package:lpkzkyh/core/constants/constants.dart';

class ScheduleDayChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final bool hasClass;
  final VoidCallback onTap;

  const ScheduleDayChip({
    super.key,
    required this.label,
    required this.isSelected,
    required this.hasClass,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 48,
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.textWhite
              : AppColors.textWhite.withValues(alpha: 0.15),
          borderRadius: AppSpacing.roundedMd,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              label,
              style: TextStyle(
                color: isSelected ? AppColors.primary : AppColors.textWhite,
                fontWeight:
                    isSelected ? AppTypography.bold : AppTypography.regular,
                fontSize: AppTypography.bodySmall,
              ),
            ),
            SizedBox(height: AppSpacing.xs),
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: hasClass
                    ? (isSelected ? AppColors.primary : Colors.white70)
                    : Colors.transparent,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
