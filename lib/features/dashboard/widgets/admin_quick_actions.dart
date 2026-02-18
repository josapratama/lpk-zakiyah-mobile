import 'package:flutter/material.dart';

class AdminQuickActions extends StatelessWidget {
  const AdminQuickActions({super.key});

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.4,
      children: [
        _ActionCard(
          title: 'Pending Registrations',
          icon: Icons.person_add,
          color: Colors.orange,
          onTap: () => Navigator.pushNamed(context, '/admin/users'),
        ),
        _ActionCard(
          title: 'Generate QR Code',
          icon: Icons.qr_code,
          color: Colors.blue,
          onTap: () => Navigator.pushNamed(context, '/admin-qr-generator'),
        ),
        _ActionCard(
          title: 'Manage Classes',
          icon: Icons.class_,
          color: Colors.deepPurple,
          onTap: () => Navigator.pushNamed(context, '/admin/classes'),
        ),
        _ActionCard(
          title: 'Manage Rooms',
          icon: Icons.meeting_room,
          color: Colors.teal,
          onTap: () => Navigator.pushNamed(context, '/admin/rooms'),
        ),
        _ActionCard(
          title: 'Recurring Schedules',
          icon: Icons.repeat,
          color: Colors.indigo,
          onTap: () =>
              Navigator.pushNamed(context, '/admin/recurring-schedules'),
        ),
        _ActionCard(
          title: 'Manage Materials',
          icon: Icons.book,
          color: Colors.green,
          onTap: () => Navigator.pushNamed(context, '/admin/materials'),
        ),
        _ActionCard(
          title: 'One-Time Events',
          icon: Icons.calendar_month,
          color: Colors.purple,
          onTap: () => Navigator.pushNamed(context, '/admin/schedules'),
        ),
        _ActionCard(
          title: 'News Management',
          icon: Icons.newspaper,
          color: Colors.cyan,
          onTap: () => Navigator.pushNamed(context, '/admin/news'),
        ),
        _ActionCard(
          title: 'View Attendance',
          icon: Icons.fact_check,
          color: Colors.pink,
          onTap: () => Navigator.pushNamed(context, '/admin/attendance'),
        ),
      ],
    );
  }
}

class _ActionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ActionCard({
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              spreadRadius: 1,
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
