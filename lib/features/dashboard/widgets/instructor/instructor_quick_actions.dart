import 'package:flutter/material.dart';

class InstructorQuickActions extends StatelessWidget {
  const InstructorQuickActions({super.key});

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
          title: 'My Classes',
          icon: Icons.class_,
          color: Colors.teal,
          onTap: () => Navigator.pushNamed(context, '/instructor/classes'),
        ),
        _ActionCard(
          title: 'QR Codes',
          icon: Icons.qr_code,
          color: Colors.blue,
          onTap: () => Navigator.pushNamed(context, '/instructor/qr-codes'),
        ),
        _ActionCard(
          title: 'Absence Approval',
          icon: Icons.approval,
          color: Colors.orange,
          onTap: () =>
              Navigator.pushNamed(context, '/instructor/absence-approval'),
        ),
        _ActionCard(
          title: 'Attendance',
          icon: Icons.fact_check,
          color: Colors.green,
          onTap: () => Navigator.pushNamed(context, '/instructor/attendance'),
        ),
        _ActionCard(
          title: 'Materials',
          icon: Icons.book,
          color: Colors.purple,
          onTap: () => Navigator.pushNamed(context, '/instructor/materials'),
        ),
        _ActionCard(
          title: 'Messages',
          icon: Icons.message,
          color: Colors.pink,
          onTap: () => Navigator.pushNamed(context, '/instructor/messages'),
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
              color: Colors.grey.withValues(alpha: 0.1),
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
                color: color.withValues(alpha: 0.1),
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
