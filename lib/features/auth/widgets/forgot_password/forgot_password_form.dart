import 'package:flutter/material.dart';
import 'package:lpkzkyh/core/constants/constants.dart';

class ForgotPasswordForm extends StatelessWidget {
  final TextEditingController emailController;
  final bool isIndonesian;

  const ForgotPasswordForm({
    super.key,
    required this.emailController,
    required this.isIndonesian,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.backgroundGrey,
        borderRadius: AppSpacing.roundedLg,
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: TextFormField(
        controller: emailController,
        keyboardType: TextInputType.emailAddress,
        style: const TextStyle(fontSize: AppTypography.titleMedium),
        decoration: InputDecoration(
          labelText: 'Email',
          hintText: 'your@email.com',
          prefixIcon:
              const Icon(Icons.email_outlined, color: AppColors.primary),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 16,
          ),
          labelStyle: TextStyle(color: AppColors.textSecondary),
        ),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return isIndonesian ? 'Email harus diisi' : 'Email is required';
          }
          if (!value.contains('@')) {
            return isIndonesian
                ? 'Format email tidak valid'
                : 'Invalid email format';
          }
          return null;
        },
      ),
    );
  }
}
