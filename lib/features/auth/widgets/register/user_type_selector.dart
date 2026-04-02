import 'package:flutter/material.dart';
import 'package:lpkzkyh/core/constants/constants.dart';

class UserTypeSelector extends StatelessWidget {
  final String selectedType;
  final Function(String) onTypeChanged;
  final bool isIndonesian;

  const UserTypeSelector({
    super.key,
    required this.selectedType,
    required this.onTypeChanged,
    required this.isIndonesian,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          isIndonesian ? 'Tipe Pengguna' : 'User Type',
          style: const TextStyle(
            fontSize: AppTypography.titleLarge,
            fontWeight: AppTypography.semiBold,
            color: AppColors.textPrimary,
          ),
        ),
        SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(
              child: _buildUserTypeCard(
                type: 'siswa',
                label: isIndonesian ? 'Siswa' : 'Student',
                icon: Icons.school_rounded,
                isSelected: selectedType == 'siswa',
              ),
            ),
            SizedBox(width: AppSpacing.md),
            Expanded(
              child: _buildUserTypeCard(
                type: 'karyawan',
                label: isIndonesian ? 'Karyawan' : 'Employee',
                icon: Icons.work_rounded,
                isSelected: selectedType == 'karyawan',
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildUserTypeCard({
    required String type,
    required String label,
    required IconData icon,
    required bool isSelected,
  }) {
    return GestureDetector(
      onTap: () => onTypeChanged(type),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          gradient: isSelected
              ? const LinearGradient(
                  colors: [AppColors.primary, Color(0xFF388E3C)],
                )
              : null,
          color: isSelected ? null : AppColors.backgroundGrey,
          borderRadius: AppSpacing.roundedLg,
          border: Border.all(
            color: isSelected ? Colors.transparent : AppColors.divider!,
            width: 2,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.3),
                    blurRadius: 15,
                    offset: const Offset(0, 8),
                  ),
                ]
              : null,
        ),
        child: Column(
          children: [
            Icon(
              icon,
              size: 32,
              color: isSelected ? Colors.white : AppColors.textSecondary,
            ),
            SizedBox(height: AppSpacing.sm),
            Text(
              label,
              style: TextStyle(
                fontSize: AppTypography.titleSmall,
                fontWeight: AppTypography.semiBold,
                color: isSelected ? Colors.white : AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
