import 'package:flutter/material.dart';

class AbsenIstirahatPage extends StatelessWidget {
  final VoidCallback onAbsenIstirahat;

  AbsenIstirahatPage({required this.onAbsenIstirahat});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Absen Istirahat'),
        backgroundColor: const Color.fromARGB(255, 130, 160, 130),
      ),
      body: Center(
        child: ElevatedButton(
          onPressed: onAbsenIstirahat,
          child: Text('Absen Istirahat'),
        ),
      ),
    );
  }
}
