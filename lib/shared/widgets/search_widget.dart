import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:lpkzkyh/core/constants/constants.dart';

/// Searchable item model — extend this for real data
class SearchItem {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  const SearchItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    this.onTap,
  });
}

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  String _query = '';

  // App-wide searchable items — replace/extend with real Firestore data
  static const List<SearchItem> _allItems = [
    SearchItem(
        title: 'Jadwal Pelajaran',
        subtitle: 'Lihat jadwal kelas',
        icon: Iconsax.calendar_1,
        color: AppColors.primary),
    SearchItem(
        title: 'Nilai',
        subtitle: 'Cek nilai mata pelajaran',
        icon: Iconsax.medal_star,
        color: AppColors.accentTeal),
    SearchItem(
        title: 'Tugas',
        subtitle: 'Daftar tugas yang harus dikerjakan',
        icon: Iconsax.task_square,
        color: AppColors.accentOrange),
    SearchItem(
        title: 'Absensi',
        subtitle: 'Riwayat kehadiran',
        icon: Iconsax.clipboard_tick,
        color: AppColors.primary),
    SearchItem(
        title: 'Materi',
        subtitle: 'Bahan ajar dan modul',
        icon: Iconsax.book_1,
        color: AppColors.accentBlue),
    SearchItem(
        title: 'Konsultasi',
        subtitle: 'Chat dengan instruktur',
        icon: Iconsax.message,
        color: AppColors.accentTeal),
    SearchItem(
        title: 'Progress Belajar',
        subtitle: 'Pantau kemajuan belajar',
        icon: Iconsax.chart,
        color: AppColors.accentOrange),
    SearchItem(
        title: 'Data Akademik',
        subtitle: 'Informasi data siswa',
        icon: Iconsax.user,
        color: AppColors.primary),
    SearchItem(
        title: 'Berita',
        subtitle: 'Informasi terbaru dari LPK',
        icon: Iconsax.notification,
        color: AppColors.accentBlue),
    SearchItem(
        title: 'Pengaturan',
        subtitle: 'Atur preferensi aplikasi',
        icon: Iconsax.setting_2,
        color: AppColors.textSecondary),
  ];

  List<SearchItem> get _results {
    if (_query.isEmpty) return _allItems;
    return _allItems
        .where((item) =>
            item.title.toLowerCase().contains(_query.toLowerCase()) ||
            item.subtitle.toLowerCase().contains(_query.toLowerCase()))
        .toList();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance
        .addPostFrameCallback((_) => _focusNode.requestFocus());
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundGrey,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.textWhite,
        elevation: 0,
        titleSpacing: AppSpacing.sm,
        title: Padding(
          padding: EdgeInsets.only(right: AppSpacing.lg),
          child: TextField(
            controller: _controller,
            focusNode: _focusNode,
            style: const TextStyle(color: AppColors.textWhite),
            decoration: InputDecoration(
              hintText: 'Cari menu, materi, jadwal...',
              hintStyle: TextStyle(
                  color: AppColors.textWhite.withValues(alpha: 0.6),
                  fontSize: AppTypography.bodyMedium),
              border: InputBorder.none,
              suffixIcon: _query.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Iconsax.close_circle,
                          color: AppColors.textWhite, size: 20),
                      onPressed: () {
                        _controller.clear();
                        setState(() => _query = '');
                      },
                    )
                  : null,
            ),
            onChanged: (v) => setState(() => _query = v),
          ),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_query.isEmpty) _buildQuickCategories(),
          Expanded(
            child: _results.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    padding: EdgeInsets.all(AppSpacing.lg),
                    itemCount: _results.length,
                    itemBuilder: (_, i) => _buildResultTile(_results[i]),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickCategories() {
    return Container(
      color: AppColors.cardBackground,
      padding: EdgeInsets.fromLTRB(
          AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Pencarian Cepat',
              style: TextStyle(
                  fontSize: AppTypography.labelMedium,
                  color: AppColors.textSecondary,
                  fontWeight: AppTypography.semiBold)),
          SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: ['Jadwal', 'Nilai', 'Tugas', 'Absensi', 'Materi']
                .map((label) => GestureDetector(
                      onTap: () {
                        _controller.text = label;
                        setState(() => _query = label);
                      },
                      child: Container(
                        padding: AppSpacing.chipPadding,
                        decoration: BoxDecoration(
                          color: AppColors.primarySurface,
                          borderRadius: AppSpacing.roundedFull,
                          border: Border.all(color: AppColors.primaryLight),
                        ),
                        child: Text(label,
                            style: TextStyle(
                                fontSize: AppTypography.labelMedium,
                                color: AppColors.primary,
                                fontWeight: AppTypography.medium)),
                      ),
                    ))
                .toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildResultTile(SearchItem item) {
    return GestureDetector(
      onTap: item.onTap ??
          () => ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Membuka ${item.title}...')),
              ),
      child: Container(
        margin: EdgeInsets.only(bottom: AppSpacing.sm),
        padding: AppSpacing.cardPadding,
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: AppSpacing.roundedLg,
          boxShadow: AppSpacing.shadowSm,
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(AppSpacing.sm + AppSpacing.xs),
              decoration: BoxDecoration(
                color: item.color.withValues(alpha: 0.1),
                borderRadius: AppSpacing.roundedMd,
              ),
              child:
                  Icon(item.icon, color: item.color, size: AppSpacing.iconMd),
            ),
            SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.title,
                      style: TextStyle(
                          fontSize: AppTypography.titleSmall,
                          fontWeight: AppTypography.semiBold)),
                  SizedBox(height: AppSpacing.xs / 2),
                  Text(item.subtitle,
                      style: TextStyle(
                          fontSize: AppTypography.labelMedium,
                          color: AppColors.textSecondary)),
                ],
              ),
            ),
            Icon(Iconsax.arrow_right_3,
                size: AppSpacing.iconXs, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Iconsax.search_normal, size: 64, color: Colors.grey[300]),
          SizedBox(height: AppSpacing.lg),
          Text('Tidak ditemukan',
              style: TextStyle(
                  fontSize: AppTypography.titleMedium,
                  color: AppColors.textSecondary)),
          SizedBox(height: AppSpacing.xs),
          Text('Coba kata kunci lain',
              style: TextStyle(
                  fontSize: AppTypography.bodySmall,
                  color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}
