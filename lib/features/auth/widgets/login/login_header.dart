import 'package:flutter/material.dart';
import 'package:lpkzkyh/core/constants/constants.dart';

class LoginHeader extends StatelessWidget {
  final Animation<double> fadeAnimation;

  const LoginHeader({
    super.key,
    required this.fadeAnimation,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: FadeTransition(
        opacity: fadeAnimation,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.xl),
              decoration: BoxDecoration(
                color: AppColors.cardBackground,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: const Icon(
                Icons.school_rounded,
                size: 50,
                color: AppColors.primary,
              ),
            ),
            SizedBox(height: AppSpacing.lg),
            const Text(
              'LPK Zakiyah',
              style: TextStyle(
                fontSize: AppTypography.displayLarge,
                fontWeight: AppTypography.bold,
                color: AppColors.cardBackground,
                letterSpacing: 1.2,
              ),
            ),
            SizedBox(height: AppSpacing.sm),
            Text(
              'Selamat Datang Kembali',
              style: TextStyle(
                fontSize: AppTypography.titleLarge,
                color: Colors.white.withOpacity(0.9),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
