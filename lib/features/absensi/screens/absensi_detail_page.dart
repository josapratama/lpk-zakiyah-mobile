import 'package:flutter/material.dart';

class AbsensiDetailPage extends StatelessWidget {
  final Map<String, String> absensi;

  const AbsensiDetailPage({Key? key, required this.absensi}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Absensi'),
        backgroundColor: const Color.fromARGB(255, 130, 160, 130),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Nama with icon and border
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(5),
              ),
              child: Row(
                children: [
                  const Icon(Icons.person_add_alt_outlined, color: Colors.grey),
                  const SizedBox(width: 8),
                  Expanded(
                      child: Text('Nama: ${absensi['Nama']}',
                          style: const TextStyle(fontSize: 18))),
                ],
              ),
            ),
            const SizedBox(height: 8),
            // Id Card with icon and border
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(5),
              ),
              child: Row(
                children: [
                  const Icon(Icons.card_travel_sharp, color: Colors.grey),
                  const SizedBox(width: 8),
                  Expanded(
                      child: Text('Id Card: ${absensi['Id Card']}',
                          style: const TextStyle(fontSize: 18))),
                ],
              ),
            ),
            const SizedBox(height: 8),
            // Email with icon and border
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(5),
              ),
              child: Row(
                children: [
                  const Icon(Icons.attach_email_outlined, color: Colors.grey),
                  const SizedBox(width: 8),
                  Expanded(
                      child: Text('Email: ${absensi['Email']}',
                          style: const TextStyle(fontSize: 18))),
                ],
              ),
            ),
            const SizedBox(height: 8),
            // No Handphone with icon and border
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(5),
              ),
              child: Row(
                children: [
                  const Icon(Icons.phonelink_ring_sharp, color: Colors.grey),
                  const SizedBox(width: 8),
                  Expanded(
                      child: Text('No Handphone: ${absensi['No Handphone']}',
                          style: const TextStyle(fontSize: 18))),
                ],
              ),
            ),
            const SizedBox(height: 8),
            // Jenis Kelamin with icon and border
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(5),
              ),
              child: Row(
                children: [
                  const Icon(Icons.settings_accessibility_rounded,
                      color: Colors.grey),
                  const SizedBox(width: 8),
                  Expanded(
                      child: Text('Jenis Kelamin: ${absensi['Jenis Kelamin']}',
                          style: const TextStyle(fontSize: 18))),
                ],
              ),
            ),
            const SizedBox(height: 8),
            // Kelas with icon and border
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(5),
              ),
              child: Row(
                children: [
                  const Icon(Icons.switch_access_shortcut_outlined,
                      color: Colors.grey),
                  const SizedBox(width: 8),
                  Expanded(
                      child: Text('Kelas: ${absensi['Kelas']}',
                          style: const TextStyle(fontSize: 18))),
                ],
              ),
            ),
            const SizedBox(height: 8),
            // Tanggal with icon and border
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(5),
              ),
              child: Row(
                children: [
                  const Icon(Icons.edit_calendar_sharp, color: Colors.grey),
                  const SizedBox(width: 8),
                  Expanded(
                      child: Text('Tanggal: ${absensi['Tanggal']}',
                          style: const TextStyle(fontSize: 18))),
                ],
              ),
            ),
            const SizedBox(height: 8),
            // Kehadiran with icon and border
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(5),
              ),
              child: Row(
                children: [
                  const Icon(Icons.library_add_check_sharp, color: Colors.grey),
                  const SizedBox(width: 8),
                  Expanded(
                      child: Text('Kehadiran: ${absensi['Kehadiran']}',
                          style: const TextStyle(fontSize: 18))),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
