import 'package:flutter/material.dart';
import 'package:lpkzkyh/core/constants/constants.dart';

class ProgressTabBar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTabChanged;
  final List<String> tabs;

  const ProgressTabBar({
    super.key,
    required this.selectedIndex,
    required this.onTabChanged,
    required this.tabs,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:
          EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.xl, AppSpacing.xl, 0),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: AppSpacing.roundedMd,
          boxShadow: AppSpacing.shadowSm,
        ),
        child: Row(
          children: List.generate(
            tabs.length,
            (i) => _TabItem(
              label: tabs[i],
              isSelected: selectedIndex == i,
              onTap: () => onTabChanged(i),
            ),
          ),
        ),
      ),
    );
  }
}

class _TabItem extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _TabItem(
      {required this.label, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary : Colors.transparent,
            borderRadius: AppSpacing.roundedMd,
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isSelected ? AppColors.textWhite : AppColors.textSecondary,
              fontWeight:
                  isSelected ? AppTypography.bold : AppTypography.regular,
              fontSize: AppTypography.bodySmall,
            ),
          ),
        ),
      ),
    );
  }
}
