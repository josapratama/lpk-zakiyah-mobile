import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:lpkzkyh/core/constants/constants.dart';
import '../models/assignment_model.dart';
import '../widgets/assignment_card.dart';

class FinalProjectPage extends StatefulWidget {
  const FinalProjectPage({super.key});

  @override
  State<FinalProjectPage> createState() => _FinalProjectPageState();
}

class _FinalProjectPageState extends State<FinalProjectPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Mock data - replace with real service
  final List<AssignmentItem> _assignments = [
    AssignmentItem(
      id: '1',
      title: 'Latihan Percakapan Bahasa Jepang',
      subject: 'Bahasa Jepang',
      description:
          'Buat rekaman percakapan sehari-hari dalam bahasa Jepang minimal 3 menit.',
      dueDate: DateTime.now().add(const Duration(days: 3)),
      status: AssignmentStatus.pending,
    ),
    AssignmentItem(
      id: '2',
      title: 'Laporan Budaya Kerja Jepang',
      subject: 'Budaya Kerja',
      description:
          'Tulis laporan tentang perbedaan budaya kerja Indonesia dan Jepang.',
      dueDate: DateTime.now().add(const Duration(days: 7)),
      status: AssignmentStatus.submitted,
    ),
    AssignmentItem(
      id: '3',
      title: 'Kuis Keselamatan Kerja',
      subject: 'Keselamatan Kerja',
      description: 'Jawab 20 soal pilihan ganda tentang prosedur K3.',
      dueDate: DateTime.now().subtract(const Duration(days: 2)),
      status: AssignmentStatus.graded,
      score: 92,
    ),
    AssignmentItem(
      id: '4',
      title: 'Presentasi Etika Profesi',
      subject: 'Etika Profesi',
      description:
          'Buat presentasi 10 slide tentang etika dalam lingkungan kerja Jepang.',
      dueDate: DateTime.now().subtract(const Duration(days: 5)),
      status: AssignmentStatus.graded,
      score: 85,
    ),
    AssignmentItem(
      id: '5',
      title: 'Praktik Teknik Dasar',
      subject: 'Teknik Dasar',
      description: 'Selesaikan modul praktik teknik dasar manufaktur.',
      dueDate: DateTime.now().add(const Duration(days: 1)),
      status: AssignmentStatus.pending,
    ),
  ];

  List<AssignmentItem> get _pending =>
      _assignments.where((a) => a.status == AssignmentStatus.pending).toList();
  List<AssignmentItem> get _submitted => _assignments
      .where((a) => a.status == AssignmentStatus.submitted)
      .toList();
  List<AssignmentItem> get _graded =>
      _assignments.where((a) => a.status == AssignmentStatus.graded).toList();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundGrey,
      appBar: AppBar(
        title:
            const Text('Tugas', style: AppTypography.appBarTitle),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          indicatorWeight: 3,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          labelStyle:
              const TextStyle(fontWeight: AppTypography.bold, fontSize: AppTypography.bodySmall),
          tabs: [
            Tab(text: 'Belum (${_pending.length})'),
            Tab(text: 'Dikumpul (${_submitted.length})'),
            Tab(text: 'Dinilai (${_graded.length})'),
          ],
        ),
      ),
      body: Column(
        children: [
          _buildSummaryBar(),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildList(_pending, 'Tidak ada tugas yang perlu dikerjakan',
                    Iconsax.tick_circle),
                _buildList(_submitted, 'Belum ada tugas yang dikumpulkan',
                    Iconsax.document_upload),
                _buildList(_graded, 'Belum ada tugas yang dinilai',
                    Iconsax.medal_star),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryBar() {
    final total = _assignments.length;
    final done = _graded.length + _submitted.length;
    final progress = total > 0 ? done / total : 0.0;

    return Container(
      color: AppColors.primary,
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '$done dari $total tugas selesai',
                style: const TextStyle(color: Colors.white70, fontSize: AppTypography.bodySmall),
              ),
              Text(
                '${(progress * 100).toInt()}%',
                style: const TextStyle(
                  color: AppColors.cardBackground,
                  fontWeight: AppTypography.bold,
                  fontSize: AppTypography.bodySmall,
                ),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.sm),
          ClipRRect(
            borderRadius: AppSpacing.roundedSm,
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: AppColors.background.withValues(alpha: 0.3),
              valueColor: const AlwaysStoppedAnimation(Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildList(
      List<AssignmentItem> items, String emptyMsg, IconData emptyIcon) {
    if (items.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(emptyIcon, size: 64, color: AppColors.divider),
            SizedBox(height: AppSpacing.lg),
            Text(emptyMsg,
                style: TextStyle(color: AppColors.textSecondary, fontSize: AppTypography.titleSmall)),
          ],
        ),
      );
    }
    return ListView.builder(
      padding: AppSpacing.pagePadding,
      itemCount: items.length,
      itemBuilder: (_, i) => AssignmentCard(item: items[i]),
    );
  }
}
