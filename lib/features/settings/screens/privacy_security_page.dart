// ignore_for_file: unused_import

import 'package:flutter/material.dart';
import 'package:lpkzkyh/core/constants/constants.dart';

class SettingPage extends StatefulWidget {
  @override
  _SettingPageState createState() => _SettingPageState();
}

class _SettingPageState extends State<SettingPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Setting'),
        backgroundColor: AppColors.primary,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(Icons.help_outline_sharp, color: Colors.black45),
            onPressed: () {
              print("Help Tapped");
            },
          ),
        ],
      ),
      backgroundColor: const Color.fromARGB(255, 255, 255, 255),
      body: Center(
        child: Text(
          'Tidak ada pengaturan tersedia.',
          style: TextStyle(fontSize: AppTypography.titleLarge, color: AppColors.textSecondary),
        ),
      ),
    );
  }
}
