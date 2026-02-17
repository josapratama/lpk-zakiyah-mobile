import 'package:flutter/material.dart';
import '../../qr_scanner/screens/qr_scanner_page.dart';

class PresensiQRCodePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Presensi QR Code'),
        backgroundColor: const Color.fromARGB(255, 130, 160, 130),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Image.asset(
              'assets/qr_code.png',
              width: 200,
              height: 200,
            ),
            SizedBox(height: 20), // Spasi antara gambar dan tombol
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => QRViewExample()),
                );
              },
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                textStyle: TextStyle(fontSize: 18),
                side: BorderSide(
                  color: const Color.fromARGB(255, 130, 160, 130),
                  width: 2,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                shadowColor: const Color.fromARGB(255, 130, 160, 130),
                iconColor: Colors.black,
              ),
              child: Text('Scan QR Code'),
            ),
          ],
        ),
      ),
    );
  }
}
