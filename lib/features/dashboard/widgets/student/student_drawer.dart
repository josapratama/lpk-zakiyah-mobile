import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart';
import '../../../../core/services/services_exports.dart';
import '../../../../core/providers/language_provider.dart';
import '../../../settings/screens/user_guide_page.dart';
import '../../../settings/screens/about_app_page.dart';
import 'package:lpkzkyh/core/constants/constants.dart';

class StudentDrawer extends StatelessWidget {
  final AuthService authService;
  final VoidCallback onLogout;

  const StudentDrawer({
    super.key,
    required this.authService,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    final lang = Provider.of<LanguageProvider>(context);
    final user = authService.currentUser;

    return Drawer(
      child: Container(
        color: AppColors.cardBackground,
        child: Column(
          children: [
            // User Profile Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 50, 20, 20),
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // User Avatar
                  CircleAvatar(
                    radius: 35,
                    backgroundColor: AppColors.background,
                    backgroundImage: user?.photoURL != null
                        ? NetworkImage(user!.photoURL!)
                        : null,
                    child: user?.photoURL == null
                        ? Text(
                            user?.displayName?.substring(0, 1).toUpperCase() ??
                                user?.email?.substring(0, 1).toUpperCase() ??
                                'U',
                            style: const TextStyle(
                              fontSize: AppTypography.displayLarge,
                              fontWeight: AppTypography.bold,
                              color: AppColors.primary,
                            ),
                          )
                        : null,
                  ),
                  const SizedBox(height: 15),
                  // User Name
                  Text(
                    user?.displayName ?? user?.email ?? 'User',
                    style: const TextStyle(
                      color: AppColors.cardBackground,
                      fontSize: AppTypography.headlineMedium,
                      fontWeight: AppTypography.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  // User Email
                  if (user?.email != null)
                    Text(
                      user!.email!,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: AppTypography.titleSmall,
                      ),
                    ),
                ],
              ),
            ),

            // Menu Items
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 10),
                children: [
                  _DrawerItem(
                    icon: Iconsax.home,
                    title: lang.t('home'),
                    onTap: () => Navigator.pop(context),
                  ),
                  _DrawerItem(
                    icon: Iconsax.user,
                    title: lang.t('my_profile'),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushNamed(context, '/profile');
                    },
                  ),
                  const Divider(height: 1, thickness: 1),
                  _DrawerItem(
                    icon: Iconsax.book_1,
                    title: lang.t('user_guide'),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const UserGuidePage()),
                      );
                    },
                  ),
                  _DrawerItem(
                    icon: Iconsax.info_circle,
                    title: lang.t('about_app'),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => AboutAppPage()),
                      );
                    },
                  ),
                  _DrawerItem(
                    icon: Iconsax.medal_star,
                    title: lang.t('accreditation'),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushNamed(context, '/accreditation');
                    },
                  ),
                  const Divider(height: 1, thickness: 1),
                  _DrawerItem(
                    icon: Iconsax.setting_2,
                    title: lang.t('settings'),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushNamed(context, '/settings');
                    },
                  ),
                ],
              ),
            ),

            // Logout Button
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(color: AppColors.divider!, width: 1),
                ),
              ),
              child: ListTile(
                leading: const Icon(
                  Iconsax.logout,
                  color: Colors.red,
                  size: AppSpacing.iconMd,
                ),
                title: Text(
                  lang.t('logout'),
                  style: const TextStyle(
                    color: Colors.red,
                    fontWeight: AppTypography.semiBold,
                    fontSize: AppTypography.titleLarge,
                  ),
                ),
                onTap: () {
                  Navigator.pop(context);
                  onLogout();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const _DrawerItem({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(
        icon,
        color: AppColors.primary,
        size: AppSpacing.iconMd,
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: AppTypography.titleMedium,
          fontWeight: AppTypography.medium,
        ),
      ),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
    );
  }
}
