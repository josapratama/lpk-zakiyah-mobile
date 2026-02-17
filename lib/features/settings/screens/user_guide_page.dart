import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart'; // Untuk menyimpan pilihan akun

class UserGuidePage extends StatelessWidget {
  // Fungsi untuk memunculkan slide pilih akun
  void _showAccountSelectionSheet(BuildContext context) async {
    // Mendapatkan SharedPreferences untuk menyimpan pilihan akun
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? currentAccount = prefs.getString('currentAccount') ?? 'Akun 1'; // Akun default jika belum ada

    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(16.0),
          height: 250, // Sesuaikan tinggi sheet sesuai kebutuhan
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Pilih Akun',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 20),
              ListTile(
                leading: Icon(Icons.account_circle),
                title: Text('Akun 1'),
                onTap: () async {
                  // Simpan pilihan akun ke SharedPreferences
                  await prefs.setString('currentAccount', 'Akun 1');
                  Navigator.pop(context); // Menutup slide setelah pilihan
                  _showSnackBar(context, 'Akun 1 dipilih');
                },
                selected: currentAccount == 'Akun 1', // Menandai akun yang sedang dipilih
              ),
              ListTile(
                leading: Icon(Icons.account_circle),
                title: Text('Akun 2'),
                onTap: () async {
                  // Simpan pilihan akun ke SharedPreferences
                  await prefs.setString('currentAccount', 'Akun 2');
                  Navigator.pop(context); // Menutup slide setelah pilihan
                  _showSnackBar(context, 'Akun 2 dipilih');
                },
                selected: currentAccount == 'Akun 2', // Menandai akun yang sedang dipilih
              ),
              ListTile(
                leading: Icon(Icons.account_circle),
                title: Text('Akun 3'),
                onTap: () async {
                  // Simpan pilihan akun ke SharedPreferences
                  await prefs.setString('currentAccount', 'Akun 3');
                  Navigator.pop(context); // Menutup slide setelah pilihan
                  _showSnackBar(context, 'Akun 3 dipilih');
                },
                selected: currentAccount == 'Akun 3', // Menandai akun yang sedang dipilih
              ),
            ],
          ),
        );
      },
    );
  }

  // Fungsi untuk menampilkan snack bar sebagai feedback
  void _showSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('User Guide'),
        backgroundColor: const Color.fromARGB(255, 130, 160, 130),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Panduan Pengguna',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 20),
              Text(
                'Selamat datang di aplikasi absensi. Berikut adalah panduan untuk menggunakan aplikasi:',
                style: TextStyle(fontSize: 18),
              ),
              SizedBox(height: 10),
              Text(
                '1. Beranda: Menampilkan halaman utama dengan informasi ringkas.',
                style: TextStyle(fontSize: 16),
              ),
              Text(
                '2. Berita: Menampilkan berita terbaru yang terkait dengan aplikasi.',
                style: TextStyle(fontSize: 16),
              ),
              Text(
                '3. Absensi Siswa: Fitur untuk mencatat absensi siswa.',
                style: TextStyle(fontSize: 16),
              ),
              Text(
                '4. Absensi Karyawan: Fitur untuk mencatat absensi karyawan.',
                style: TextStyle(fontSize: 16),
              ),
              // Tambahkan penjelasan lain sesuai dengan aplikasi Anda
              SizedBox(height: 30),
              // Tombol untuk menampilkan slide pilih akun
              ElevatedButton(
                onPressed: () => _showAccountSelectionSheet(context),
                child: Text('Pilih Akun'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
