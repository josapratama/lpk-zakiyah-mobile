import 'package:flutter/material.dart';
import 'package:lpkzkyh/core/constants/constants.dart';

class RegisterButton extends StatelessWidget {
  final bool isLoading;
  final VoidCallback onPressed;
  final bool isIndonesian;

  const RegisterButton({
    super.key,
    required this.isLoading,
    required this.onPressed,
    required this.isIndonesian,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          height: 56,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                AppColors.primary,
                Color(0xFF388E3C),
              ],
            ),
            borderRadius: AppSpacing.roundedLg,
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withOpacity(0.3),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: ElevatedButton(
            onPressed: isLoading ? null : onPressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.transparent,
              shadowColor: Colors.transparent,
              shape: RoundedRectangleBorder(
                borderRadius: AppSpacing.roundedLg,
              ),
            ),
            child: isLoading
                ? const SizedBox(
                    height: 24,
                    width: 24,
                    child: CircularProgressIndicator(
                      color: AppColors.cardBackground,
                      strokeWidth: 2.5,
                    ),
                  )
                : Text(
                    isIndonesian ? 'Daftar Sekarang' : 'Register Now',
                    style: const TextStyle(
                      fontSize: AppTypography.titleLarge,
                      fontWeight: AppTypography.bold,
                      color: AppColors.cardBackground,
                      letterSpacing: 0.5,
                    ),
                  ),
          ),
        ),
        SizedBox(height: AppSpacing.xxl),

        // Login Link
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              isIndonesian ? 'Sudah punya akun? ' : 'Already have an account? ',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: AppTypography.titleSmall,
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: const Size(50, 30),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                isIndonesian ? 'Masuk' : 'Login',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: AppTypography.bold,
                  fontSize: AppTypography.titleSmall,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
