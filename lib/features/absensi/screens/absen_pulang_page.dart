import 'package:flutter/material.dart';

class AbsenPulangPage extends StatelessWidget {
  final VoidCallback onAbsenPulang;

  AbsenPulangPage({required this.onAbsenPulang});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Absen Pulang'),
        backgroundColor: const Color.fromARGB(255, 130, 160, 130),
      ),
      body: Center(
        child: ElevatedButton(
          onPressed: onAbsenPulang,
          child: Text('Absen Pulang'),
        ),
      ),
    );
  }
}
