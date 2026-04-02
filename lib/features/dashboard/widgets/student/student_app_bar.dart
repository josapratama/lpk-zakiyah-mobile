import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart';
import '../../../../core/providers/language_provider.dart';
// import '../../../news/screens/create_news_page.dart'; // TODO: Create news pages
import '../../../settings/screens/notification_sound_page.dart';
import '../../../settings/screens/language_selector_page.dart';
import '../../../settings/screens/setting_page.dart';
import 'package:lpkzkyh/core/constants/constants.dart';

class StudentAppBar extends StatelessWidget implements PreferredSizeWidget {
  const StudentAppBar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  void _onMenuItemSelected(BuildContext context, String value) {
    switch (value) {
      case 'create_news':
        // TODO: Navigate to create news page
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Fitur dalam pengembangan')),
        );
        break;
      case 'notifications':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => NotificationSoundPage()),
        );
        break;
      case 'language':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const LanguageSelectorPage()),
        );
        break;
      case 'settings':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const SettingPage()),
        );
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppBar(
      iconTheme: const IconThemeData(color: Colors.white70),
      title: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'LKP ZAKIYAH',
            style: TextStyle(color: Colors.white70),
          ),
          SizedBox(height: AppSpacing.xs),
          Text(
            'Program Profesional Computer And English Course',
            style: TextStyle(
              color: Colors.white70,
              fontSize: AppTypography.labelMedium,
            ),
          ),
        ],
      ),
      backgroundColor: const Color.fromARGB(255, 155, 197, 149),
      actions: [
        IconButton(
          iconSize: 20,
          icon: const Icon(
            Iconsax.notification,
            color: Color.fromARGB(255, 230, 228, 228),
          ),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => NotificationSoundPage()),
            );
          },
        ),
        PopupMenuButton<String>(
          icon: const Icon(
            Icons.more_vert,
            color: Color.fromARGB(255, 230, 228, 228),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: AppSpacing.roundedMd,
          ),
          onSelected: (value) => _onMenuItemSelected(context, value),
          itemBuilder: (BuildContext context) {
            final lang = Provider.of<LanguageProvider>(context, listen: false);
            return [
              const PopupMenuItem<String>(
                value: 'create_news',
                child: Row(
                  children: [
                    Icon(Iconsax.add_square,
                        color: AppColors.primary, size: 20),
                    SizedBox(width: AppSpacing.md),
                    Text('Buat Berita'),
                  ],
                ),
              ),
              const PopupMenuDivider(),
              const PopupMenuItem<String>(
                value: 'notifications',
                child: Row(
                  children: [
                    Icon(Iconsax.notification, color: Colors.orange, size: 20),
                    SizedBox(width: AppSpacing.md),
                    Text('Notifikasi'),
                  ],
                ),
              ),
              const PopupMenuDivider(),
              PopupMenuItem<String>(
                value: 'language',
                child: Row(
                  children: [
                    const Icon(Iconsax.language_square,
                        color: Colors.blue, size: 20),
                    SizedBox(width: AppSpacing.md),
                    Text(lang.t('language')),
                  ],
                ),
              ),
              const PopupMenuDivider(),
              PopupMenuItem<String>(
                value: 'settings',
                child: Row(
                  children: [
                    const Icon(Iconsax.setting_2, color: Colors.grey, size: 20),
                    SizedBox(width: AppSpacing.md),
                    Text(lang.t('settings')),
                  ],
                ),
              ),
            ];
          },
        ),
      ],
      flexibleSpace: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.primary,
              AppColors.primary,
            ],
          ),
        ),
      ),
    );
  }
}
