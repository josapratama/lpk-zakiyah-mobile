import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart';
import '../../../../core/services/services_exports.dart';
import '../../../../core/providers/language_provider.dart';
import '../../../profile/screens/akun_page.dart';
import '../../../profile/screens/kelola_akun_page.dart';
import '../../../berita/screens/news_feed_page.dart';
import '../../../berita/screens/create_news_page.dart';
import '../../../akademik/screens/jadwal_page.dart';
import '../../../akademik/screens/cek_nilai_page.dart';
import '../../../akademik/screens/data_akademik_page.dart';
import '../../../settings/screens/user_guide_page.dart';
import '../../../settings/screens/about_app_page.dart';
import '../../../settings/screens/akreditasi_page.dart';
import '../../../settings/screens/setting_page.dart';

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
        color: Colors.white,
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
                    Color.fromARGB(255, 130, 160, 130),
                    Color.fromARGB(255, 100, 140, 100),
                  ],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // User Avatar
                  CircleAvatar(
                    radius: 35,
                    backgroundColor: Colors.white,
                    backgroundImage: user?.photoURL != null
                        ? NetworkImage(user!.photoURL!)
                        : null,
                    child: user?.photoURL == null
                        ? Text(
                            user?.displayName?.substring(0, 1).toUpperCase() ??
                                user?.email?.substring(0, 1).toUpperCase() ??
                                'U',
                            style: const TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: Color.fromARGB(255, 130, 160, 130),
                            ),
                          )
                        : null,
                  ),
                  const SizedBox(height: 15),
                  // User Name
                  Text(
                    user?.displayName ?? user?.email ?? 'User',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  // User Email
                  if (user?.email != null)
                    Text(
                      user!.email!,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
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
                    title: 'Beranda',
                    onTap: () => Navigator.pop(context),
                  ),
                  _DrawerItem(
                    icon: Iconsax.user,
                    title: 'Profil Saya',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => AkunPage()),
                      );
                    },
                  ),
                  _DrawerItem(
                    icon: Iconsax.edit,
                    title: 'Kelola Akun',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => KelolaAkunPage()),
                      );
                    },
                  ),
                  const Divider(height: 1, thickness: 1),
                  _DrawerItem(
                    icon: Iconsax.document,
                    title: 'Berita',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const NewsFeedPage()),
                      );
                    },
                  ),
                  _DrawerItem(
                    icon: Iconsax.add_square,
                    title: 'Buat Berita',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const CreateNewsPage()),
                      );
                    },
                  ),
                  const Divider(height: 1, thickness: 1),
                  _DrawerItem(
                    icon: Iconsax.calendar,
                    title: 'Jadwal',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => JadwalPage()),
                      );
                    },
                  ),
                  _DrawerItem(
                    icon: Iconsax.task_square,
                    title: 'Cek Nilai',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const CekNilaiPage()),
                      );
                    },
                  ),
                  _DrawerItem(
                    icon: Iconsax.book,
                    title: 'Data Akademik',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const DataAkademikPage()),
                      );
                    },
                  ),
                  const Divider(height: 1, thickness: 1),
                  _DrawerItem(
                    icon: Iconsax.book_1,
                    title: 'Panduan Pengguna',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => UserGuidePage()),
                      );
                    },
                  ),
                  _DrawerItem(
                    icon: Iconsax.info_circle,
                    title: 'Tentang Aplikasi',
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
                    title: 'Akreditasi',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const AkreditasiPage()),
                      );
                    },
                  ),
                  const Divider(height: 1, thickness: 1),
                  _DrawerItem(
                    icon: Iconsax.crown,
                    title: 'Admin Panel',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushNamed(context, '/admin-settings');
                    },
                  ),
                  _DrawerItem(
                    icon: Iconsax.setting_2,
                    title: lang.t('settings'),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const SettingPage()),
                      );
                    },
                  ),
                ],
              ),
            ),

            // Logout Button
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(color: Colors.grey[300]!, width: 1),
                ),
              ),
              child: ListTile(
                leading: const Icon(
                  Iconsax.logout,
                  color: Colors.red,
                  size: 24,
                ),
                title: Text(
                  lang.t('logout'),
                  style: const TextStyle(
                    color: Colors.red,
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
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
        color: const Color.fromARGB(255, 130, 160, 130),
        size: 24,
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w500,
        ),
      ),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
    );
  }
}
