import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:lpkzkyh/core/constants/constants.dart';

class InstructorWelcomeSection extends StatelessWidget {
  const InstructorWelcomeSection({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            AppColors.primary,
            AppColors.primaryDark,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: AppSpacing.roundedLg,
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: AppColors.background,
            child: Text(
              user?.displayName?.substring(0, 1).toUpperCase() ?? 'I',
              style: const TextStyle(
                fontSize: AppTypography.displaySmall,
                fontWeight: AppTypography.bold,
                color: AppColors.primary,
              ),
            ),
          ),
          SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Welcome back, Instructor',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: AppTypography.titleSmall,
                  ),
                ),
                Text(
                  user?.displayName ?? 'Instructor',
                  style: const TextStyle(
                    color: AppColors.cardBackground,
                    fontSize: AppTypography.headlineMedium,
                    fontWeight: AppTypography.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
