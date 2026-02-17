import 'package:flutter/material.dart';

class ForgotPasswordPage extends StatelessWidget {
  final TextEditingController _emailController = TextEditingController();

  void _sendResetEmail(BuildContext context) {
    final email = _emailController.text;
    if (email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Email harus diisi")),
      );
      return;
    }

    // Simulasi pengiriman email reset
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Email reset telah dikirim ke $email")),
    );

    // TODO: Tambahkan logika pengiriman email reset jika sudah terhubung ke backend.
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Lupa Kata Sandi"),
        backgroundColor: const Color.fromARGB(255, 130, 160, 130),
      ),
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        padding: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0), // spasi lokal agar tidak menempel layar
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Masukkan Email ",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                  SizedBox(height: 12),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 16.0),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.black),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: TextField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(
                        hintText: 'your@gmail.com',
                        border: InputBorder.none,
                        icon: Icon(Icons.mark_email_read_rounded),
                      ),
                    ),
                  ),
                  SizedBox(height: 20),
                  Material(
                    color: Color.fromARGB(255, 130, 160, 130),
                    borderRadius: BorderRadius.circular(10),
                    child: InkWell(
                      onTap: () => _sendResetEmail(context),
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        width: double.infinity,
                        padding: EdgeInsets.symmetric(vertical: 12),
                        alignment: Alignment.center,
                        child: Text(
                          "Kirim Email Reset",
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
