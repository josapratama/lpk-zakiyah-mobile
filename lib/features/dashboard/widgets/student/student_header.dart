import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import '../../../../core/services/services_exports.dart';
import 'package:lpkzkyh/core/constants/constants.dart';

class StudentHeader extends StatelessWidget {
  final DateTime selectedDate;
  final VoidCallback onDateTap;
  final AuthService authService;

  const StudentHeader({
    super.key,
    required this.selectedDate,
    required this.onDateTap,
    required this.authService,
  });

  String _getMonthName(int month) {
    const months = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember'
    ];
    return months[month - 1];
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primary,
            AppColors.primaryDark,
          ],
        ),
      ),
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        children: [
          // Welcome Message
          Row(
            children: [
              const Icon(Iconsax.emoji_happy, color: AppColors.cardBackground, size: 24),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Selamat Datang!',
                      style: TextStyle(
                        color: AppColors.cardBackground,
                        fontSize: AppTypography.titleLarge,
                        fontWeight: AppTypography.medium,
                      ),
                    ),
                    Text(
                      authService.currentUser?.displayName ??
                          authService.currentUser?.email ??
                          'User',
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
          const SizedBox(height: 15),
          // Date Selector
          GestureDetector(
            onTap: onDateTap,
            child: Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: AppSpacing.roundedMd,
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                children: [
                  const Icon(Iconsax.calendar, color: AppColors.cardBackground, size: 20),
                  const SizedBox(width: 10),
                  Text(
                    '${selectedDate.day} ${_getMonthName(selectedDate.month)} ${selectedDate.year}',
                    style: const TextStyle(
                      color: AppColors.cardBackground,
                      fontSize: AppTypography.titleLarge,
                      fontWeight: AppTypography.medium,
                    ),
                  ),
                  const Spacer(),
                  const Icon(Icons.arrow_drop_down, color: AppColors.cardBackground),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
