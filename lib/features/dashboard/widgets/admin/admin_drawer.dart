import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import '../../../../core/services/services_exports.dart';
import '../../../../core/providers/language_provider.dart';
import 'package:lpkzkyh/core/constants/constants.dart';

class AdminDrawer extends StatelessWidget {
  final AuthService authService;

  const AdminDrawer({
    super.key,
    required this.authService,
  });

  @override
  Widget build(BuildContext context) {
    final lang = Provider.of<LanguageProvider>(context);

    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          _buildDrawerHeader(lang),
          _buildDrawerItem(
            context,
            icon: Icons.dashboard,
            title: lang.t('dashboard'),
            onTap: () => Navigator.pop(context),
          ),
          _buildDrawerItem(
            context,
            icon: Icons.class_,
            title: lang.t('class_management'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/admin/classes');
            },
          ),
          _buildDrawerItem(
            context,
            icon: Icons.meeting_room,
            title: lang.t('room_management'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/admin/rooms');
            },
          ),
          _buildDrawerItem(
            context,
            icon: Icons.repeat,
            title: lang.t('recurring_schedules'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/admin/recurring-schedules');
            },
          ),
          _buildDrawerItem(
            context,
            icon: Icons.book,
            title: lang.t('material_management'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/admin/materials');
            },
          ),
          _buildDrawerItem(
            context,
            icon: Icons.calendar_month,
            title: lang.t('one_time_events'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/admin/schedules');
            },
          ),
          _buildDrawerItem(
            context,
            icon: Icons.newspaper,
            title: lang.t('news_management'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/admin/news');
            },
          ),
          _buildDrawerItem(
            context,
            icon: Icons.qr_code_2,
            title: 'QR Code Settings',
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/admin/qr-settings');
            },
          ),
          const Divider(),
          _buildDrawerItem(
            context,
            icon: Icons.language,
            title: lang.t('language'),
            onTap: () {
              Navigator.pop(context);
              _showLanguageDialog(context, lang);
            },
          ),
          _buildDrawerItem(
            context,
            icon: Icons.settings,
            title: lang.t('settings'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/settings');
            },
          ),
          _buildDrawerItem(
            context,
            icon: Icons.logout,
            title: lang.t('logout'),
            color: Colors.red,
            onTap: () async {
              final confirmed = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: Text(lang.t('logout')),
                  content: Text(lang.t('logout_confirm')),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: Text(lang.t('cancel')),
                    ),
                    ElevatedButton(
                      onPressed: () => Navigator.pop(context, true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                      ),
                      child: Text(lang.t('logout')),
                    ),
                  ],
                ),
              );

              if (confirmed == true) {
                await authService.signOut();
                if (context.mounted) {
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    '/login',
                    (route) => false,
                  );
                }
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerHeader(LanguageProvider lang) {
    return DrawerHeader(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primary,
            AppColors.primary,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          const CircleAvatar(
            radius: 30,
            backgroundColor: AppColors.background,
            child: Icon(Icons.admin_panel_settings,
                size: 35, color: AppColors.primary),
          ),
          const SizedBox(height: 10),
          Text(
            FirebaseAuth.instance.currentUser?.displayName ?? lang.t('admin'),
            style: const TextStyle(
              color: AppColors.cardBackground,
              fontSize: AppTypography.headlineSmall,
              fontWeight: AppTypography.bold,
            ),
          ),
          Text(
            FirebaseAuth.instance.currentUser?.email ?? '',
            style: const TextStyle(
              color: Colors.white70,
              fontSize: AppTypography.labelMedium,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? color,
  }) {
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(
        title,
        style: TextStyle(color: color),
      ),
      onTap: onTap,
    );
  }

  void _showLanguageDialog(BuildContext context, LanguageProvider lang) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(lang.t('select_language')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildLanguageTile(
              context,
              lang,
              '🇮🇩',
              'Bahasa Indonesia',
              'id',
            ),
            _buildLanguageTile(
              context,
              lang,
              '🇬🇧',
              'English',
              'en',
            ),
            _buildLanguageTile(
              context,
              lang,
              '🇨🇳',
              '中文',
              'zh',
            ),
            _buildLanguageTile(
              context,
              lang,
              '🇰🇷',
              '한국어',
              'ko',
            ),
            _buildLanguageTile(
              context,
              lang,
              '🇯🇵',
              '日本語',
              'ja',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLanguageTile(
    BuildContext context,
    LanguageProvider lang,
    String flag,
    String name,
    String code,
  ) {
    final isSelected = lang.locale.languageCode == code;

    return ListTile(
      leading: Text(flag, style: const TextStyle(fontSize: AppTypography.displaySmall)),
      title: Text(name),
      trailing: isSelected
          ? const Icon(Icons.check_circle,
              color: AppColors.primary)
          : null,
      selected: isSelected,
      selectedTileColor:
          AppColors.primary.withValues(alpha: 0.1),
      onTap: () async {
        // Map language codes to country codes
        final countryCode = {
              'id': 'ID',
              'en': 'US',
              'zh': 'CN',
              'ko': 'KR',
              'ja': 'JP',
            }[code] ??
            'US';

        await lang.changeLanguage(code, countryCode);
        if (context.mounted) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(lang.t('language_changed')),
              backgroundColor: AppColors.primary,
            ),
          );
        }
      },
    );
  }
}
