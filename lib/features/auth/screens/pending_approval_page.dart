import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/services/services_exports.dart';
import '../../../core/providers/language_provider.dart';
import 'package:lpkzkyh/core/constants/constants.dart';

class PendingApprovalPage extends StatelessWidget {
  const PendingApprovalPage({super.key});

  @override
  Widget build(BuildContext context) {
    final lang = Provider.of<LanguageProvider>(context);
    final authService = AuthService();
    final isIndonesian = lang.locale.languageCode == 'id';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Icon
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: Colors.orange[50],
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.hourglass_empty_rounded,
                  size: 60,
                  color: Colors.orange[700],
                ),
              ),
              SizedBox(height: AppSpacing.xxxl),

              // Title
              Text(
                isIndonesian ? 'Menunggu Persetujuan' : 'Pending Approval',
                style: const TextStyle(
                  fontSize: AppTypography.displayMedium,
                  fontWeight: AppTypography.bold,
                  color: AppColors.textPrimary,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: AppSpacing.lg),

              // Description
              Text(
                isIndonesian
                    ? 'Pendaftaran Anda sedang ditinjau oleh administrator. Anda akan menerima notifikasi setelah akun Anda disetujui.'
                    : 'Your registration is being reviewed by an administrator. You will receive a notification once your account is approved.',
                style: TextStyle(
                  fontSize: AppTypography.titleLarge,
                  color: AppColors.textSecondary,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 48),

              // Info Card
              Container(
                padding: const EdgeInsets.all(AppSpacing.xl),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: AppSpacing.roundedMd,
                  border: Border.all(color: Colors.blue[200]!),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.blue[700]),
                    SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Text(
                        isIndonesian
                            ? 'Proses persetujuan biasanya memakan waktu 1-2 hari kerja.'
                            : 'The approval process usually takes 1-2 business days.',
                        style: TextStyle(
                          fontSize: AppTypography.titleSmall,
                          color: Colors.blue[900],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 48),

              // Logout Button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: OutlinedButton(
                  onPressed: () async {
                    await authService.signOut();
                    if (context.mounted) {
                      Navigator.pushNamedAndRemoveUntil(
                        context,
                        '/login',
                        (route) => false,
                      );
                    }
                  },
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.primary),
                    shape: RoundedRectangleBorder(
                      borderRadius: AppSpacing.roundedMd,
                    ),
                  ),
                  child: Text(
                    isIndonesian ? 'Keluar' : 'Logout',
                    style: const TextStyle(
                      fontSize: AppTypography.titleLarge,
                      fontWeight: AppTypography.bold,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
