import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import '../../../../core/services/services_exports.dart';
import '../../../../core/providers/language_provider.dart';
import 'package:lpkzkyh/core/constants/constants.dart';

class InstructorDrawer extends StatelessWidget {
  final AuthService authService;

  const InstructorDrawer({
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
            title: lang.t('my_classes'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/instructor/classes');
            },
          ),
          _buildDrawerItem(
            context,
            icon: Icons.people,
            title: lang.t('my_students'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/instructor/students');
            },
          ),
          _buildDrawerItem(
            context,
            icon: Icons.calendar_month,
            title: lang.t('my_schedule'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/instructor/schedule');
            },
          ),
          _buildDrawerItem(
            context,
            icon: Icons.fact_check,
            title: lang.t('attendance'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/instructor/attendance');
            },
          ),
          _buildDrawerItem(
            context,
            icon: Icons.book,
            title: lang.t('materials'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/instructor/materials');
            },
          ),
          _buildDrawerItem(
            context,
            icon: Icons.message,
            title: lang.t('chat'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/instructor/messages');
            },
          ),
          const Divider(),
          _buildDrawerItem(
            context,
            icon: Icons.person,
            title: lang.t('profile'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/profile');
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
              await authService.signOut();
              if (context.mounted) {
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  '/login',
                  (route) => false,
                );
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
            AppColors.primaryDark,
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
            child: Icon(
              Icons.school,
              size: 35,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            FirebaseAuth.instance.currentUser?.displayName ??
                lang.t('instructor_panel'),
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
}
