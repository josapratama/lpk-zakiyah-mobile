import 'package:flutter/material.dart';

class AbsensiHistoryPage extends StatelessWidget {
  final List<Map<String, String>> absensiHistory;

  AbsensiHistoryPage({required this.absensiHistory});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('History Absensi'),
        backgroundColor: const Color.fromARGB(255, 130, 160, 130),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: absensiHistory.isEmpty
            ? Center(child: Text('Ups, Kamu belum Absen.'))
            : ListView.builder(
                itemCount: absensiHistory.length,
                itemBuilder: (context, index) {
                  final item = absensiHistory[index];
                  return Card(
                    margin: EdgeInsets.symmetric(vertical: 8.0),
                    child: ListTile(
                      title: Text(item['Kehadiran']!),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
