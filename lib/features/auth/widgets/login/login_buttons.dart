import 'package:flutter/material.dart';
import 'package:lpkzkyh/core/constants/constants.dart';

class LoginButtons extends StatelessWidget {
  final bool isLoading;
  final VoidCallback onLogin;
  final VoidCallback onGoogleLogin;
  final VoidCallback onRegister;

  const LoginButtons({
    super.key,
    required this.isLoading,
    required this.onLogin,
    required this.onGoogleLogin,
    required this.onRegister,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Login Button
        SizedBox(
          height: 54,
          child: ElevatedButton(
            onPressed: isLoading ? null : onLogin,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: AppSpacing.roundedMd,
              ),
              elevation: 2,
            ),
            child: isLoading
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : const Text(
                    'Masuk',
                    style: TextStyle(
                      fontSize: AppTypography.titleLarge,
                      fontWeight: AppTypography.bold,
                    ),
                  ),
          ),
        ),
        SizedBox(height: AppSpacing.xxl),

        // Divider
        Row(
          children: [
            Expanded(child: Divider(color: AppColors.divider)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'atau',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
            Expanded(child: Divider(color: AppColors.divider)),
          ],
        ),
        SizedBox(height: AppSpacing.xxl),

        // Google Sign In
        SizedBox(
          height: 54,
          child: OutlinedButton.icon(
            onPressed: isLoading ? null : onGoogleLogin,
            icon: Image.asset(
              'assets/google.jpeg',
              height: 24,
            ),
            label: const Text(
              'Masuk dengan Google',
              style: TextStyle(
                fontSize: AppTypography.titleLarge,
                fontWeight: AppTypography.semiBold,
                color: AppColors.textPrimary,
              ),
            ),
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: AppColors.divider!),
              shape: RoundedRectangleBorder(
                borderRadius: AppSpacing.roundedMd,
              ),
            ),
          ),
        ),
        SizedBox(height: AppSpacing.xxl),

        // Register Link
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Belum punya akun? ',
              style: TextStyle(color: AppColors.textSecondary),
            ),
            TextButton(
              onPressed: onRegister,
              child: const Text(
                'Daftar Sekarang',
                style: TextStyle(
                  color: AppColors.primary,
                  fontWeight: AppTypography.bold,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
