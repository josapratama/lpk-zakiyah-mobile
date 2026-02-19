import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart';
import '../../../../core/providers/language_provider.dart';
import '../../../academic/screens/schedule_page.dart';
import '../../../academic/screens/check_grades_page.dart';
import '../../../academic/screens/academic_data_page.dart';
import '../../../chat/screens/instructor_consultation_page.dart';
import '../../../academic/screens/final_project_page.dart';
import '../../../academic/screens/learning_progress_page.dart';

class StudentQuickActions extends StatelessWidget {
  const StudentQuickActions({super.key});

  @override
  Widget build(BuildContext context) {
    final lang = Provider.of<LanguageProvider>(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            lang.t('quick_actions'),
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 200, // Fixed height to prevent overflow
            child: GridView.count(
              crossAxisCount: 4,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 0.85, // Adjust ratio to fit content
              children: [
                _QuickActionItem(
                  icon: Iconsax.scan_barcode,
                  label: lang.t('scan_qr'),
                  color: Colors.green,
                  onTap: () => Navigator.pushNamed(context, '/user/qr-scanner'),
                ),
                _QuickActionItem(
                  icon: Iconsax.note_text,
                  label: lang.t('absence_request'),
                  color: Colors.orange,
                  onTap: () =>
                      Navigator.pushNamed(context, '/user/absence-request'),
                ),
                _QuickActionItem(
                  icon: Iconsax.calendar,
                  label: lang.t('schedule'),
                  color: Colors.blue,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => SchedulePage()),
                  ),
                ),
                _QuickActionItem(
                  icon: Iconsax.task_square,
                  label: lang.t('grades'),
                  color: Colors.purple,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const CheckGradesPage()),
                  ),
                ),
                _QuickActionItem(
                  icon: Iconsax.book,
                  label: lang.t('academic_data'),
                  color: Colors.red,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const AcademicDataPage()),
                  ),
                ),
                _QuickActionItem(
                  icon: Iconsax.message,
                  label: lang.t('consultation'),
                  color: Colors.teal,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => InstructorConsultationPage(),
                    ),
                  ),
                ),
                _QuickActionItem(
                  icon: Iconsax.document_text,
                  label: lang.t('assignments'),
                  color: Colors.indigo,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => FinalProjectPage()),
                  ),
                ),
                _QuickActionItem(
                  icon: Iconsax.chart,
                  label: lang.t('progress'),
                  color: Colors.amber,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => LearningProgressPage(),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

class _QuickActionItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionItem({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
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
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                  height: 1.1,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
