import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:lpkzkyh/core/constants/constants.dart';

class UserGuidePage extends StatelessWidget {
  const UserGuidePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundGrey,
      appBar: AppBar(
        title: const Text(
          'Panduan Pengguna',
          style: TextStyle(
            fontWeight: AppTypography.bold,
            color: AppColors.cardBackground,
          ),
        ),
        backgroundColor: AppColors.primary,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.cardBackground),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header Section
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.xxl),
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
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Iconsax.book_1,
                      size: AppSpacing.iconXxl,
                      color: AppColors.cardBackground,
                    ),
                  ),
                  SizedBox(height: AppSpacing.lg),
                  const Text(
                    'Selamat Datang!',
                    style: TextStyle(
                      fontSize: AppTypography.displaySmall,
                      fontWeight: AppTypography.bold,
                      color: AppColors.cardBackground,
                    ),
                  ),
                  SizedBox(height: AppSpacing.sm),
                  const Text(
                    'Panduan lengkap menggunakan aplikasi LPK ZKY Hasan',
                    style: TextStyle(
                      fontSize: AppTypography.titleSmall,
                      color: Colors.white70,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),

            // Guide Items
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                children: [
                  _GuideSection(
                    title: 'Fitur Utama',
                    items: [
                      _GuideItem(
                        icon: Iconsax.home,
                        title: 'Beranda',
                        description:
                            'Halaman utama yang menampilkan ringkasan aktivitas, statistik kehadiran, dan berita terbaru.',
                      ),
                      _GuideItem(
                        icon: Iconsax.document,
                        title: 'Berita',
                        description:
                            'Lihat berita dan pengumuman terbaru dari lembaga. Berita yang di-pin akan muncul di bagian atas.',
                      ),
                      _GuideItem(
                        icon: Iconsax.calendar,
                        title: 'Jadwal',
                        description:
                            'Cek jadwal kelas dan kegiatan Anda. Anda dapat melihat jadwal harian, mingguan, dan bulanan.',
                      ),
                      _GuideItem(
                        icon: Iconsax.scan_barcode,
                        title: 'Absensi',
                        description:
                            'Lakukan absensi dengan scan QR code atau check-in manual. Pastikan Anda absen tepat waktu.',
                      ),
                    ],
                  ),
                  SizedBox(height: AppSpacing.lg),
                  _GuideSection(
                    title: 'Fitur Akademik',
                    items: [
                      _GuideItem(
                        icon: Iconsax.task_square,
                        title: 'Cek Nilai',
                        description:
                            'Lihat nilai dan hasil evaluasi Anda untuk setiap mata pelajaran atau keterampilan.',
                      ),
                      _GuideItem(
                        icon: Iconsax.book,
                        title: 'Data Akademik',
                        description:
                            'Akses data akademik lengkap termasuk riwayat kelas, materi pembelajaran, dan progres belajar.',
                      ),
                    ],
                  ),
                  SizedBox(height: AppSpacing.lg),
                  _GuideSection(
                    title: 'Profil & Pengaturan',
                    items: [
                      _GuideItem(
                        icon: Iconsax.user,
                        title: 'Profil Saya',
                        description:
                            'Lihat dan edit informasi profil Anda termasuk foto, nama, kontak, dan data pribadi lainnya.',
                      ),
                      _GuideItem(
                        icon: Iconsax.setting_2,
                        title: 'Pengaturan',
                        description:
                            'Atur preferensi aplikasi seperti bahasa, notifikasi, dan tema tampilan.',
                      ),
                    ],
                  ),
                  SizedBox(height: AppSpacing.xxl),

                  // Tips Section
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    decoration: BoxDecoration(
                      color: Colors.blue[50],
                      borderRadius: AppSpacing.roundedLg,
                      border: Border.all(
                        color: Colors.blue[100]!,
                        width: 1,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Iconsax.lamp_on,
                              color: Colors.blue[700],
                              size: AppSpacing.iconMd,
                            ),
                            SizedBox(width: AppSpacing.md),
                            Text(
                              'Tips Penggunaan',
                              style: TextStyle(
                                fontSize: AppTypography.headlineSmall,
                                fontWeight: AppTypography.bold,
                                color: Colors.blue[900],
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: AppSpacing.lg),
                        _TipItem(
                          text:
                              'Pastikan Anda melakukan absensi setiap hari untuk mencatat kehadiran.',
                        ),
                        _TipItem(
                          text:
                              'Periksa berita secara berkala untuk mendapatkan informasi terbaru.',
                        ),
                        _TipItem(
                          text:
                              'Gunakan fitur jadwal untuk mengatur waktu belajar Anda.',
                        ),
                        _TipItem(
                          text:
                              'Hubungi admin jika mengalami kendala atau butuh bantuan.',
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: AppSpacing.xxl),
                  // Help Section
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.xl),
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
                    ),
                    child: Column(
                      children: [
                        const Icon(
                          Iconsax.message_question,
                          size: AppSpacing.iconXxl,
                          color: AppColors.cardBackground,
                        ),
                        SizedBox(height: AppSpacing.lg),
                        const Text(
                          'Butuh Bantuan?',
                          style: TextStyle(
                            fontSize: AppTypography.headlineMedium,
                            fontWeight: AppTypography.bold,
                            color: AppColors.cardBackground,
                          ),
                        ),
                        SizedBox(height: AppSpacing.sm),
                        const Text(
                          'Jika Anda mengalami kesulitan atau memiliki pertanyaan, silakan hubungi admin atau instruktur Anda.',
                          style: TextStyle(
                            fontSize: AppTypography.titleSmall,
                            color: Colors.white70,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Guide Section Widget
class _GuideSection extends StatelessWidget {
  final String title;
  final List<_GuideItem> items;

  const _GuideSection({
    required this.title,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: AppSpacing.roundedLg,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Text(
              title,
              style: const TextStyle(
                fontSize: AppTypography.headlineSmall,
                fontWeight: AppTypography.bold,
                color: AppColors.primary,
              ),
            ),
          ),
          const Divider(height: 1),
          ...items,
        ],
      ),
    );
  }
}

// Guide Item Widget
class _GuideItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;

  const _GuideItem({
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.primary
                  .withValues(alpha: 0.1),
              borderRadius: AppSpacing.roundedMd,
            ),
            child: Icon(
              icon,
              size: AppSpacing.iconMd,
              color: AppColors.primary,
            ),
          ),
          SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: AppTypography.titleLarge,
                    fontWeight: AppTypography.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: AppSpacing.xs),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: AppTypography.titleSmall,
                    color: AppColors.textSecondary,
                    height: 1.5,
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

// Tip Item Widget
class _TipItem extends StatelessWidget {
  final String text;

  const _TipItem({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.check_circle,
            size: AppSpacing.iconSm,
            color: Colors.blue[700],
          ),
          SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: AppTypography.titleSmall,
                color: Colors.blue[900],
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
