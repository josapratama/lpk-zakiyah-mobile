// ignore_for_file: unused_local_variable

import 'package:flutter/material.dart';
import '../../qr_scanner/screens/camera_page.dart';

class AbsenMasukPage extends StatelessWidget {
  final VoidCallback onAbsenMasuk;

  AbsenMasukPage({required this.onAbsenMasuk});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Absen Masuk'),
        backgroundColor: const Color.fromARGB(255, 130, 160, 130),
      ),
      body: Center(
        child: ElevatedButton(
          onPressed: () async {
            // Buka halaman kamera
            final result = await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => CameraPage(
                  onPictureTaken: (imagePath) {
                    // Simpan path gambar atau lakukan sesuatu dengan gambar
                    print('Foto diambil: $imagePath');
                    // Panggil callback onAbsenMasuk setelah mengambil foto
                    onAbsenMasuk();
                  },
                ),
              ),
            );
          },
          child: Text('Absen Masuk'),
        ),
      ),
    );
  }
}
