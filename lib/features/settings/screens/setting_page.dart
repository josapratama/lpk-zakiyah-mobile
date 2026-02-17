// ignore_for_file: unused_import

import 'package:flutter/material.dart';
import '../../../core/utils/app_localization.dart';
import '../../dashboard/screens/dashboard_page.dart';
import 'notification_provider_page.dart';
import 'privacy_security_page.dart';

class SettingPage extends StatefulWidget {
  @override
  _SettingPageState createState() => _SettingPageState();
}

class _SettingPageState extends State<SettingPage> {
  String _selectedLanguageCode = AppLocalization
      .supportedLocales.first.languageCode; // Default language code
  List<Locale> _supportedLocales = AppLocalization.supportedLocales;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalization.of(context)!
            .translate('settings')), // Gunakan terjemahan
        backgroundColor: const Color.fromARGB(255, 130, 160, 130),
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(Icons.help_outline_sharp, color: Colors.white70),
            onPressed: () {
              print("Help Tapped");
            },
          ),
        ],
      ),
      backgroundColor: const Color.fromARGB(255, 245, 245, 245),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 20),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              AppLocalization.of(context)!
                  .translate('general'), // Gunakan terjemahan
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.grey[700],
              ),
            ),
          ),
          _buildModernLanguageSetting(context),
          Divider(
            color: Colors.black,
            thickness: 1,
            indent: 20,
            endIndent: 20,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            child: Text(
              AppLocalization.of(context)!
                  .translate('help'), // Gunakan terjemahan
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.grey[700],
              ),
            ),
          ),
          _buildModernSettingOption(
            icon: Icons.question_answer_outlined,
            label: AppLocalization.of(context)!
                .translate('app_questions'), // Gunakan terjemahan
            onTap: () {
              // Navigasi atau logika untuk halaman pertanyaan
              print('Pertanyaan Seputar Aplikasi Tapped');
            },
          ),
          // Tambahkan opsi setting lainnya di sini jika ada
        ],
      ),
    );
  }

  Widget _buildModernLanguageSetting(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(Icons.language, color: Colors.indigo),
              SizedBox(width: 12),
              Text(
                AppLocalization.of(context)!
                    .translate('language'), // Gunakan terjemahan
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey[800],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          DropdownButton<String>(
            value: _selectedLanguageCode,
            icon: Icon(Icons.arrow_drop_down, color: Colors.grey[600]),
            iconSize: 28,
            elevation: 4,
            style: TextStyle(color: Colors.grey[800], fontSize: 16),
            underline: Container(
              height: 0,
            ),
            onChanged: (String? newLanguageCode) {
              if (newLanguageCode != null) {
                setState(() {
                  _selectedLanguageCode = newLanguageCode;
                  // Set locale aplikasi
                  Locale newLocale = Locale(newLanguageCode);
                  MyApp.setLocale(context, newLocale);
                });
                print('Bahasa diubah menjadi: $newLanguageCode');
              }
            },
            items: _supportedLocales
                .map<DropdownMenuItem<String>>((Locale locale) {
              return DropdownMenuItem<String>(
                value: locale.languageCode,
                child: Text(AppLocalization.getDisplayLanguage(
                    locale.languageCode)), // Tampilkan nama bahasa
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildModernSettingOption({
    required IconData icon,
    required String label,
    required Function() onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: Colors.indigo),
          SizedBox(width: 12),
          Text(
            label,
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[800],
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

// Tambahkan ini di file main.dart (myapp.dart atau file utama aplikasi Anda)

class MyApp extends StatefulWidget {
  const MyApp({Key? key}) : super(key: key);

  static void setLocale(BuildContext context, Locale newLocale) {
    _MyAppState? state = context.findAncestorStateOfType<_MyAppState>();
    state?.setLocale(newLocale);
  }

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  Locale? _locale;

  void setLocale(Locale locale) {
    setState(() {
      _locale = locale;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LKP Zakiyah',
      theme: ThemeData.light(),
      darkTheme: ThemeData.dark(),
      themeMode: ThemeMode.light,
      locale: _locale,
      supportedLocales: AppLocalization.supportedLocales,
      localizationsDelegates: [
        AppLocalization.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      localeResolutionCallback: (locale, supportedLocales) {
        for (var supportedLocale in supportedLocales) {
          if (supportedLocale.languageCode == locale?.languageCode) {
            return supportedLocale;
          }
        }
        return supportedLocales
            .first; // Default ke bahasa pertama yang didukung
      },
      home: DashboardPage(), // Ganti dengan halaman dashboard Anda
      debugShowCheckedModeBanner: false,
    );
  }
}

class GlobalCupertinoLocalizations {
  static var delegate;
}

class GlobalWidgetsLocalizations {
  static var delegate;
}

class GlobalMaterialLocalizations {
  static var delegate;
}
