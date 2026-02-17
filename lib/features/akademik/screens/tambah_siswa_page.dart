import 'package:flutter/material.dart';

class TambahSiswaPage extends StatefulWidget {
  @override
  _TambahSiswaPageState createState() => _TambahSiswaPageState();
}

class _TambahSiswaPageState extends State<TambahSiswaPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Tambah Siswa'),
        backgroundColor: const Color.fromARGB(255, 130, 160, 130),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(
                Icons.person_add_alt_1_rounded,
                size: 80,
                color: const Color.fromARGB(255, 130, 160, 130),
              ),
              SizedBox(height: 20),
              Text(
                'Halaman Tambah Siswa',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 10),
              Text(
                'Di halaman ini, Anda dapat menambahkan data siswa baru.',
                style: TextStyle(fontSize: 16),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 20),
              // Anda bisa menambahkan form input atau widget lain di sini
              ElevatedButton(
                onPressed: () {
                  // Tambahkan logika untuk menyimpan data siswa
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Fitur tambah siswa akan segera hadir!')),
                  );
                },
                child: Text('Tambah Siswa'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}