import 'package:flutter/material.dart';
import 'package:lpkzkyh/core/constants/constants.dart';

class ContactUsPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Kirim Pertanyaan'),
        backgroundColor: AppColors.primary,
        elevation: 0,
      ),
      body: Center(
        child: Text('Halaman Kirim Pertanyaan'),
      ),
    );
  }
}
