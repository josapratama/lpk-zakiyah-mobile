import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import '../../../../core/providers/language_provider.dart';
import 'package:lpkzkyh/core/constants/constants.dart';

class AdminWelcomeSection extends StatelessWidget {
  const AdminWelcomeSection({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final lang = Provider.of<LanguageProvider>(context);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            AppColors.primary,
            AppColors.primary,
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
              user?.displayName?.substring(0, 1).toUpperCase() ?? 'A',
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
                Text(
                  lang.t('welcome_back'),
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: AppTypography.titleSmall,
                  ),
                ),
                Text(
                  user?.displayName ?? lang.t('admin'),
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
