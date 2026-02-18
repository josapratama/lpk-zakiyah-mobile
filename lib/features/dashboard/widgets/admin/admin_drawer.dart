import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../../core/services/services_exports.dart';

class AdminDrawer extends StatelessWidget {
  final AuthService authService;

  const AdminDrawer({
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
            icon: Icons.people,
            title: 'User Management',
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/admin/users');
            },
          ),
          _buildDrawerItem(
            context,
            icon: Icons.class_,
            title: 'Class Management',
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/admin/classes');
            },
          ),
          _buildDrawerItem(
            context,
            icon: Icons.meeting_room,
            title: 'Room Management',
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/admin/rooms');
            },
          ),
          _buildDrawerItem(
            context,
            icon: Icons.repeat,
            title: 'Recurring Schedules',
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/admin/recurring-schedules');
            },
          ),
          _buildDrawerItem(
            context,
            icon: Icons.book,
            title: 'Material Management',
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/admin/materials');
            },
          ),
          _buildDrawerItem(
            context,
            icon: Icons.calendar_month,
            title: 'One-Time Events',
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/admin/schedules');
            },
          ),
          _buildDrawerItem(
            context,
            icon: Icons.newspaper,
            title: 'News Management',
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/admin/news');
            },
          ),
          _buildDrawerItem(
            context,
            icon: Icons.fact_check,
            title: 'Attendance Reports',
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/admin/attendance');
            },
          ),
          _buildDrawerItem(
            context,
            icon: Icons.qr_code,
            title: 'QR Code Generator',
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/admin-qr-generator');
            },
          ),
          const Divider(),
          _buildDrawerItem(
            context,
            icon: Icons.settings,
            title: 'Settings',
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/admin-settings');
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
          colors: [Colors.deepPurple, Colors.purpleAccent],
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
            child: Icon(Icons.admin_panel_settings,
                size: 35, color: Colors.deepPurple),
          ),
          const SizedBox(height: 10),
          Text(
            FirebaseAuth.instance.currentUser?.displayName ?? 'Admin',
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
