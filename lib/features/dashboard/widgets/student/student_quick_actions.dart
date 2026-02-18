import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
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
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Akses Cepat',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 4,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            children: [
              _QuickActionItem(
                icon: Iconsax.scan_barcode,
                label: 'Scan QR',
                color: Colors.green,
                onTap: () => Navigator.pushNamed(context, '/user/qr-scanner'),
              ),
              _QuickActionItem(
                icon: Iconsax.note_text,
                label: 'Izin/Sakit',
                color: Colors.orange,
                onTap: () =>
                    Navigator.pushNamed(context, '/user/absence-request'),
              ),
              _QuickActionItem(
                icon: Iconsax.calendar,
                label: 'Jadwal',
                color: Colors.blue,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => SchedulePage()),
                ),
              ),
              _QuickActionItem(
                icon: Iconsax.task_square,
                label: 'Nilai',
                color: Colors.purple,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) =>
                          const CekNilaiPage.CheckGradesPage()),
                ),
              ),
              _QuickActionItem(
                icon: Iconsax.book,
                label: 'Akademik',
                color: Colors.red,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) =>
                          const DataAkademikPage.AcademicDataPage()),
                ),
              ),
              _QuickActionItem(
                icon: Iconsax.message,
                label: 'Konsultasi',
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
                label: 'Tugas',
                color: Colors.indigo,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => FinalProjectPage()),
                ),
              ),
              _QuickActionItem(
                icon: Iconsax.chart,
                label: 'Progress',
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
          borderRadius: BorderRadius.circular(16),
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
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
