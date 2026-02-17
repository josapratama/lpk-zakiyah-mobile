import 'package:flutter/material.dart';

class ContactUsPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Kirim Pertanyaan'),
        backgroundColor: const Color.fromARGB(255, 130, 160, 130),
        elevation: 0,
      ),
      body: Center(
        child: Text('Halaman Kirim Pertanyaan'),
      ),
    );
  }
}
