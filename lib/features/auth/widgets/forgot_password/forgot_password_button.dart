import 'package:flutter/material.dart';
import 'package:lpkzkyh/core/constants/constants.dart';

class ForgotPasswordButton extends StatelessWidget {
  final bool isLoading;
  final VoidCallback onPressed;
  final String buttonText;

  const ForgotPasswordButton({
    super.key,
    required this.isLoading,
    required this.onPressed,
    required this.buttonText,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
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
                buttonText,
                style: const TextStyle(
                  fontSize: AppTypography.titleLarge,
                  fontWeight: AppTypography.bold,
                  color: AppColors.cardBackground,
                  letterSpacing: 0.5,
                ),
              ),
      ),
    );
  }
}
