import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';
import 'package:lpkzkyh/core/constants/constants.dart';
import '../models/consultation_model.dart';
import 'consultation_chat_page.dart';

class InstructorConsultationPage extends StatefulWidget {
  const InstructorConsultationPage({super.key});

  @override
  State<InstructorConsultationPage> createState() =>
      _InstructorConsultationPageState();
}

class _InstructorConsultationPageState
    extends State<InstructorConsultationPage> {
  final _searchController = TextEditingController();
  String _query = '';

  // Mock data - replace with real Firestore query
  final List<InstructorContact> _instructors = [
    InstructorContact(
      id: '1',
      name: 'Sensei Tanaka',
      subject: 'Bahasa Jepang',
      avatarInitials: 'ST',
      isOnline: true,
      lastMessage: 'Jangan lupa kerjakan latihan percakapan ya!',
      lastMessageTime: DateTime.now().subtract(const Duration(minutes: 10)),
      unreadCount: 2,
    ),
    InstructorContact(
      id: '2',
      name: 'Bpk. Ahmad',
      subject: 'Budaya Kerja',
      avatarInitials: 'BA',
      isOnline: false,
      lastMessage: 'Laporan sudah saya terima, bagus!',
      lastMessageTime: DateTime.now().subtract(const Duration(hours: 2)),
      unreadCount: 0,
    ),
    InstructorContact(
      id: '3',
      name: 'Ibu Sari',
      subject: 'Keselamatan Kerja',
      avatarInitials: 'IS',
      isOnline: true,
      lastMessage: 'Ada pertanyaan tentang materi K3?',
      lastMessageTime: DateTime.now().subtract(const Duration(days: 1)),
      unreadCount: 1,
    ),
    InstructorContact(
      id: '4',
      name: 'Ibu Dewi',
      subject: 'Komunikasi',
      avatarInitials: 'ID',
      isOnline: false,
      lastMessage: 'Selamat, nilai kamu sangat baik!',
      lastMessageTime: DateTime.now().subtract(const Duration(days: 2)),
      unreadCount: 0,
    ),
    InstructorContact(
      id: '5',
      name: 'Bpk. Rudi',
      subject: 'Teknik Dasar',
      avatarInitials: 'BR',
      isOnline: false,
      lastMessage: null,
      lastMessageTime: null,
      unreadCount: 0,
    ),
  ];

  List<InstructorContact> get _filtered => _instructors
      .where((i) =>
          i.name.toLowerCase().contains(_query.toLowerCase()) ||
          i.subject.toLowerCase().contains(_query.toLowerCase()))
      .toList();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundGrey,
      appBar: AppBar(
        title: const Text('Konsultasi',
            style: AppTypography.appBarTitle),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Column(
        children: [
          _buildSearchBar(),
          _buildOnlineIndicator(),
          Expanded(
            child: _filtered.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: _filtered.length,
                    itemBuilder: (_, i) => _buildContactTile(_filtered[i]),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      color: AppColors.primary,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: TextField(
        controller: _searchController,
        onChanged: (v) => setState(() => _query = v),
        style: const TextStyle(color: AppColors.cardBackground),
        decoration: InputDecoration(
          hintText: 'Cari instruktur...',
          hintStyle: const TextStyle(color: Colors.white60),
          prefixIcon: const Icon(Iconsax.search_normal,
              color: Colors.white70, size: 20),
          suffixIcon: _query.isNotEmpty
              ? IconButton(
                  icon: const Icon(Iconsax.close_circle,
                      color: Colors.white70, size: 20),
                  onPressed: () {
                    _searchController.clear();
                    setState(() => _query = '');
                  },
                )
              : null,
          filled: true,
          fillColor: AppColors.background.withValues(alpha: 0.15),
          border: OutlineInputBorder(
            borderRadius: AppSpacing.roundedLg,
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
        ),
      ),
    );
  }

  Widget _buildOnlineIndicator() {
    final onlineCount = _instructors.where((i) => i.isOnline).length;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(width: AppSpacing.sm - AppSpacing.xs),
          Text(
            '$onlineCount instruktur online',
            style: TextStyle(fontSize: AppTypography.labelMedium, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildContactTile(InstructorContact contact) {
    return InkWell(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ConsultationChatPage(contact: contact),
        ),
      ),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        padding: AppSpacing.cardPadding,
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: AppSpacing.roundedLg,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Stack(
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: AppColors.primarySurface,
                  child: Text(
                    contact.avatarInitials,
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: AppTypography.bold,
                      fontSize: AppTypography.titleMedium,
                    ),
                  ),
                ),
                if (contact.isOnline)
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.cardBackground, width: 2),
                      ),
                    ),
                  ),
              ],
            ),
            SizedBox(width: AppSpacing.lg - AppSpacing.xs),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          contact.name,
                          style: const TextStyle(
                            fontSize: AppTypography.titleSmall,
                            fontWeight: AppTypography.semiBold,
                          ),
                        ),
                      ),
                      if (contact.lastMessageTime != null)
                        Text(
                          _formatTime(contact.lastMessageTime!),
                          style:
                              TextStyle(fontSize: AppTypography.labelSmall, color: AppColors.textSecondary),
                        ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    contact.subject,
                    style: const TextStyle(
                      fontSize: AppTypography.labelSmall,
                      color: AppColors.primary,
                      fontWeight: AppTypography.medium,
                    ),
                  ),
                  if (contact.lastMessage != null) ...[
                    SizedBox(height: AppSpacing.xs),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            contact.lastMessage!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: AppTypography.labelMedium,
                              color: contact.unreadCount > 0
                                  ? AppColors.textPrimary
                                  : AppColors.textSecondary,
                              fontWeight: contact.unreadCount > 0
                                  ? FontWeight.w500
                                  : FontWeight.normal,
                            ),
                          ),
                        ),
                        if (contact.unreadCount > 0)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 7, vertical: 2),
                            decoration: const BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                            ),
                            child: Text(
                              '${contact.unreadCount}',
                              style: const TextStyle(
                                color: AppColors.cardBackground,
                                fontSize: AppTypography.labelSmall,
                                fontWeight: AppTypography.bold,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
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
          Icon(Iconsax.message_search, size: 64, color: AppColors.divider),
          SizedBox(height: AppSpacing.lg),
          Text('Instruktur tidak ditemukan',
              style: TextStyle(color: AppColors.textSecondary)),
        ],
      ),
    );
  }

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    final diff = now.difference(time);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m';
    if (diff.inHours < 24) return '${diff.inHours}j';
    return DateFormat('dd/MM').format(time);
  }
}
