import 'package:flutter/material.dart';

class MataPelajaranPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Mata Pelajaran'),
        backgroundColor: const Color.fromARGB(255, 241, 241, 241),
      ),
      body: ListView(
        children: [
          ListTile(
            leading: Icon(Icons.book),
            title: Text('Matematika'),
            subtitle: Text('Hari: Senin'),
          ),
          ListTile(
            leading: Icon(Icons.science),
            title: Text('Fisika'),
            subtitle: Text('Hari: Selasa'),
          ),
          ListTile(
            leading: Icon(Icons.language),
            title: Text('Bahasa Indonesia'),
            subtitle: Text('Hari: Rabu'),
          ),
          ListTile(
            leading: Icon(Icons.history_edu),
            title: Text('Sejarah'),
            subtitle: Text('Hari: Kamis'),
          ),
          ListTile(
            leading: Icon(Icons.computer),
            title: Text('Informatika'),
            subtitle: Text('Hari: Jumat'),
          ),
        ],
      ),
    );
  }
}
