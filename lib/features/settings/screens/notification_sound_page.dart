import 'package:flutter/material.dart';
import 'package:lpkzkyh/core/constants/constants.dart';

class NotificationSoundPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Notifikasi dan Suara'),
        backgroundColor: AppColors.primary,
        elevation: 0,
      ),
      body: Center(
        child: Text('Halaman Notifikasi dan Suara'),
      ),
    );
  }
}
