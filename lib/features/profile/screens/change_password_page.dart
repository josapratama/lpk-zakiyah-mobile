import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart';
import '../../../core/services/services_exports.dart';
import '../../../core/providers/language_provider.dart';
import 'package:lpkzkyh/core/constants/constants.dart';

class ChangePasswordPage extends StatefulWidget {
  const ChangePasswordPage({super.key});

  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final UserService _userService = UserService();

  bool _obscureCurrentPassword = true;
  bool _obscureNewPassword = true;
  bool _obscureConfirmPassword = true;
  bool _isLoading = true;
  bool _isSaving = false;
  bool _canChangePassword = true;
  int _daysUntilChange = 0;

  @override
  void initState() {
    super.initState();
    _checkPasswordChangeEligibility();
  }

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _checkPasswordChangeEligibility() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      final userData = await _userService.getUserById(user.uid);
      if (userData != null) {
        setState(() {
          _canChangePassword = userData.canChangePassword;
          _daysUntilChange = userData.daysUntilPasswordChange;
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _changePassword() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null || user.email == null) {
        throw Exception('User not logged in');
      }

      // Re-authenticate user
      final credential = EmailAuthProvider.credential(
        email: user.email!,
        password: _currentPasswordController.text,
      );

      await user.reauthenticateWithCredential(credential);

      // Change password
      await user.updatePassword(_newPasswordController.text);

      // Update last password change date
      await _userService.updateLastPasswordChange(user.uid);

      if (mounted) {
        final lang = Provider.of<LanguageProvider>(context, listen: false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(lang.t('password_changed')),
            backgroundColor: AppColors.primary,
          ),
        );
        Navigator.pop(context);
      }
    } on FirebaseAuthException catch (e) {
      final lang = Provider.of<LanguageProvider>(context, listen: false);
      String message;
      if (e.code == 'wrong-password') {
        message = lang.t('wrong_password');
      } else if (e.code == 'weak-password') {
        message = lang.t('password_too_weak');
      } else if (e.code == 'requires-recent-login') {
        message = lang.t('please_login_first');
      } else {
        message = '${lang.t('failed_to_change_password')}: ${e.message}';
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        final lang = Provider.of<LanguageProvider>(context, listen: false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${lang.t('error')}: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = Provider.of<LanguageProvider>(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(lang.t('change_password')),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : !_canChangePassword
              ? _buildRestrictedView()
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Info Card
                        Container(
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          decoration: BoxDecoration(
                            color: Colors.blue[50],
                            borderRadius: AppSpacing.roundedMd,
                            border: Border.all(color: Colors.blue[200]!),
                          ),
                          child: Row(
                            children: [
                              Icon(Iconsax.info_circle,
                                  color: Colors.blue[700]),
                              SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: Text(
                                  lang.t('password_must_contain'),
                                  style: const TextStyle(fontSize: AppTypography.bodySmall),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: AppSpacing.xxl),

                        // Current Password
                        Text(
                          lang.t('old_password'),
                          style: const TextStyle(
                            fontSize: AppTypography.titleSmall,
                            fontWeight: AppTypography.semiBold,
                          ),
                        ),
                        SizedBox(height: AppSpacing.sm),
                        TextFormField(
                          controller: _currentPasswordController,
                          obscureText: _obscureCurrentPassword,
                          decoration: InputDecoration(
                            hintText: lang.t('enter_old_password'),
                            prefixIcon: const Icon(Iconsax.lock),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscureCurrentPassword
                                    ? Iconsax.eye_slash
                                    : Iconsax.eye,
                              ),
                              onPressed: () {
                                setState(() {
                                  _obscureCurrentPassword =
                                      !_obscureCurrentPassword;
                                });
                              },
                            ),
                            border: OutlineInputBorder(
                              borderRadius: AppSpacing.roundedMd,
                            ),
                            filled: true,
                            fillColor: AppColors.background,
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return lang.t('validation_old_password_required');
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: AppSpacing.xl),

                        // New Password
                        Text(
                          lang.t('new_password'),
                          style: const TextStyle(
                            fontSize: AppTypography.titleSmall,
                            fontWeight: AppTypography.semiBold,
                          ),
                        ),
                        SizedBox(height: AppSpacing.sm),
                        TextFormField(
                          controller: _newPasswordController,
                          obscureText: _obscureNewPassword,
                          decoration: InputDecoration(
                            hintText: lang.t('enter_new_password'),
                            prefixIcon: const Icon(Iconsax.lock_1),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscureNewPassword
                                    ? Iconsax.eye_slash
                                    : Iconsax.eye,
                              ),
                              onPressed: () {
                                setState(() {
                                  _obscureNewPassword = !_obscureNewPassword;
                                });
                              },
                            ),
                            border: OutlineInputBorder(
                              borderRadius: AppSpacing.roundedMd,
                            ),
                            filled: true,
                            fillColor: AppColors.background,
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return lang.t('validation_new_password_required');
                            }
                            if (value.length < 6) {
                              return lang.t('password_min_6_chars');
                            }
                            if (!RegExp(r'^(?=.*[A-Za-z])(?=.*\d)')
                                .hasMatch(value)) {
                              return lang.t('password_must_contain');
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: AppSpacing.xl),

                        // Confirm Password
                        Text(
                          lang.t('confirm_new_password'),
                          style: const TextStyle(
                            fontSize: AppTypography.titleSmall,
                            fontWeight: AppTypography.semiBold,
                          ),
                        ),
                        SizedBox(height: AppSpacing.sm),
                        TextFormField(
                          controller: _confirmPasswordController,
                          obscureText: _obscureConfirmPassword,
                          decoration: InputDecoration(
                            hintText: lang.t('confirm_new_password_hint'),
                            prefixIcon: const Icon(Iconsax.lock_1),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscureConfirmPassword
                                    ? Iconsax.eye_slash
                                    : Iconsax.eye,
                              ),
                              onPressed: () {
                                setState(() {
                                  _obscureConfirmPassword =
                                      !_obscureConfirmPassword;
                                });
                              },
                            ),
                            border: OutlineInputBorder(
                              borderRadius: AppSpacing.roundedMd,
                            ),
                            filled: true,
                            fillColor: AppColors.background,
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return lang
                                  .t('validation_confirm_password_required');
                            }
                            if (value != _newPasswordController.text) {
                              return lang.t('passwords_dont_match');
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: AppSpacing.xxxl),

                        // Change Password Button
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            onPressed: _isSaving ? null : _changePassword,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: AppSpacing.roundedMd,
                              ),
                            ),
                            child: _isSaving
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: AppColors.cardBackground,
                                    ),
                                  )
                                : Text(
                                    lang.t('change_password'),
                                    style: const TextStyle(
                                      fontSize: AppTypography.titleLarge,
                                      fontWeight: AppTypography.bold,
                                    ),
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
    );
  }

  Widget _buildRestrictedView() {
    final lang = Provider.of<LanguageProvider>(context, listen: false);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.xxl),
              decoration: BoxDecoration(
                color: Colors.orange[50],
                shape: BoxShape.circle,
              ),
              child: Icon(
                Iconsax.lock,
                size: 64,
                color: Colors.orange[700],
              ),
            ),
            SizedBox(height: AppSpacing.xxl),
            Text(
              lang.t('cannot_change_password'),
              style: const TextStyle(
                fontSize: AppTypography.headlineMedium,
                fontWeight: AppTypography.bold,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: AppSpacing.md),
            Text(
              lang
                  .t('password_change_limit')
                  .replaceAll('{days}', _daysUntilChange.toString()),
              style: TextStyle(
                fontSize: AppTypography.titleSmall,
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: AppSpacing.xxl),
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: AppSpacing.roundedMd,
                border: Border.all(color: Colors.blue[200]!),
              ),
              child: Row(
                children: [
                  Icon(Iconsax.info_circle, color: Colors.blue[700]),
                  SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Text(
                      lang.t('password_change_info'),
                      style: const TextStyle(fontSize: AppTypography.bodySmall),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: AppSpacing.xxxl),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: OutlinedButton(
                onPressed: () => Navigator.pop(context),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.primary),
                  shape: RoundedRectangleBorder(
                    borderRadius: AppSpacing.roundedMd,
                  ),
                ),
                child: Text(
                  lang.t('back'),
                  style: const TextStyle(
                    fontSize: AppTypography.titleLarge,
                    fontWeight: AppTypography.bold,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
