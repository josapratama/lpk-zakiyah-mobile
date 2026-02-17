import 'package:flutter/material.dart';
import 'absen_masuk_page.dart';
import 'absen_istirahat_page.dart';
import 'absen_pulang_page.dart';
import 'absensi_history_page.dart';

class AbsensiKaryawanPage extends StatefulWidget {
  @override
  _AbsensiKaryawanPageState createState() => _AbsensiKaryawanPageState();
}

class _AbsensiKaryawanPageState extends State<AbsensiKaryawanPage> {
  final _formKey = GlobalKey<FormState>();

  // List to store the absensi history
  List<Map<String, String>> absensiHistory = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Absensi Karyawan'),
        backgroundColor: const Color.fromARGB(255, 130, 160, 130),
        actions: [
          IconButton(
            icon: Icon(Icons.history),
            onPressed: () {
              // Navigate to Absensi History page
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
                // Kehadiran buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: <Widget>[
                    IconButton(
                      icon: Icon(Icons.check_circle_outline),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => AbsenMasukPage(
                              onAbsenMasuk: () {
                                _saveAbsensi('Absen Masuk');
                              },
                            ),
                          ),
                        );
                      },
                    ),
                    Text('Absen Masuk'),
                    IconButton(
                      icon: Icon(Icons.access_alarm),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => AbsenIstirahatPage(
                              onAbsenIstirahat: () {
                                _saveAbsensi('Absen Istirahat');
                              },
                            ),
                          ),
                        );
                      },
                    ),
                    Text('Absen Istirahat'),
                    IconButton(
                      icon: Icon(Icons.exit_to_app),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => AbsenPulangPage(
                              onAbsenPulang: () {
                                _saveAbsensi('Absen Pulang');
                              },
                            ),
                          ),
                        );
                      },
                    ),
                    Text('Absen Pulang'),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _saveAbsensi(String kehadiran) {
    setState(() {
      absensiHistory.add({
        'Kehadiran': kehadiran,
      });
    });
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('$kehadiran berhasil disubmit!')));
  }
}
