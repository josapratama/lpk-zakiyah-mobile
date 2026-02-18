import 'package:flutter/material.dart';

class LearningProgressPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Kemajuan Belajar'),
        backgroundColor: Colors.white,
        elevation: 1,
        foregroundColor: Colors.black,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blueGrey.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('MUJIB IKHSAN',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  SizedBox(height: 4),
                  RichText(
                    text: TextSpan(
                      style: TextStyle(color: Colors.black),
                      children: [
                        TextSpan(text: 'Sekarang kamu ada di '),
                        TextSpan(
                          text: 'semester 6',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        TextSpan(
                            text:
                                '\nKamu bisa lihat progress perkuliahanmu di bawah ini.'),
                      ],
                    ),
                  )
                ],
              ),
            ),
            SizedBox(height: 20),

            // Indeks Prestasi
            Text(
              'Indeks Prestasi',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            Text(
              'IP yang diperoleh di semester 5',
              style: TextStyle(color: Colors.blue),
            ),
            SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildCard('IPS', '2.75', '- 0,35'),
                _buildCard('IPK', '2.91', '- 0,04'),
                _buildCard('IPK Lulus', '2.91', '- 0,04'),
              ],
            ),
            SizedBox(height: 20),

            // SKS
            Text(
              'SKS',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            Text('SKS-mu sampai semester lalu',
                style: TextStyle(color: Colors.blue)),
            SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Total SKS telah ditempuh',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  SizedBox(height: 4),
                  Text('SKS Lulus Minimal 0 SKS',
                      style: TextStyle(color: Colors.blue, fontSize: 12)),
                  SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('SKS Lulus'),
                      Text('108'),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('SKS Tidak Lulus'),
                      Text('0'),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(height: 20),

            // Perbandingan Nilai
            Text(
              'Perbandingan Nilai',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            Text('Nilai yang kamu peroleh sampai sekarang',
                style: TextStyle(color: Colors.blue)),
            SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildBar('A', 10),
                _buildBar('B', 100),
                _buildBar('C', 20),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCard(String title, String value, String diff) {
    return Container(
      width: 100,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade200),
        borderRadius: BorderRadius.circular(10),
        boxShadow: [BoxShadow(color: Colors.grey.shade100, blurRadius: 5)],
      ),
      child: Column(
        children: [
          Text(title,
              style:
                  TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
          SizedBox(height: 8),
          Text(value,
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          Text(diff, style: TextStyle(color: Colors.red)),
        ],
      ),
    );
  }

  Widget _buildBar(String label, double height) {
    return Column(
      children: [
        Container(
          width: 30,
          height: height,
          decoration: BoxDecoration(
            color: Colors.blue.shade100,
            borderRadius: BorderRadius.circular(6),
          ),
        ),
        SizedBox(height: 8),
        Text(label),
      ],
    );
  }
}
