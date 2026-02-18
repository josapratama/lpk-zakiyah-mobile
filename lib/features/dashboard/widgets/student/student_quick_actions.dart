import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import '../../../absensi/screens/presensi_qr_code_page.dart';
import '../../../akademik/screens/jadwal_page.dart';
import '../../../akademik/screens/cek_nilai_page.dart';
import '../../../akademik/screens/data_akademik_page.dart';
import '../../../chat/screens/konsultasi_instruktur_page.dart';
import '../../../akademik/screens/tugas_akhir_page.dart';
import '../../../akademik/screens/kemajuan_belajar_page.dart';
import '../../../settings/screens/akreditasi_page.dart';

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
                label: 'Presensi',
                color: Colors.green,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => PresensiQRCodePage(),
                  ),
                ),
              ),
              _QuickActionItem(
                icon: Iconsax.calendar,
                label: 'Jadwal',
                color: Colors.blue,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => JadwalPage()),
                ),
              ),
              _QuickActionItem(
                icon: Iconsax.task_square,
                label: 'Nilai',
                color: Colors.purple,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const CekNilaiPage()),
                ),
              ),
              _QuickActionItem(
                icon: Iconsax.book,
                label: 'Akademik',
                color: Colors.orange,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const DataAkademikPage()),
                ),
              ),
              _QuickActionItem(
                icon: Iconsax.message,
                label: 'Konsultasi',
                color: Colors.teal,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => KonsultasiInstrukturPage(),
                  ),
                ),
              ),
              _QuickActionItem(
                icon: Iconsax.document_text,
                label: 'Tugas',
                color: Colors.red,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => TugasAkhirPage()),
                ),
              ),
              _QuickActionItem(
                icon: Iconsax.chart,
                label: 'Progress',
                color: Colors.indigo,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => KemajuanBelajarPage(),
                  ),
                ),
              ),
              _QuickActionItem(
                icon: Iconsax.medal_star,
                label: 'Akreditasi',
                color: Colors.amber,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const AkreditasiPage()),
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
