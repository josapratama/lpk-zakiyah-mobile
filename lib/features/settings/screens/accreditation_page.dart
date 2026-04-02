import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:lpkzkyh/core/constants/constants.dart';

class AccreditationPage extends StatelessWidget {
  const AccreditationPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Akreditasi'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      backgroundColor: AppColors.backgroundGrey,
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header Card
            Container(
              width: double.infinity,
              margin: const EdgeInsets.all(AppSpacing.lg),
              padding: const EdgeInsets.all(AppSpacing.xxl),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.primary,
                    AppColors.primaryDark,
                  ],
                ),
                borderRadius: AppSpacing.roundedLg,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    decoration: BoxDecoration(
                      color: AppColors.cardBackground,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Iconsax.medal_star,
                      size: AppSpacing.iconXxl,
                      color: AppColors.primary,
                    ),
                  ),
                  SizedBox(height: AppSpacing.lg),
                  const Text(
                    'LPK Zakiyah',
                    style: TextStyle(
                      fontSize: AppTypography.displaySmall,
                      fontWeight: AppTypography.bold,
                      color: AppColors.cardBackground,
                    ),
                  ),
                  SizedBox(height: AppSpacing.sm),
                  const Text(
                    'Lembaga Pelatihan Kerja Terakreditasi',
                    style: TextStyle(
                      fontSize: AppTypography.titleSmall,
                      color: Colors.white70,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),

            // Accreditation Info
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.all(AppSpacing.xl),
              decoration: BoxDecoration(
                color: AppColors.cardBackground,
                borderRadius: AppSpacing.roundedLg,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Informasi Akreditasi',
                    style: TextStyle(
                      fontSize: AppTypography.headlineSmall,
                      fontWeight: AppTypography.bold,
                    ),
                  ),
                  SizedBox(height: AppSpacing.xl),
                  _buildInfoRow(
                    icon: Iconsax.building,
                    label: 'Nama Lembaga',
                    value: 'LPK Zakiyah Muara Enim',
                  ),
                  const Divider(height: 24),
                  _buildInfoRow(
                    icon: Iconsax.location,
                    label: 'Lokasi',
                    value: 'Muara Enim, Sumatera Selatan',
                  ),
                  const Divider(height: 24),
                  _buildInfoRow(
                    icon: Iconsax.medal,
                    label: 'Status Akreditasi',
                    value: 'Terakreditasi',
                    valueColor: Colors.green,
                  ),
                  const Divider(height: 24),
                  _buildInfoRow(
                    icon: Iconsax.document_text,
                    label: 'Nomor SK',
                    value: 'SK/XXX/XXXX/2024',
                  ),
                  const Divider(height: 24),
                  _buildInfoRow(
                    icon: Iconsax.calendar,
                    label: 'Berlaku Hingga',
                    value: '31 Desember 2027',
                  ),
                ],
              ),
            ),

            SizedBox(height: AppSpacing.lg),

            // Programs Card
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.all(AppSpacing.xl),
              decoration: BoxDecoration(
                color: AppColors.cardBackground,
                borderRadius: AppSpacing.roundedLg,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Program Pelatihan',
                    style: TextStyle(
                      fontSize: AppTypography.headlineSmall,
                      fontWeight: AppTypography.bold,
                    ),
                  ),
                  SizedBox(height: AppSpacing.lg),
                  _buildProgramItem('Teknologi Informasi'),
                  _buildProgramItem('Bahasa Asing'),
                  _buildProgramItem('Keterampilan Kerja'),
                  _buildProgramItem('Pengembangan Diri'),
                ],
              ),
            ),

            SizedBox(height: AppSpacing.lg),

            // Contact Card
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.all(AppSpacing.xl),
              decoration: BoxDecoration(
                color: AppColors.cardBackground,
                borderRadius: AppSpacing.roundedLg,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Kontak',
                    style: TextStyle(
                      fontSize: AppTypography.headlineSmall,
                      fontWeight: AppTypography.bold,
                    ),
                  ),
                  SizedBox(height: AppSpacing.lg),
                  _buildContactItem(
                    icon: Iconsax.call,
                    text: '+62 XXX XXXX XXXX',
                  ),
                  SizedBox(height: AppSpacing.md),
                  _buildContactItem(
                    icon: Iconsax.sms,
                    text: 'info@lpkzakiyah.ac.id',
                  ),
                  SizedBox(height: AppSpacing.md),
                  _buildContactItem(
                    icon: Iconsax.global,
                    text: 'www.lpkzakiyah.ac.id',
                  ),
                ],
              ),
            ),

            SizedBox(height: AppSpacing.xxxl),

            // Footer
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'Sumber Data: LPK Zakiyah Muara Enim',
                style: TextStyle(
                  fontSize: AppTypography.labelMedium,
                  fontStyle: FontStyle.italic,
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
            ),

            SizedBox(height: AppSpacing.xxxl),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
    Color? valueColor,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(AppSpacing.sm),
          decoration: BoxDecoration(
            color:
                AppColors.primary.withValues(alpha: 0.1),
            borderRadius: AppSpacing.roundedSm,
          ),
          child: Icon(
            icon,
            size: AppSpacing.iconSm,
            color: AppColors.primary,
          ),
        ),
        SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: AppTypography.bodySmall,
                  color: AppColors.textSecondary,
                ),
              ),
              SizedBox(height: AppSpacing.xs),
              Text(
                value,
                style: TextStyle(
                  fontSize: AppTypography.titleMedium,
                  fontWeight: AppTypography.semiBold,
                  color: valueColor ?? AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildProgramItem(String program) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppColors.primary
                  .withValues(alpha: 0.1),
              borderRadius: AppSpacing.roundedXs,
            ),
            child: const Icon(
              Iconsax.tick_circle,
              size: 16,
              color: AppColors.primary,
            ),
          ),
          SizedBox(width: AppSpacing.md),
          Text(
            program,
            style: const TextStyle(
              fontSize: AppTypography.titleMedium,
              fontWeight: AppTypography.medium,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactItem({
    required IconData icon,
    required String text,
  }) {
    return Row(
      children: [
        Icon(
          icon,
          size: AppSpacing.iconSm,
          color: AppColors.primary,
        ),
        SizedBox(width: AppSpacing.md),
        Text(
          text,
          style: const TextStyle(
            fontSize: AppTypography.titleSmall,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}
