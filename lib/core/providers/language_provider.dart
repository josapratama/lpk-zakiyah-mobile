import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:flutter/services.dart';

class LanguageProvider extends ChangeNotifier {
  Locale _locale = const Locale('id', 'ID');
  Map<String, String> _localizedStrings = {};

  Locale get locale => _locale;

  // Load saved language from SharedPreferences
  Future<void> loadSavedLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    final languageCode = prefs.getString('language_code') ?? 'id';
    final countryCode = prefs.getString('country_code') ?? 'ID';

    _locale = Locale(languageCode, countryCode);
    await _loadLanguageFile();
    notifyListeners();
  }

  // Change language
  Future<void> changeLanguage(String languageCode, String countryCode) async {
    _locale = Locale(languageCode, countryCode);

    // Save to SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('language_code', languageCode);
    await prefs.setString('country_code', countryCode);

    await _loadLanguageFile();
    notifyListeners();
  }

  // Load language JSON file
  Future<void> _loadLanguageFile() async {
    String jsonString =
        await rootBundle.loadString('assets/lang/${_locale.languageCode}.json');
    Map<String, dynamic> jsonMap = json.decode(jsonString);

    _localizedStrings =
        jsonMap.map((key, value) => MapEntry(key, value.toString()));
  }

  // Get translated string
  String translate(String key) {
    return _localizedStrings[key] ?? key;
  }

  // Shorthand for translate
  String t(String key) => translate(key);
}
