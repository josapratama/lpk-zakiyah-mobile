// ignore_for_file: unused_field

import 'package:flutter/material.dart';
import 'absensi_history_page.dart';

class AbsensiSiswaPage extends StatefulWidget {
  @override
  _AbsensiSiswaPageState createState() => _AbsensiSiswaPageState();
}

class _AbsensiSiswaPageState extends State<AbsensiSiswaPage> {
  final _formKey = GlobalKey<FormState>();
  String? _nama,
      _email,
      _noHandphone,
      _jenisKelamin,
      _jabatan,
      _kelas,
      _kehadiran;
  DateTime? _tanggal;

  // List pilihan jenis kelamin
  List<String> jenisKelaminOptions = ['Laki-laki', 'Perempuan'];
  // List pilihan kehadiran
  List<String> kehadiranOptions = [
    'Hadir',
    'Tidak Hadir',
    'Cuti',
    'Sakit',
    'Izin'
  ];
  // List pilihan kelas
  List<String> kelasOptions = [
    'Administrasi Perkantoran',
    'Akuntansi Komputer Bisnis',
    'Komputer Terpadu',
    'Entrepreneur Digital Printing'
  ];

  // List untuk menyimpan history absensi
  List<Map<String, String>> absensiHistory = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Absensi Siswa'),
        backgroundColor: const Color.fromARGB(255, 130, 160, 130),
        actions: [
          IconButton(
            icon: Icon(Icons.history),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      AbsensiHistoryPage(absensiHistory: absensiHistory),
                ),
              );
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                // Nama
                TextFormField(
                  decoration: InputDecoration(
                    labelText: 'Nama',
                    prefixIcon: Icon(Icons.person_add_alt_outlined),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Nama tidak boleh kosong';
                    }
                    return null;
                  },
                  onSaved: (value) => _nama = value,
                ),
                TextFormField(
                  decoration: InputDecoration(
                    labelText: 'Id Card',
                    prefixIcon: Icon(Icons.card_travel_sharp),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Id Card tidak boleh kosong';
                    }
                    return null;
                  },
                  onSaved: (value) => _nama = value,
                ),

                // Email
                TextFormField(
                  decoration: InputDecoration(
                    labelText: 'Email',
                    prefixIcon: Icon(Icons.attach_email_outlined),
                  ),
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Email tidak boleh kosong';
                    }
                    if (!RegExp(r"^[a-zA-Z0-9+_.-]+@[a-zA-Z0-9.-]+$")
                        .hasMatch(value)) {
                      return 'Masukkan email yang valid';
                    }
                    return null;
                  },
                  onSaved: (value) => _email = value,
                ),

                // No Handphone
                TextFormField(
                  decoration: InputDecoration(
                    labelText: 'No Handphone',
                    prefixIcon: Icon(Icons.phonelink_ring_sharp),
                  ),
                  keyboardType: TextInputType.phone,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Nomor Handphone tidak boleh kosong';
                    }
                    return null;
                  },
                  onSaved: (value) => _noHandphone = value,
                ),

                // Jenis Kelamin
                DropdownButtonFormField<String>(
                  value: _jenisKelamin,
                  decoration: InputDecoration(
                    labelText: 'Jenis Kelamin',
                    prefixIcon: Icon(Icons.settings_accessibility_rounded),
                  ),
                  items: jenisKelaminOptions
                      .map((item) => DropdownMenuItem<String>(
                          value: item, child: Text(item)))
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      _jenisKelamin = value;
                    });
                  },
                  validator: (value) {
                    if (value == null) {
                      return 'Jenis Kelamin harus dipilih';
                    }
                    return null;
                  },
                ),

                // Kelas (New Dropdown)
                DropdownButtonFormField<String>(
                  value: _kelas,
                  decoration: InputDecoration(
                    labelText: 'Kelas',
                    prefixIcon: Icon(Icons.switch_access_shortcut_outlined),
                  ),
                  items: kelasOptions
                      .map((item) => DropdownMenuItem<String>(
                          value: item, child: Text(item)))
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      _kelas = value;
                    });
                  },
                  validator: (value) {
                    if (value == null) {
                      return 'Kelas harus dipilih';
                    }
                    return null;
                  },
                ),

                // Tanggal
                TextFormField(
                  decoration: InputDecoration(
                    labelText: 'Tanggal',
                    prefixIcon: Icon(Icons.edit_calendar_sharp),
                  ),
                  readOnly: true,
                  onTap: () async {
                    DateTime? pickedDate = await showDatePicker(
                      context: context,
                      initialDate: _tanggal ?? DateTime.now(),
                      firstDate: DateTime(2000),
                      lastDate: DateTime(2101),
                    );
                    if (pickedDate != null && pickedDate != _tanggal) {
                      setState(() {
                        _tanggal = pickedDate;
                      });
                    }
                  },
                  controller: TextEditingController(
                    text: _tanggal != null
                        ? "${_tanggal!.day}/${_tanggal!.month}/${_tanggal!.year}"
                        : '',
                  ),
                ),

                // Kehadiran
                DropdownButtonFormField<String>(
                  value: _kehadiran,
                  decoration: InputDecoration(
                    labelText: 'Kehadiran',
                    prefixIcon: Icon(Icons.library_add_check_sharp),
                  ),
                  items: kehadiranOptions
                      .map((item) => DropdownMenuItem<String>(
                          value: item, child: Text(item)))
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      _kehadiran = value;
                    });
                  },
                  validator: (value) {
                    if (value == null) {
                      return 'Kehadiran harus dipilih';
                    }
                    return null;
                  },
                ),

                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16.0),
                  child: ElevatedButton(
                    onPressed: () {
                      if (_formKey.currentState!.validate()) {
                        _formKey.currentState!.save();
                        // Menyimpan hasil absensi
                        setState(() {
                          absensiHistory.add({
                            'Nama': _nama!,
                            'Email': _email!,
                            'No Handphone': _noHandphone!,
                            'Jenis Kelamin': _jenisKelamin!,
                            'Kelas': _kelas!,
                            'Tanggal':
                                "${_tanggal!.day}/${_tanggal!.month}/${_tanggal!.year}",
                            'Kehadiran': _kehadiran!,
                          });
                        });
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                            content: Text('Absensi berhasil disubmit!')));
                      }
                    },
                    child: Text('Kirim Absensi'),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(
                          color: const Color.fromARGB(255, 130, 160, 130)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
