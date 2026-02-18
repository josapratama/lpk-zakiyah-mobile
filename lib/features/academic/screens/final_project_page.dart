import 'package:flutter/material.dart';

class FinalProjectPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('UAS'),
        backgroundColor: const Color.fromARGB(255, 130, 160, 130),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment:
              MainAxisAlignment.center, // Menjaga elemen di tengah
          children: [
            Opacity(
              opacity: 0.5, // Mengatur opasitas gambar
              child: Image.asset(
                'assets/ts.png', // Ganti Icon menjadi Asset Image
                width: 200, // Lebar gambar
                height: 300, // Tinggi gambar
                fit: BoxFit.contain, // Menyesuaikan gambar dalam area
              ),
            ),
            SizedBox(height: 20),
            SizedBox(height: 10),
            Text(
              'Ups, Kamu belum menyelesaikan Tugas akhir.',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.normal,
                color: const Color.fromARGB(255, 86, 88, 92),
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
