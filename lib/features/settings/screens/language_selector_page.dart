import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/language_provider.dart';
import 'package:lpkzkyh/core/constants/constants.dart';

class LanguageSelectorPage extends StatelessWidget {
  const LanguageSelectorPage({super.key});

  @override
  Widget build(BuildContext context) {
    final langProvider = Provider.of<LanguageProvider>(context);

    final languages = [
      {
        'code': 'id',
        'country': 'ID',
        'name': 'Bahasa Indonesia',
        'flag': '🇮🇩'
      },
      {'code': 'en', 'country': 'US', 'name': 'English', 'flag': '🇺🇸'},
      {'code': 'zh', 'country': 'CN', 'name': '中文 (Chinese)', 'flag': '🇨🇳'},
      {'code': 'ko', 'country': 'KR', 'name': '한국어 (Korean)', 'flag': '🇰🇷'},
      {'code': 'ja', 'country': 'JP', 'name': '日本語 (Japanese)', 'flag': '🇯🇵'},
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(langProvider.t('language')),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: ListView.builder(
        itemCount: languages.length,
        itemBuilder: (context, index) {
          final lang = languages[index];
          final isSelected = langProvider.locale.languageCode == lang['code'];

          return ListTile(
            leading: Text(
              lang['flag']!,
              style: TextStyle(fontSize: AppTypography.displayLarge),
            ),
            title: Text(
              lang['name']!,
              style: TextStyle(
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
            trailing: isSelected
                ? Icon(
                    Icons.check_circle,
                    color: AppColors.primary,
                  )
                : null,
            onTap: () async {
              await langProvider.changeLanguage(
                lang['code']!,
                lang['country']!,
              );

              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Language changed to ${lang['name']}'),
                    duration: Duration(seconds: 2),
                  ),
                );
              }
            },
          );
        },
      ),
    );
  }
}
