import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';
import 'package:lpkzkyh/core/constants/constants.dart';
import 'chat_bot_page.dart';
import 'consultation_chat_page.dart';
import '../../settings/screens/invite_friends_page.dart';
import '../../../shared/widgets/search_widget.dart';
import '../models/consultation_model.dart';

class MessengerPage extends StatefulWidget {
  const MessengerPage({super.key});

  @override
  State<MessengerPage> createState() => _MessengerPageState();
}

class _MessengerPageState extends State<MessengerPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Mock conversations — replace with real Firestore stream
  final List<InstructorContact> _conversations = [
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
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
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
            const Text('Pesan', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.textWhite,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Iconsax.search_normal, size: 20),
            onPressed: () => Navigator.push(
                context, MaterialPageRoute(builder: (_) => const SearchPage())),
            tooltip: 'Cari',
          ),
          IconButton(
            icon: const Icon(Iconsax.user_add, size: 20),
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const InviteFriendsPage())),
            tooltip: 'Undang Teman',
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.textWhite,
          indicatorWeight: 3,
          labelColor: AppColors.textWhite,
          unselectedLabelColor: AppColors.textWhite.withValues(alpha: 0.6),
          labelStyle: TextStyle(
              fontWeight: AppTypography.semiBold,
              fontSize: AppTypography.labelLarge),
          tabs: const [
            Tab(text: 'Instruktur'),
            Tab(text: 'AI Asisten'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildInstructorTab(),
          _buildAITab(context),
        ],
      ),
    );
  }

  Widget _buildInstructorTab() {
    return Column(
      children: [
        _buildOnlineBar(),
        Expanded(
          child: _conversations.isEmpty
              ? _buildEmptyState('Belum ada percakapan', Iconsax.message_notif)
              : ListView.builder(
                  padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
                  itemCount: _conversations.length,
                  itemBuilder: (_, i) =>
                      _buildConversationTile(_conversations[i]),
                ),
        ),
      ],
    );
  }

  Widget _buildOnlineBar() {
    final online = _conversations.where((c) => c.isOnline).toList();
    if (online.isEmpty) return const SizedBox.shrink();

    return Container(
      color: AppColors.cardBackground,
      padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.lg, vertical: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Online Sekarang',
              style: TextStyle(
                  fontSize: AppTypography.labelMedium,
                  color: AppColors.textSecondary,
                  fontWeight: AppTypography.semiBold)),
          SizedBox(height: AppSpacing.sm),
          SizedBox(
            height: 72,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: online.length,
              separatorBuilder: (_, __) => SizedBox(width: AppSpacing.md),
              itemBuilder: (_, i) => _buildOnlineAvatar(online[i]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOnlineAvatar(InstructorContact contact) {
    return GestureDetector(
      onTap: () => _openChat(contact),
      child: Column(
        children: [
          Stack(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: AppColors.primarySurface,
                child: Text(contact.avatarInitials,
                    style: TextStyle(
                        color: AppColors.primary,
                        fontWeight: AppTypography.bold,
                        fontSize: AppTypography.bodySmall)),
              ),
              Positioned(
                right: 0,
                bottom: 0,
                child: Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                    border:
                        Border.all(color: AppColors.cardBackground, width: 2),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.xs),
          Text(contact.name.split(' ').first,
              style: TextStyle(
                  fontSize: AppTypography.caption,
                  color: AppColors.textSecondary)),
        ],
      ),
    );
  }

  Widget _buildConversationTile(InstructorContact contact) {
    return InkWell(
      onTap: () => _openChat(contact),
      child: Container(
        margin: EdgeInsets.symmetric(
            horizontal: AppSpacing.lg, vertical: AppSpacing.xs),
        padding: AppSpacing.cardPadding,
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: AppSpacing.roundedLg,
          boxShadow: AppSpacing.shadowSm,
        ),
        child: Row(
          children: [
            Stack(
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: AppColors.primarySurface,
                  child: Text(contact.avatarInitials,
                      style: TextStyle(
                          color: AppColors.primary,
                          fontWeight: AppTypography.bold,
                          fontSize: AppTypography.titleSmall)),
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
                        border: Border.all(
                            color: AppColors.cardBackground, width: 2),
                      ),
                    ),
                  ),
              ],
            ),
            SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(contact.name,
                            style: TextStyle(
                                fontSize: AppTypography.titleSmall,
                                fontWeight: contact.unreadCount > 0
                                    ? AppTypography.bold
                                    : AppTypography.semiBold)),
                      ),
                      if (contact.lastMessageTime != null)
                        Text(_formatTime(contact.lastMessageTime!),
                            style: TextStyle(
                                fontSize: AppTypography.caption,
                                color: contact.unreadCount > 0
                                    ? AppColors.primary
                                    : AppColors.textSecondary)),
                    ],
                  ),
                  SizedBox(height: AppSpacing.xs / 2),
                  Text(contact.subject,
                      style: TextStyle(
                          fontSize: AppTypography.caption,
                          color: AppColors.primary,
                          fontWeight: AppTypography.medium)),
                  if (contact.lastMessage != null) ...[
                    SizedBox(height: AppSpacing.xs / 2),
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
                                    ? AppTypography.medium
                                    : AppTypography.regular),
                          ),
                        ),
                        if (contact.unreadCount > 0)
                          Container(
                            padding: EdgeInsets.symmetric(
                                horizontal: AppSpacing.sm,
                                vertical: AppSpacing.xs / 2),
                            decoration: const BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                            ),
                            child: Text('${contact.unreadCount}',
                                style: TextStyle(
                                    color: AppColors.textWhite,
                                    fontSize: AppTypography.caption,
                                    fontWeight: AppTypography.bold)),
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

  Widget _buildAITab(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(AppSpacing.xl),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(AppSpacing.xxl),
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: AppSpacing.roundedXxl,
            ),
            child: Column(
              children: [
                Icon(Iconsax.message_question,
                    size: AppSpacing.iconXxl, color: AppColors.textWhite),
                SizedBox(height: AppSpacing.lg),
                Text('AI Asisten LPK',
                    style: TextStyle(
                        color: AppColors.textWhite,
                        fontSize: AppTypography.headlineSmall,
                        fontWeight: AppTypography.bold)),
                SizedBox(height: AppSpacing.sm),
                Text(
                  'Tanyakan apa saja tentang materi, jadwal, atau informasi LPK Zakiyah.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      color: AppColors.textWhite.withValues(alpha: 0.85),
                      fontSize: AppTypography.bodySmall,
                      height: AppTypography.lineHeightNormal),
                ),
                SizedBox(height: AppSpacing.xl),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const ChatBotPage())),
                    icon: const Icon(Iconsax.send_1),
                    label: const Text('Mulai Chat dengan AI'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.textWhite,
                      foregroundColor: AppColors.primary,
                      padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
                      shape: RoundedRectangleBorder(
                          borderRadius: AppSpacing.roundedMd),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: AppSpacing.xxl),
          Align(
            alignment: Alignment.centerLeft,
            child: Text('Pertanyaan Umum',
                style: TextStyle(
                    fontSize: AppTypography.titleSmall,
                    fontWeight: AppTypography.bold)),
          ),
          SizedBox(height: AppSpacing.md),
          ...[
            'Bagaimana cara mengajukan izin tidak hadir?',
            'Kapan jadwal ujian semester ini?',
            'Bagaimana cara melihat nilai saya?',
          ].map((q) => GestureDetector(
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const ChatBotPage())),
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
                      Icon(Iconsax.message_text,
                          size: AppSpacing.iconSm, color: AppColors.primary),
                      SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Text(q,
                            style: TextStyle(
                                fontSize: AppTypography.bodySmall,
                                color: AppColors.textPrimary)),
                      ),
                      Icon(Iconsax.arrow_right_3,
                          size: AppSpacing.iconXs,
                          color: AppColors.textSecondary),
                    ],
                  ),
                ),
              )),
        ],
      ),
    );
  }

  Widget _buildEmptyState(String msg, IconData icon) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 64, color: Colors.grey[300]),
          SizedBox(height: AppSpacing.lg),
          Text(msg,
              style: TextStyle(
                  fontSize: AppTypography.titleMedium,
                  color: AppColors.textSecondary)),
        ],
      ),
    );
  }

  void _openChat(InstructorContact contact) {
    Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) => ConsultationChatPage(contact: contact)));
  }

  String _formatTime(DateTime time) {
    final diff = DateTime.now().difference(time);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m';
    if (diff.inHours < 24) return '${diff.inHours}j';
    return DateFormat('dd/MM').format(time);
  }
}
