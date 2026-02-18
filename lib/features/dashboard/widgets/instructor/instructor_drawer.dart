import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../../core/services/services_exports.dart';

class InstructorDrawer extends StatelessWidget {
  final AuthService authService;

  const InstructorDrawer({
    super.key,
    required this.authService,
  });

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          _buildDrawerHeader(),
          _buildDrawerItem(
            context,
            icon: Icons.dashboard,
            title: 'Dashboard',
            onTap: () => Navigator.pop(context),
          ),
          _buildDrawerItem(
            context,
            icon: Icons.class_,
            title: 'My Classes',
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/instructor/classes');
            },
          ),
          _buildDrawerItem(
            context,
            icon: Icons.people,
            title: 'My Students',
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/instructor/students');
            },
          ),
          _buildDrawerItem(
            context,
            icon: Icons.calendar_month,
            title: 'My Schedule',
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/instructor/schedule');
            },
          ),
          _buildDrawerItem(
            context,
            icon: Icons.fact_check,
            title: 'Attendance',
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/instructor/attendance');
            },
          ),
          _buildDrawerItem(
            context,
            icon: Icons.book,
            title: 'Materials',
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/instructor/materials');
            },
          ),
          _buildDrawerItem(
            context,
            icon: Icons.message,
            title: 'Messages',
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/instructor/messages');
            },
          ),
          const Divider(),
          _buildDrawerItem(
            context,
            icon: Icons.person,
            title: 'Profile',
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/profile');
            },
          ),
          _buildDrawerItem(
            context,
            icon: Icons.settings,
            title: 'Settings',
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/settings');
            },
          ),
          _buildDrawerItem(
            context,
            icon: Icons.logout,
            title: 'Logout',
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

  Widget _buildDrawerHeader() {
    return DrawerHeader(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color.fromARGB(255, 130, 160, 130),
            Color.fromARGB(255, 100, 140, 100),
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
            backgroundColor: Colors.white,
            child: Icon(
              Icons.school,
              size: 35,
              color: Color.fromARGB(255, 130, 160, 130),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            FirebaseAuth.instance.currentUser?.displayName ?? 'Instructor',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            FirebaseAuth.instance.currentUser?.email ?? '',
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 12,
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
