import 'package:flutter/material.dart';
import 'package:lpkzkyh/core/constants/constants.dart';

class ForgotPasswordSuccess extends StatelessWidget {
  final String email;
  final bool isIndonesian;

  const ForgotPasswordSuccess({
    super.key,
    required this.email,
    required this.isIndonesian,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(AppSpacing.xl),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.green[400]!,
                Colors.teal[600]!,
              ],
            ),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.green.withOpacity(0.3),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: const Icon(
            Icons.mark_email_read_rounded,
            size: 50,
            color: AppColors.cardBackground,
          ),
        ),
        SizedBox(height: AppSpacing.xxl),
        Text(
          isIndonesian ? 'Email Terkirim!' : 'Email Sent!',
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
                ? 'Kami telah mengirimkan link reset password ke $email. Silakan cek email Anda.'
                : 'We have sent a password reset link to $email. Please check your email.',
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
