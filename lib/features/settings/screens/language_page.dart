import 'package:flutter/material.dart';
import 'package:lpkzkyh/core/constants/constants.dart';

class LanguagePage extends StatefulWidget {
  @override
  _LanguagePageState createState() => _LanguagePageState();
}

class _LanguagePageState extends State<LanguagePage> {
  String _selectedLanguage = 'Indonesia'; // Bahasa default

  final List<Map<String, dynamic>> _languages = [
    {'name': 'Indonesia', 'icon': Icons.flag, 'color': Colors.grey},
    {'name': 'English', 'icon': Icons.language, 'color': Colors.grey},
    {'name': '日本語', 'icon': Icons.flag, 'color': Colors.grey},
    {'name': '中文', 'icon': Icons.language, 'color': Colors.grey},
    
  ];

  void _saveLanguage() {
    // Simpan bahasa yang dipilih
    print('Bahasa yang dipilih: $_selectedLanguage');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Bahasa disimpan: $_selectedLanguage')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Bahasa'),
        backgroundColor: AppColors.primary,
        elevation: 0,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: _languages.length,
              itemBuilder: (context, index) {
                return RadioListTile(
                  title: Row(
                    children: [
                      Icon(
                        _languages[index]['icon'],
                        color: _languages[index]['color'],
                      ),
                      SizedBox(width: 10),
                      Text(_languages[index]['name']),
                    ],
                  ),
                  value: _languages[index]['name'],
                  groupValue: _selectedLanguage,
                  onChanged: (value) {
                    setState(() {
                      _selectedLanguage = value.toString();
                    });
                  },
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: ElevatedButton(
              onPressed: _saveLanguage,
              style: ElevatedButton.styleFrom(
                iconColor: AppColors.primary,
                padding: EdgeInsets.symmetric(horizontal: 50, vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: AppSpacing.roundedSm,
                ),
              ),
              child: Text(
                'Simpan',
                style: TextStyle(fontSize: AppTypography.headlineSmall, color: AppColors.cardBackground),
              ),
            ),
          ),
        ],
      ),
    );
  }
}