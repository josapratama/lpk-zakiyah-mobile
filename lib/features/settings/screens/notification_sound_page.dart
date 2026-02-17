import 'package:flutter/material.dart';

class NotificationSoundPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Notifikasi dan Suara'),
        backgroundColor: const Color.fromARGB(255, 130, 160, 130),
        elevation: 0,
      ),
      body: Center(
        child: Text('Halaman Notifikasi dan Suara'),
      ),
    );
  }
}
