import 'package:flutter/material.dart';

class LihatDataPage extends StatefulWidget {
  @override
  _LihatDataPageState createState() => _LihatDataPageState();
}

class _LihatDataPageState extends State<LihatDataPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Lihat Data'),
        backgroundColor: const Color.fromARGB(255, 130, 160, 130),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(
                Icons.visibility_outlined,
                size: 80,
                color: const Color.fromARGB(255, 130, 160, 130),
              ),
              SizedBox(height: 20),
              Text(
                'Halaman Lihat Data',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 10),
              Text(
                'Di halaman ini, Anda dapat melihat berbagai data terkait aplikasi.',
                style: TextStyle(fontSize: 16),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 20),
              // Anda bisa menambahkan widget lain di sini untuk menampilkan data
            ],
          ),
        ),
      ),
    );
  }
}
