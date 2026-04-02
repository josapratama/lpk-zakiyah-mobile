import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:lpkzkyh/core/constants/constants.dart';

class InviteFriendsPage extends StatefulWidget {
  const InviteFriendsPage({super.key});

  @override
  State<InviteFriendsPage> createState() => _InviteFriendsPageState();
}

class _InviteFriendsPageState extends State<InviteFriendsPage> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  // Mock data — replace with real Firestore user query
  final List<_FriendItem> _friends = const [
    _FriendItem(
        name: 'Andi Pratama', initials: 'AP', status: 'Kelas Bahasa Jepang A'),
    _FriendItem(
        name: 'Budi Santoso', initials: 'BS', status: 'Kelas Bahasa Jepang B'),
    _FriendItem(
        name: 'Caca Rahayu', initials: 'CR', status: 'Kelas Budaya Kerja'),
    _FriendItem(
        name: 'Dina Marlina', initials: 'DM', status: 'Kelas Bahasa Jepang A'),
    _FriendItem(
        name: 'Eka Saputra', initials: 'ES', status: 'Kelas Teknik Dasar'),
    _FriendItem(
        name: 'Faris Hidayat', initials: 'FH', status: 'Kelas Bahasa Jepang B'),
    _FriendItem(
        name: 'Gita Nuraini', initials: 'GN', status: 'Kelas Komunikasi'),
    _FriendItem(
        name: 'Hendra Wijaya', initials: 'HW', status: 'Kelas Teknik Dasar'),
  ];

  final Set<String> _invited = {};

  List<_FriendItem> get _filtered => _friends
      .where((f) =>
          f.name.toLowerCase().contains(_query.toLowerCase()) ||
          f.status.toLowerCase().contains(_query.toLowerCase()))
      .toList();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _invite(String name) {
    setState(() => _invited.add(name));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Undangan dikirim ke $name'),
        backgroundColor: AppColors.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: AppSpacing.roundedMd),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundGrey,
      appBar: AppBar(
        title: const Text('Undang Teman',
            style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.textWhite,
        elevation: 0,
      ),
      body: Column(
        children: [
          _buildHeader(),
          _buildSearchBar(),
          Expanded(
            child: _filtered.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    padding: EdgeInsets.all(AppSpacing.lg),
                    itemCount: _filtered.length,
                    itemBuilder: (_, i) => _buildFriendTile(_filtered[i]),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      color: AppColors.primary,
      padding:
          EdgeInsets.fromLTRB(AppSpacing.xl, 0, AppSpacing.xl, AppSpacing.xxl),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.textWhite.withValues(alpha: 0.2),
              borderRadius: AppSpacing.roundedMd,
            ),
            child: Icon(Iconsax.people,
                color: AppColors.textWhite, size: AppSpacing.iconLg),
          ),
          SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Ajak Teman Bergabung',
                    style: TextStyle(
                        color: AppColors.textWhite,
                        fontSize: AppTypography.titleLarge,
                        fontWeight: AppTypography.bold)),
                SizedBox(height: AppSpacing.xs),
                Text('${_invited.length} undangan terkirim',
                    style: TextStyle(
                        color: AppColors.textWhite.withValues(alpha: 0.8),
                        fontSize: AppTypography.labelMedium)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      color: AppColors.primary,
      padding:
          EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.lg),
      child: TextField(
        controller: _searchController,
        onChanged: (v) => setState(() => _query = v),
        style: const TextStyle(color: AppColors.textWhite),
        decoration: InputDecoration(
          hintText: 'Cari teman...',
          hintStyle: TextStyle(
              color: AppColors.textWhite.withValues(alpha: 0.6),
              fontSize: AppTypography.bodyMedium),
          prefixIcon: const Icon(Iconsax.search_normal,
              color: AppColors.textWhite, size: 20),
          suffixIcon: _query.isNotEmpty
              ? IconButton(
                  icon: const Icon(Iconsax.close_circle,
                      color: AppColors.textWhite, size: 20),
                  onPressed: () {
                    _searchController.clear();
                    setState(() => _query = '');
                  },
                )
              : null,
          filled: true,
          fillColor: AppColors.textWhite.withValues(alpha: 0.15),
          border: OutlineInputBorder(
            borderRadius: AppSpacing.roundedLg,
            borderSide: BorderSide.none,
          ),
          contentPadding: EdgeInsets.symmetric(vertical: AppSpacing.md),
        ),
      ),
    );
  }

  Widget _buildFriendTile(_FriendItem friend) {
    final isInvited = _invited.contains(friend.name);
    return Container(
      margin: EdgeInsets.only(bottom: AppSpacing.sm),
      padding: AppSpacing.cardPadding,
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: AppSpacing.roundedLg,
        boxShadow: AppSpacing.shadowSm,
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: AppColors.primarySurface,
            child: Text(friend.initials,
                style: TextStyle(
                    color: AppColors.primary,
                    fontWeight: AppTypography.bold,
                    fontSize: AppTypography.bodySmall)),
          ),
          SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(friend.name,
                    style: TextStyle(
                        fontSize: AppTypography.titleSmall,
                        fontWeight: AppTypography.semiBold)),
                SizedBox(height: AppSpacing.xs / 2),
                Text(friend.status,
                    style: TextStyle(
                        fontSize: AppTypography.labelMedium,
                        color: AppColors.textSecondary)),
              ],
            ),
          ),
          GestureDetector(
            onTap: isInvited ? null : () => _invite(friend.name),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: EdgeInsets.symmetric(
                  horizontal: AppSpacing.md, vertical: AppSpacing.sm),
              decoration: BoxDecoration(
                color: isInvited ? AppColors.primarySurface : AppColors.primary,
                borderRadius: AppSpacing.roundedFull,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isInvited ? Iconsax.tick_circle : Iconsax.user_add,
                    size: AppTypography.labelMedium,
                    color: isInvited ? AppColors.primary : AppColors.textWhite,
                  ),
                  SizedBox(width: AppSpacing.xs),
                  Text(
                    isInvited ? 'Terkirim' : 'Undang',
                    style: TextStyle(
                        fontSize: AppTypography.labelMedium,
                        fontWeight: AppTypography.semiBold,
                        color: isInvited
                            ? AppColors.primary
                            : AppColors.textWhite),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Iconsax.people, size: 64, color: Colors.grey[300]),
          SizedBox(height: AppSpacing.lg),
          Text('Teman tidak ditemukan',
              style: TextStyle(
                  fontSize: AppTypography.titleMedium,
                  color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}

class _FriendItem {
  final String name;
  final String initials;
  final String status;

  const _FriendItem(
      {required this.name, required this.initials, required this.status});
}
