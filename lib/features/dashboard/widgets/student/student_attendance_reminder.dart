import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:lpkzkyh/core/constants/constants.dart';
// import '../../../absensi/screens/presensi_qr_code_page.dart'; // REMOVED: Old absensi folder

class StudentAttendanceReminder extends StatelessWidget {
  final bool hasCheckedInToday;
  final bool isLoading;

  const StudentAttendanceReminder({
    super.key,
    required this.hasCheckedInToday,
    required this.isLoading,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading || hasCheckedInToday) {
      return const SizedBox();
    }

    return Container(
      margin: const EdgeInsets.all(AppSpacing.xl),
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.orange.shade400, Colors.deepOrange.shade400],
        ),
        borderRadius: AppSpacing.roundedLg,
        boxShadow: [
          BoxShadow(
            color: Colors.orange.withValues(alpha: 0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: AppSpacing.roundedMd,
            ),
            child: const Icon(
              Iconsax.warning_2,
              color: AppColors.cardBackground,
              size: 32,
            ),
          ),
          SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Reminder Absensi!',
                  style: TextStyle(
                    color: AppColors.cardBackground,
                    fontSize: AppTypography.titleLarge,
                    fontWeight: AppTypography.bold,
                  ),
                ),
                SizedBox(height: AppSpacing.xs),
                Text(
                  'Anda belum absen hari ini. Jangan lupa scan QR Code!',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: AppTypography.bodySmall,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: AppSpacing.sm),
          ElevatedButton(
            onPressed: () {
              // Navigate to QR scanner page (new attendance system)
              Navigator.pushNamed(context, '/user/qr-scanner');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.background,
              foregroundColor: Colors.deepOrange,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: AppSpacing.roundedSm,
              ),
            ),
            child: const Text(
              'Absen',
              style: TextStyle(fontWeight: AppTypography.bold),
            ),
          ),
        ],
      ),
    );
  }
}
