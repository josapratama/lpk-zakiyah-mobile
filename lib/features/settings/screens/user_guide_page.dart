import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

class UserGuidePage extends StatelessWidget {
  const UserGuidePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          'Panduan Pengguna',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: const Color.fromARGB(255, 130, 160, 130),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header Section
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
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
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Iconsax.book_1,
                      size: 48,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Selamat Datang!',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Panduan lengkap menggunakan aplikasi LPK ZKY Hasan',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.white70,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),

            // Guide Items
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _GuideSection(
                    title: 'Fitur Utama',
                    items: [
                      _GuideItem(
                        icon: Iconsax.home,
                        title: 'Beranda',
                        description:
                            'Halaman utama yang menampilkan ringkasan aktivitas, statistik kehadiran, dan berita terbaru.',
                      ),
                      _GuideItem(
                        icon: Iconsax.document,
                        title: 'Berita',
                        description:
                            'Lihat berita dan pengumuman terbaru dari lembaga. Berita yang di-pin akan muncul di bagian atas.',
                      ),
                      _GuideItem(
                        icon: Iconsax.calendar,
                        title: 'Jadwal',
                        description:
                            'Cek jadwal kelas dan kegiatan Anda. Anda dapat melihat jadwal harian, mingguan, dan bulanan.',
                      ),
                      _GuideItem(
                        icon: Iconsax.scan_barcode,
                        title: 'Absensi',
                        description:
                            'Lakukan absensi dengan scan QR code atau check-in manual. Pastikan Anda absen tepat waktu.',
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _GuideSection(
                    title: 'Fitur Akademik',
                    items: [
                      _GuideItem(
                        icon: Iconsax.task_square,
                        title: 'Cek Nilai',
                        description:
                            'Lihat nilai dan hasil evaluasi Anda untuk setiap mata pelajaran atau keterampilan.',
                      ),
                      _GuideItem(
                        icon: Iconsax.book,
                        title: 'Data Akademik',
                        description:
                            'Akses data akademik lengkap termasuk riwayat kelas, materi pembelajaran, dan progres belajar.',
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _GuideSection(
                    title: 'Profil & Pengaturan',
                    items: [
                      _GuideItem(
                        icon: Iconsax.user,
                        title: 'Profil Saya',
                        description:
                            'Lihat dan edit informasi profil Anda termasuk foto, nama, kontak, dan data pribadi lainnya.',
                      ),
                      _GuideItem(
                        icon: Iconsax.setting_2,
                        title: 'Pengaturan',
                        description:
                            'Atur preferensi aplikasi seperti bahasa, notifikasi, dan tema tampilan.',
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Tips Section
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.blue[50],
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Colors.blue[100]!,
                        width: 1,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Iconsax.lamp_on,
                              color: Colors.blue[700],
                              size: 24,
                            ),
                            const SizedBox(width: 12),
                            Text(
                              'Tips Penggunaan',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.blue[900],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _TipItem(
                          text:
                              'Pastikan Anda melakukan absensi setiap hari untuk mencatat kehadiran.',
                        ),
                        _TipItem(
                          text:
                              'Periksa berita secara berkala untuk mendapatkan informasi terbaru.',
                        ),
                        _TipItem(
                          text:
                              'Gunakan fitur jadwal untuk mengatur waktu belajar Anda.',
                        ),
                        _TipItem(
                          text:
                              'Hubungi admin jika mengalami kendala atau butuh bantuan.',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Help Section
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color.fromARGB(255, 130, 160, 130),
                          Color.fromARGB(255, 100, 140, 100),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        const Icon(
                          Iconsax.message_question,
                          size: 48,
                          color: Colors.white,
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Butuh Bantuan?',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Jika Anda mengalami kesulitan atau memiliki pertanyaan, silakan hubungi admin atau instruktur Anda.',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.white70,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Guide Section Widget
class _GuideSection extends StatelessWidget {
  final String title;
  final List<_GuideItem> items;

  const _GuideSection({
    required this.title,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color.fromARGB(255, 130, 160, 130),
              ),
            ),
          ),
          const Divider(height: 1),
          ...items,
        ],
      ),
    );
  }
}

// Guide Item Widget
class _GuideItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;

  const _GuideItem({
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color.fromARGB(255, 130, 160, 130)
                  .withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              size: 24,
              color: const Color.fromARGB(255, 130, 160, 130),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Tip Item Widget
class _TipItem extends StatelessWidget {
  final String text;

  const _TipItem({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.check_circle,
            size: 20,
            color: Colors.blue[700],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 14,
                color: Colors.blue[900],
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
