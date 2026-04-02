import 'package:flutter/material.dart';
import 'package:lpkzkyh/core/constants/constants.dart';

class ForgotPasswordHeader extends StatelessWidget {
  final bool isIndonesian;

  const ForgotPasswordHeader({
    super.key,
    required this.isIndonesian,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(AppSpacing.xl),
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
                color: AppColors.primary.withValues(alpha: 0.3),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: const Icon(
            Icons.lock_reset_rounded,
            size: 50,
            color: AppColors.cardBackground,
          ),
        ),
        SizedBox(height: AppSpacing.xxl),
        Text(
          isIndonesian ? 'Lupa Password?' : 'Forgot Password?',
          style: const TextStyle(
            fontSize: AppTypography.displayMedium,
            fontWeight: AppTypography.bold,
            color: AppColors.textPrimary,
          ),
        ),
        SizedBox(height: AppSpacing.md),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            isIndonesian
                ? 'Masukkan email Anda dan kami akan mengirimkan link untuk reset password'
                : 'Enter your email and we will send you a link to reset your password',
            style: TextStyle(
              fontSize: AppTypography.titleSmall,
              color: AppColors.textSecondary,
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }
}
