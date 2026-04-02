import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:lpkzkyh/core/constants/constants.dart';
import '../widgets/academic_info_tile.dart';

class AcademicDataPage extends StatelessWidget {
  const AcademicDataPage({super.key});

  // Mock data - replace with real service / Firestore fetch
  static const _studentData = {
    'name': 'Mujib Ikhsan',
    'nis': '2024001',
    'class': 'Kelas Bahasa Jepang A',
    'program': 'Magang Jepang',
    'batch': 'Angkatan 2024',
    'status': 'Aktif',
    'school': 'LPK Zakiyah Muara Enim',
    'instructor': 'Sensei Tanaka',
    'startDate': '01 Januari 2024',
    'endDate': '31 Desember 2024',
    'address': 'Muara Enim, Sumatera Selatan',
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundGrey,
      appBar: AppBar(
        title: const Text('Data Akademik',
            style: AppTypography.appBarTitle),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildProfileHeader(),
            Padding(
              padding: AppSpacing.pagePadding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSection('Informasi Siswa', [
                    AcademicInfoTile(
                        icon: Iconsax.user,
                        label: 'Nama Lengkap',
                        value: _studentData['name']!),
                    AcademicInfoTile(
                        icon: Iconsax.card,
                        label: 'NIS',
                        value: _studentData['nis']!),
                    AcademicInfoTile(
                        icon: Iconsax.people,
                        label: 'Kelas',
                        value: _studentData['class']!),
                    AcademicInfoTile(
                        icon: Iconsax.book_1,
                        label: 'Program',
                        value: _studentData['program']!),
                    AcademicInfoTile(
                        icon: Iconsax.award,
                        label: 'Angkatan',
                        value: _studentData['batch']!),
                  ]),
                  SizedBox(height: AppSpacing.xl),
                  _buildSection('Informasi Lembaga', [
                    AcademicInfoTile(
                        icon: Iconsax.building,
                        label: 'Lembaga',
                        value: _studentData['school']!),
                    AcademicInfoTile(
                        icon: Iconsax.teacher,
                        label: 'Instruktur',
                        value: _studentData['instructor']!),
                    AcademicInfoTile(
                        icon: Iconsax.calendar_1,
                        label: 'Mulai',
                        value: _studentData['startDate']!),
                    AcademicInfoTile(
                        icon: Iconsax.calendar_remove,
                        label: 'Selesai',
                        value: _studentData['endDate']!),
                    AcademicInfoTile(
                        icon: Iconsax.location,
                        label: 'Alamat',
                        value: _studentData['address']!),
                  ]),
                  SizedBox(height: AppSpacing.xl),
                  _buildDocumentSection(context),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader() {
    return Container(
      color: AppColors.primary,
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      child: Row(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.cardBackground, width: 2),
            ),
            child: const Icon(Iconsax.user, color: AppColors.cardBackground, size: 36),
          ),
          SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _studentData['name']!,
                  style: const TextStyle(
                    color: AppColors.cardBackground,
                    fontSize: AppTypography.headlineSmall,
                    fontWeight: AppTypography.bold,
                  ),
                ),
                SizedBox(height: AppSpacing.xs),
                Text(
                  _studentData['class']!,
                  style: const TextStyle(color: Colors.white70, fontSize: AppTypography.bodySmall),
                ),
                SizedBox(height: AppSpacing.sm),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: AppSpacing.roundedFull,
                    border:
                        Border.all(color: Colors.white.withValues(alpha: 0.4)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Iconsax.tick_circle,
                          color: AppColors.cardBackground, size: 12),
                      SizedBox(width: AppSpacing.xs),
                      Text(
                        _studentData['status']!,
                        style:
                            const TextStyle(color: AppColors.cardBackground, fontSize: AppTypography.labelSmall),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> tiles) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title,
            style: const TextStyle(fontSize: AppTypography.titleMedium, fontWeight: AppTypography.bold)),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            color: AppColors.cardBackground,
            borderRadius: AppSpacing.roundedLg,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: List.generate(
                tiles.length,
                (i) => Column(
                      children: [
                        tiles[i],
                        if (i < tiles.length - 1)
                          const Divider(height: 1, indent: 56),
                      ],
                    )),
          ),
        ),
      ],
    );
  }

  Widget _buildDocumentSection(BuildContext context) {
    final docs = [
      {
        'label': 'Kartu Pelajar',
        'icon': Iconsax.card,
        'color': AppColors.primary
      },
      {
        'label': 'Surat Keterangan',
        'icon': Iconsax.document_text,
        'color': Colors.orange
      },
      {
        'label': 'Transkrip Nilai',
        'icon': Iconsax.medal_star,
        'color': Colors.blue
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Dokumen',
            style: TextStyle(fontSize: AppTypography.titleMedium, fontWeight: AppTypography.bold)),
        const SizedBox(height: 10),
        Row(
          children: docs.map((d) {
            final color = d['color'] as Color;
            return Expanded(
              child: GestureDetector(
                onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('${d['label']} akan segera tersedia')),
                ),
                child: Container(
                  margin: const EdgeInsets.only(right: 10),
                  padding: AppSpacing.cardPadding,
                  decoration: BoxDecoration(
                    color: AppColors.cardBackground,
                    borderRadius: AppSpacing.roundedLg,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.1),
                          borderRadius: AppSpacing.roundedSm + AppSpacing.roundedXs,
                        ),
                        child:
                            Icon(d['icon'] as IconData, color: color, size: 22),
                      ),
                      SizedBox(height: AppSpacing.sm),
                      Text(
                        d['label'] as String,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: AppTypography.labelSmall, fontWeight: AppTypography.medium),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
