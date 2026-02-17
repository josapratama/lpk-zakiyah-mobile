import 'package:flutter/material.dart';

class AboutAppPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Tentang Aplikasi'),
        backgroundColor: const Color.fromARGB(255, 130, 160, 130),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              const Color.fromARGB(255, 255, 255, 255).withOpacity(0.8),
              const Color.fromARGB(255, 255, 255, 255)
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Bagian Header: Deskripsi Aplikasi
                Center(
                  child: Icon(
                    Icons.info_outline,
                    size: 100,
                    color: const Color.fromARGB(255, 130, 160, 130),
                  ),
                ),
                SizedBox(height: 20),
                Text(
                  'Tentang Aplikasi',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.normal,
                    color: Colors.black,
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  'Aplikasi ini dirancang untuk membantu pengelolaan absensi, komunikasi antar pengguna, dan memberikan informasi penting terkait aktivitas harian.',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.normal,
                    color: Colors.black,
                  ),
                ),
                SizedBox(height: 20),

                // Fitur Utama
                Text(
                  'Fitur Utama:',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                SizedBox(height: 10),
                _buildFeatureItem('Absensi Siswa',
                    'Fitur untuk mengelola absensi siswa secara digital.'),
                _buildFeatureItem('Absensi Karyawan',
                    'Fitur untuk mencatat absensi karyawan di tempat kerja.'),
                _buildFeatureItem(
                    'Messenger', 'Fitur komunikasi antar pengguna aplikasi.'),
                _buildFeatureItem('Pencarian',
                    'Pencarian cepat untuk menemukan berbagai informasi.'),
                _buildFeatureItem(
                    'History', 'Melihat riwayat kegiatan dan absensi.'),
                // Fitur terbaru
                _buildFeatureItem('Notifikasi Real-time',
                    'Fitur untuk memberikan notifikasi langsung kepada pengguna tentang update terbaru.'),

                _buildFeatureItem('Pengingat Tugas',
                    'Fitur untuk mengingatkan pengguna mengenai tugas atau deadline penting.'),
                SizedBox(height: 20),

                // Informasi Versi
                Text(
                  'Versi Aplikasi:',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  'Version 1.1.0',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.normal,
                    color: Colors.black,
                  ),
                ),
                SizedBox(height: 20),

                // Kontak Pengembang
                Text(
                  'Hubungi Pengembang:',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: const Color.fromARGB(255, 0, 0, 0),
                  ),
                ),
                SizedBox(height: 10),
                _buildContactInfo('Email', 'Lkp Zakiyah@gmail.com'),
                _buildContactInfo('Website', 'www.LKP ZAKIYAH.com'),
                SizedBox(height: 20),

                // Disclaimer
                Text(
                  'Disclaimer:',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  'Aplikasi ini dibuat untuk mempermudah pengelolaan absensi, namun kami tidak bertanggung jawab atas kesalahan data atau penggunaan aplikasi.',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.normal,
                    color: Colors.black,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureItem(String title, String description) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5.0),
      child: Card(
        color: Colors.white.withOpacity(0.8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        elevation: 5,
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            children: [
              Icon(Icons.check, color: Colors.green),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  '$title: $description',
                  style: TextStyle(fontSize: 16, color: Colors.black),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContactInfo(String label, String info) {
    return GestureDetector(
      onTap: () {
        // Add logic for interaction, like opening email or website
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 5.0),
        child: Text(
          '$label: $info',
          style: TextStyle(
            fontSize: 16,
            color: Colors.grey,
            decoration: TextDecoration.underline,
          ),
        ),
      ),
    );
  }
}
