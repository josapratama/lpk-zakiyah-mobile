import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:iconsax/iconsax.dart';
import '../../../core/providers/language_provider.dart';
import '../../../core/services/user/user_settings_service.dart';
import '../../../core/models/user_settings_model.dart';
import '../../../core/services/services_exports.dart';
import 'language_selector_page.dart';
import 'faq_page.dart';
import 'package:lpkzkyh/core/constants/constants.dart';

class SettingPage extends StatefulWidget {
  const SettingPage({super.key});

  @override
  State<SettingPage> createState() => _SettingPageState();
}

class _SettingPageState extends State<SettingPage> {
  final UserSettingsService _settingsService = UserSettingsService();
  final AuthService _authService = AuthService();
  UserSettingsModel? _settings;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final userId = _authService.currentUser?.uid;
    if (userId == null) return;

    final settings = await _settingsService.getUserSettings(userId);
    if (mounted) {
      setState(() {
        _settings = settings;
        _isLoading = false;
      });
    }
  }

  Future<void> _updateNotificationSetting(String key, bool value) async {
    final userId = _authService.currentUser?.uid;
    if (userId == null || _settings == null) return;

    final updatedNotifications = _settings!.notifications.copyWith(
      chatEnabled: key == 'chat' ? value : null,
      newsEnabled: key == 'news' ? value : null,
      scheduleEnabled: key == 'schedule' ? value : null,
      attendanceEnabled: key == 'attendance' ? value : null,
      generalEnabled: key == 'general' ? value : null,
    );

    await _settingsService.updateNotificationSettings(
        userId, updatedNotifications);

    // Reload settings
    await _loadSettings();
  }

  Future<void> _updatePrivacySetting(String key, bool value) async {
    final userId = _authService.currentUser?.uid;
    if (userId == null || _settings == null) return;

    final updatedPrivacy = _settings!.privacy.copyWith(
      chatEnabled: key == 'chat' ? value : null,
    );

    await _settingsService.updatePrivacySettings(userId, updatedPrivacy);

    // Reload settings
    await _loadSettings();
  }

  @override
  Widget build(BuildContext context) {
    final langProvider = Provider.of<LanguageProvider>(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(langProvider.t('settings')),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: AppColors.primary,
              ),
            )
          : ListView(
              padding: const EdgeInsets.symmetric(vertical: 20),
              children: [
                // General Settings
                _buildSectionHeader(langProvider.t('general')),
                _buildLanguageSetting(context, langProvider),
                SizedBox(height: AppSpacing.xl),

                // Notification Settings
                _buildSectionHeader(langProvider.t('notifications_settings')),
                _buildNotificationTile(
                  icon: Iconsax.message,
                  title: langProvider.t('chat_notifications'),
                  subtitle: langProvider.t('chat_notification_desc'),
                  value: _settings?.notifications.chatEnabled ?? true,
                  onChanged: (value) =>
                      _updateNotificationSetting('chat', value),
                ),
                _buildNotificationTile(
                  icon: Iconsax.document_text,
                  title: langProvider.t('news_notifications'),
                  subtitle: langProvider.t('news_notification_desc'),
                  value: _settings?.notifications.newsEnabled ?? true,
                  onChanged: (value) =>
                      _updateNotificationSetting('news', value),
                ),
                _buildNotificationTile(
                  icon: Iconsax.calendar,
                  title: langProvider.t('schedule_notifications'),
                  subtitle: langProvider.t('schedule_notification_desc'),
                  value: _settings?.notifications.scheduleEnabled ?? true,
                  onChanged: (value) =>
                      _updateNotificationSetting('schedule', value),
                ),
                _buildNotificationTile(
                  icon: Iconsax.clipboard_tick,
                  title: langProvider.t('attendance_notifications'),
                  subtitle: langProvider.t('attendance_notification_desc'),
                  value: _settings?.notifications.attendanceEnabled ?? true,
                  onChanged: (value) =>
                      _updateNotificationSetting('attendance', value),
                ),
                _buildNotificationTile(
                  icon: Iconsax.notification,
                  title: langProvider.t('general_notifications'),
                  subtitle: langProvider.t('general_notification_desc'),
                  value: _settings?.notifications.generalEnabled ?? true,
                  onChanged: (value) =>
                      _updateNotificationSetting('general', value),
                ),
                SizedBox(height: AppSpacing.xl),

                // Privacy Settings
                _buildSectionHeader(langProvider.t('privacy_settings')),
                _buildNotificationTile(
                  icon: Iconsax.message_text,
                  title: langProvider.t('enable_chat'),
                  subtitle: langProvider.t('enable_chat_desc'),
                  value: _settings?.privacy.chatEnabled ?? true,
                  onChanged: (value) => _updatePrivacySetting('chat', value),
                ),
                SizedBox(height: AppSpacing.xl),

                // Help Section
                _buildSectionHeader(langProvider.t('help')),
                _buildSettingOption(
                  icon: Icons.question_answer_outlined,
                  label: langProvider.t('app_questions'),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const FAQPage(),
                      ),
                    );
                  },
                ),
              ],
            ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: AppTypography.titleLarge,
          fontWeight: AppTypography.semiBold,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }

  Widget _buildLanguageSetting(
      BuildContext context, LanguageProvider langProvider) {
    String languageDisplay;
    switch (langProvider.locale.languageCode) {
      case 'id':
        languageDisplay = 'Bahasa Indonesia';
        break;
      case 'en':
        languageDisplay = 'English';
        break;
      case 'zh':
        languageDisplay = '中文 (Chinese)';
        break;
      case 'ko':
        languageDisplay = '한국어 (Korean)';
        break;
      case 'ja':
        languageDisplay = '日本語 (Japanese)';
        break;
      default:
        languageDisplay = 'Bahasa Indonesia';
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: AppSpacing.roundedMd,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ListTile(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const LanguageSelectorPage(),
            ),
          );
        },
        leading: Container(
          padding: const EdgeInsets.all(AppSpacing.sm),
          decoration: BoxDecoration(
            color:
                AppColors.primary.withValues(alpha: 0.1),
            borderRadius: AppSpacing.roundedSm,
          ),
          child: const Icon(
            Icons.language,
            color: AppColors.primary,
          ),
        ),
        title: Text(
          langProvider.t('language'),
          style: const TextStyle(
            fontSize: AppTypography.titleLarge,
            fontWeight: AppTypography.medium,
          ),
        ),
        subtitle: Text(
          languageDisplay,
          style: TextStyle(
            fontSize: AppTypography.titleSmall,
            color: AppColors.textSecondary,
          ),
        ),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          size: 16,
          color: Colors.grey,
        ),
      ),
    );
  }

  Widget _buildNotificationTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: AppSpacing.roundedMd,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: SwitchListTile(
        secondary: Container(
          padding: const EdgeInsets.all(AppSpacing.sm),
          decoration: BoxDecoration(
            color:
                AppColors.primary.withValues(alpha: 0.1),
            borderRadius: AppSpacing.roundedSm,
          ),
          child: Icon(
            icon,
            color: AppColors.primary,
          ),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontSize: AppTypography.titleLarge,
            fontWeight: AppTypography.medium,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(
            fontSize: AppTypography.bodySmall,
            color: AppColors.textSecondary,
          ),
        ),
        value: value,
        onChanged: onChanged,
        activeColor: AppColors.primary,
      ),
    );
  }

  Widget _buildSettingOption({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: AppSpacing.roundedMd,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ListTile(
        onTap: onTap,
        leading: Container(
          padding: const EdgeInsets.all(AppSpacing.sm),
          decoration: BoxDecoration(
            color:
                AppColors.primary.withValues(alpha: 0.1),
            borderRadius: AppSpacing.roundedSm,
          ),
          child: Icon(
            icon,
            color: AppColors.primary,
          ),
        ),
        title: Text(
          label,
          style: const TextStyle(
            fontSize: AppTypography.titleLarge,
            fontWeight: AppTypography.medium,
          ),
        ),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          size: 16,
          color: Colors.grey,
        ),
      ),
    );
  }
}
