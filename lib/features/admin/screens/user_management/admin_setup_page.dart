import 'package:flutter/material.dart';
import '../../../../utils/create_admin.dart';
import '../../../../core/services/services_exports.dart';
import 'package:lpkzkyh/core/constants/constants.dart';

/// Halaman untuk setup admin pertama
/// PENTING: Hapus route ke halaman ini setelah admin dibuat!
class AdminSetupPage extends StatefulWidget {
  const AdminSetupPage({super.key});

  @override
  State<AdminSetupPage> createState() => _AdminSetupPageState();
}

class _AdminSetupPageState extends State<AdminSetupPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _createAdminScript = CreateAdminScript();
  final _authService = AuthService();

  bool _isLoading = false;
  String _message = '';
  bool _isSuccess = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _createAdmin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _message = '';
    });

    try {
      await _createAdminScript.createAdminWithEmail(
        email: _emailController.text.trim(),
        password: _passwordController.text,
        displayName: _nameController.text.trim(),
        phoneNumber: _phoneController.text.trim(),
        address: _addressController.text.trim(),
      );

      setState(() {
        _isSuccess = true;
        _message = 'Admin berhasil dibuat! Silakan logout dan login kembali.';
      });
    } catch (e) {
      setState(() {
        _isSuccess = false;
        _message = 'Error: $e';
      });
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _upgradeCurrentUser() async {
    setState(() {
      _isLoading = true;
      _message = '';
    });

    try {
      final user = _authService.currentUser;
      if (user == null) {
        throw Exception('Tidak ada user yang login');
      }

      await _createAdminScript.upgradeUserToAdminByUid(user.uid);

      setState(() {
        _isSuccess = true;
        _message =
            'User berhasil di-upgrade ke admin! Silakan logout dan login kembali.';
      });
    } catch (e) {
      setState(() {
        _isSuccess = false;
        _message = 'Error: $e';
      });
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _showCurrentUserInfo() async {
    setState(() => _isLoading = true);
    await _createAdminScript.getCurrentUserInfo();
    setState(() => _isLoading = false);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Check console/log untuk melihat info user'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundGrey,
      appBar: AppBar(
        title: const Text('Admin Setup'),
        backgroundColor: AppColors.primary,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Warning Card
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: Colors.orange[50],
                borderRadius: AppSpacing.roundedMd,
                border: Border.all(color: Colors.orange[300]!),
              ),
              child: Row(
                children: [
                  Icon(Icons.warning_amber_rounded,
                      color: Colors.orange[700], size: 32),
                  SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'PENTING!',
                          style: TextStyle(
                            fontSize: AppTypography.titleLarge,
                            fontWeight: AppTypography.bold,
                            color: Colors.orange[900],
                          ),
                        ),
                        SizedBox(height: AppSpacing.xs),
                        Text(
                          'Halaman ini hanya untuk setup admin pertama. Hapus route ke halaman ini setelah selesai!',
                          style: TextStyle(
                            fontSize: AppTypography.bodySmall,
                            color: Colors.orange[800],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: AppSpacing.xxl),

            // Option 1: Create New Admin
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: AppSpacing.roundedMd,
              ),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Opsi 1: Buat Admin Baru',
                        style: TextStyle(
                          fontSize: AppTypography.headlineSmall,
                          fontWeight: AppTypography.bold,
                        ),
                      ),
                      SizedBox(height: AppSpacing.lg),

                      // Email
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: InputDecoration(
                          labelText: 'Email Admin',
                          prefixIcon: const Icon(Icons.email),
                          border: OutlineInputBorder(
                            borderRadius: AppSpacing.roundedSm,
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Email tidak boleh kosong';
                          }
                          if (!value.contains('@')) {
                            return 'Format email tidak valid';
                          }
                          return null;
                        },
                      ),
                      SizedBox(height: AppSpacing.md),

                      // Password
                      TextFormField(
                        controller: _passwordController,
                        obscureText: true,
                        decoration: InputDecoration(
                          labelText: 'Password',
                          prefixIcon: const Icon(Icons.lock),
                          border: OutlineInputBorder(
                            borderRadius: AppSpacing.roundedSm,
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Password tidak boleh kosong';
                          }
                          if (value.length < 6) {
                            return 'Password minimal 6 karakter';
                          }
                          return null;
                        },
                      ),
                      SizedBox(height: AppSpacing.md),

                      // Name
                      TextFormField(
                        controller: _nameController,
                        decoration: InputDecoration(
                          labelText: 'Nama Lengkap',
                          prefixIcon: const Icon(Icons.person),
                          border: OutlineInputBorder(
                            borderRadius: AppSpacing.roundedSm,
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Nama tidak boleh kosong';
                          }
                          return null;
                        },
                      ),
                      SizedBox(height: AppSpacing.md),

                      // Phone (optional)
                      TextFormField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        decoration: InputDecoration(
                          labelText: 'No. Telepon (opsional)',
                          prefixIcon: const Icon(Icons.phone),
                          border: OutlineInputBorder(
                            borderRadius: AppSpacing.roundedSm,
                          ),
                        ),
                      ),
                      SizedBox(height: AppSpacing.md),

                      // Address (optional)
                      TextFormField(
                        controller: _addressController,
                        maxLines: 2,
                        decoration: InputDecoration(
                          labelText: 'Alamat (opsional)',
                          prefixIcon: const Icon(Icons.location_on),
                          border: OutlineInputBorder(
                            borderRadius: AppSpacing.roundedSm,
                          ),
                        ),
                      ),
                      SizedBox(height: AppSpacing.lg),

                      // Create Button
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _createAdmin,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            shape: RoundedRectangleBorder(
                              borderRadius: AppSpacing.roundedSm,
                            ),
                          ),
                          child: _isLoading
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                        Colors.white),
                                  ),
                                )
                              : const Text(
                                  'Buat Admin',
                                  style: TextStyle(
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
            ),
            SizedBox(height: AppSpacing.xxl),

            // Option 2: Upgrade Current User
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: AppSpacing.roundedMd,
              ),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Opsi 2: Upgrade User yang Sedang Login',
                      style: TextStyle(
                        fontSize: AppTypography.headlineSmall,
                        fontWeight: AppTypography.bold,
                      ),
                    ),
                    SizedBox(height: AppSpacing.sm),
                    Text(
                      'Jadikan user yang sedang login sebagai admin',
                      style: TextStyle(
                        fontSize: AppTypography.titleSmall,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    SizedBox(height: AppSpacing.lg),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _isLoading ? null : _showCurrentUserInfo,
                            icon: const Icon(Icons.info_outline),
                            label: const Text('Lihat Info User'),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                          ),
                        ),
                        SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: _isLoading ? null : _upgradeCurrentUser,
                            icon: const Icon(Icons.admin_panel_settings),
                            label: const Text('Upgrade ke Admin'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Message
            if (_message.isNotEmpty) ...[
              SizedBox(height: AppSpacing.xxl),
              Container(
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: _isSuccess ? Colors.green[50] : Colors.red[50],
                  borderRadius: AppSpacing.roundedMd,
                  border: Border.all(
                    color: _isSuccess ? Colors.green[300]! : Colors.red[300]!,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      _isSuccess ? Icons.check_circle : Icons.error,
                      color: _isSuccess ? Colors.green[700] : Colors.red[700],
                    ),
                    SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Text(
                        _message,
                        style: TextStyle(
                          color:
                              _isSuccess ? Colors.green[900] : Colors.red[900],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
