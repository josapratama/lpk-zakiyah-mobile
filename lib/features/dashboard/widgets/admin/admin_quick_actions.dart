import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/providers/language_provider.dart';
import 'package:lpkzkyh/core/constants/constants.dart';

class AdminQuickActions extends StatelessWidget {
  const AdminQuickActions({super.key});

  @override
  Widget build(BuildContext context) {
    final lang = Provider.of<LanguageProvider>(context);
    final primaryGreen = AppColors.primary;

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.4,
      children: [
        _ActionCard(
          title: lang.t('pending_registrations'),
          icon: Icons.person_add,
          color: Colors.orange,
          onTap: () => Navigator.pushNamed(context, '/admin/users'),
        ),
        _ActionCard(
          title: lang.t('class_management'),
          icon: Icons.class_,
          color: primaryGreen,
          onTap: () => Navigator.pushNamed(context, '/admin/classes'),
        ),
        _ActionCard(
          title: lang.t('room_management'),
          icon: Icons.meeting_room,
          color: Colors.teal,
          onTap: () => Navigator.pushNamed(context, '/admin/rooms'),
        ),
        _ActionCard(
          title: lang.t('recurring_schedules'),
          icon: Icons.repeat,
          color: primaryGreen,
          onTap: () =>
              Navigator.pushNamed(context, '/admin/recurring-schedules'),
        ),
        _ActionCard(
          title: lang.t('material_management'),
          icon: Icons.book,
          color: Colors.green,
          onTap: () => Navigator.pushNamed(context, '/admin/materials'),
        ),
        _ActionCard(
          title: lang.t('one_time_events'),
          icon: Icons.calendar_month,
          color: primaryGreen,
          onTap: () => Navigator.pushNamed(context, '/admin/schedules'),
        ),
        _ActionCard(
          title: lang.t('news_management'),
          icon: Icons.newspaper,
          color: Colors.cyan,
          onTap: () => Navigator.pushNamed(context, '/admin/news'),
        ),
        _ActionCard(
          title: lang.t('attendance_reports'),
          icon: Icons.fact_check,
          color: Colors.pink,
          onTap: () => Navigator.pushNamed(context, '/admin/attendance'),
        ),
        _ActionCard(
          title: lang.t('qr_code_settings'),
          icon: Icons.qr_code_2,
          color: Colors.blue,
          onTap: () => Navigator.pushNamed(context, '/admin/qr-settings'),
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
      borderRadius: AppSpacing.roundedMd,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: AppSpacing.roundedMd,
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
            SizedBox(height: AppSpacing.sm),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: AppTypography.labelMedium,
                fontWeight: AppTypography.semiBold,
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
