import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/services/services_exports.dart';
import '../../../core/providers/language_provider.dart';
import '../widgets/forgot_password/forgot_password_header.dart';
import '../widgets/forgot_password/forgot_password_form.dart';
import '../widgets/forgot_password/forgot_password_button.dart';
import '../widgets/forgot_password/forgot_password_success.dart';
import 'package:lpkzkyh/core/constants/constants.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _authService = AuthService();
  final _emailController = TextEditingController();
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  bool _isLoading = false;
  bool _emailSent = false;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
  }

  void _initializeAnimations() {
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutCubic),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _sendResetEmail() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      await _authService.resetPassword(_emailController.text.trim());

      if (mounted) {
        setState(() {
          _emailSent = true;
          _isLoading = false;
        });
        _showSuccessSnackBar();
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        _showErrorSnackBar(e.toString());
      }
    }
  }

  void _showSuccessSnackBar() {
    final isIndonesian = Provider.of<LanguageProvider>(context, listen: false)
            .locale
            .languageCode ==
        'id';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: AppColors.cardBackground),
            SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                isIndonesian
                    ? 'Email reset password telah dikirim!'
                    : 'Password reset email has been sent!',
              ),
            ),
          ],
        ),
        backgroundColor: Colors.green[600],
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: AppSpacing.roundedSm,
        ),
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: AppColors.cardBackground),
            SizedBox(width: AppSpacing.md),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.red[600],
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: AppSpacing.roundedSm,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = Provider.of<LanguageProvider>(context);
    final isIndonesian = lang.locale.languageCode == 'id';

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.primary,
              Color(0xFF66BB6A),
              AppColors.primaryLight,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Custom App Bar
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: AppSpacing.roundedMd,
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.arrow_back, color: AppColors.cardBackground),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                  ],
                ),
              ),

              // Content
              Expanded(
                child: Container(
                  decoration: const BoxDecoration(
                    color: AppColors.cardBackground,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(30),
                      topRight: Radius.circular(30),
                    ),
                  ),
                  child: FadeTransition(
                    opacity: _fadeAnimation,
                    child: SlideTransition(
                      position: _slideAnimation,
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(24.0),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              SizedBox(height: AppSpacing.xl),

                              // Content based on state
                              if (!_emailSent) ...[
                                ForgotPasswordHeader(
                                    isIndonesian: isIndonesian),
                                const SizedBox(height: 40),
                                ForgotPasswordForm(
                                  emailController: _emailController,
                                  isIndonesian: isIndonesian,
                                ),
                                SizedBox(height: AppSpacing.xxxl),
                                ForgotPasswordButton(
                                  isLoading: _isLoading,
                                  onPressed: _sendResetEmail,
                                  buttonText: isIndonesian
                                      ? 'Kirim Link Reset'
                                      : 'Send Reset Link',
                                ),
                              ] else ...[
                                ForgotPasswordSuccess(
                                  email: _emailController.text,
                                  isIndonesian: isIndonesian,
                                ),
                                const SizedBox(height: 40),
                                ForgotPasswordButton(
                                  isLoading: false,
                                  onPressed: () => Navigator.pop(context),
                                  buttonText: isIndonesian
                                      ? 'Kembali ke Login'
                                      : 'Back to Login',
                                ),
                              ],

                              SizedBox(height: AppSpacing.xxl),

                              // Back to Login Link
                              if (!_emailSent)
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: Text(
                                    isIndonesian
                                        ? 'Kembali ke Login'
                                        : 'Back to Login',
                                    style: const TextStyle(
                                      color: AppColors.primary,
                                      fontWeight: AppTypography.semiBold,
                                      fontSize: AppTypography.titleSmall,
                                    ),
                                  ),
                                ),

                              const SizedBox(height: 40),

                              // Info Box
                              Container(
                                padding: const EdgeInsets.all(AppSpacing.lg),
                                decoration: BoxDecoration(
                                  color: Colors.green[50],
                                  borderRadius: AppSpacing.roundedMd,
                                  border: Border.all(
                                    color: Colors.green[100]!,
                                    width: 1,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.info_outline_rounded,
                                      color: Colors.green[700],
                                      size: AppSpacing.iconMd,
                                    ),
                                    SizedBox(width: AppSpacing.md),
                                    Expanded(
                                      child: Text(
                                        isIndonesian
                                            ? 'Jika tidak menerima email, cek folder spam atau kirim ulang setelah beberapa menit'
                                            : 'If you don\'t receive the email, check your spam folder or resend after a few minutes',
                                        style: TextStyle(
                                          fontSize: AppTypography.labelMedium,
                                          color: Colors.green[900],
                                          height: 1.4,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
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
}
