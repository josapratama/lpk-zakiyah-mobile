import 'package:flutter/material.dart';
import 'package:lpkzkyh/core/constants/constants.dart';

class RegisterHeader extends StatelessWidget {
  final bool isIndonesian;

  const RegisterHeader({
    super.key,
    required this.isIndonesian,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  AppColors.primary,
                  Color(0xFF388E3C),
                ],
              ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: const Icon(
              Icons.person_add_rounded,
              size: 40,
              color: AppColors.cardBackground,
            ),
          ),
          SizedBox(height: AppSpacing.lg),
          Text(
            isIndonesian ? 'Buat Akun Baru' : 'Create New Account',
            style: const TextStyle(
              fontSize: AppTypography.displayMedium,
              fontWeight: AppTypography.bold,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: AppSpacing.sm),
          Text(
            isIndonesian
                ? 'Lengkapi data diri untuk mendaftar'
                : 'Complete your information to register',
            style: TextStyle(
              fontSize: AppTypography.titleSmall,
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
