import 'package:flutter/material.dart';

class AbsenDetailPage extends StatelessWidget {
  final String kehadiran;

  AbsenDetailPage({required this.kehadiran});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('$kehadiran'),
        backgroundColor: const Color.fromARGB(255, 130, 160, 130),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            // Camera
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(8),
              ),
              padding: EdgeInsets.all(8),
              margin: EdgeInsets.only(bottom: 20),
              child: Column(
                children: [
                  Icon(Icons.camera_alt, size: 50, color: Colors.grey),
                  SizedBox(height: 10),
                  Text('Scan Kamera untuk ID'),
                ],
              ),
            ),

            // ID Card
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(8),
              ),
              padding: EdgeInsets.all(8),
              margin: EdgeInsets.only(bottom: 20),
              child: Column(
                children: [
                  Icon(Icons.card_travel_sharp, size: 50, color: Colors.grey),
                  SizedBox(height: 10),
                  Text('Scan ID Card'),
                ],
              ),
            ),

            // Name
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(8),
              ),
              padding: EdgeInsets.all(8),
              margin: EdgeInsets.only(bottom: 20),
              child: Column(
                children: [
                  Icon(Icons.person_add_alt_outlined, size: 50, color: Colors.grey),
                  SizedBox(height: 10),
                  Text('Masukkan Nama'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
