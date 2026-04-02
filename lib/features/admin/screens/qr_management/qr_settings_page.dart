import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import '../../../../core/services/qr/class_qr_service.dart';
import '../../../../core/services/services_exports.dart';
import 'package:lpkzkyh/core/constants/constants.dart';

class QRSettingsPage extends StatefulWidget {
  const QRSettingsPage({super.key});

  @override
  State<QRSettingsPage> createState() => _QRSettingsPageState();
}

class _QRSettingsPageState extends State<QRSettingsPage> {
  final _qrService = ClassQRService();
  final _authService = AuthService();
  final _formKey = GlobalKey<FormState>();

  bool _isLoading = true;
  bool _isSaving = false;

  late TextEditingController _bufferBeforeController;
  late TextEditingController _bufferAfterController;
  bool _autoGenerate = true;

  @override
  void initState() {
    super.initState();
    _bufferBeforeController = TextEditingController();
    _bufferAfterController = TextEditingController();
    _loadSettings();
  }

  @override
  void dispose() {
    _bufferBeforeController.dispose();
    _bufferAfterController.dispose();
    super.dispose();
  }

  Future<void> _loadSettings() async {
    try {
      final settings = await _qrService.getQRSettings();
      setState(() {
        _bufferBeforeController.text = settings.bufferMinutesBefore.toString();
        _bufferAfterController.text = settings.bufferMinutesAfter.toString();
        _autoGenerate = settings.autoGenerate;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal memuat pengaturan: $e')),
        );
      }
    }
  }

  Future<void> _saveSettings() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      final user = _authService.currentUser;
      if (user == null) throw Exception('User not logged in');

      await _qrService.updateQRSettings(
        bufferMinutesBefore: int.parse(_bufferBeforeController.text),
        bufferMinutesAfter: int.parse(_bufferAfterController.text),
        autoGenerate: _autoGenerate,
        updatedBy: user.uid,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Pengaturan berhasil disimpan'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menyimpan: $e')),
        );
      }
    } finally {
      setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundGrey,
      appBar: AppBar(
        title: const Text(
          'QR Code Settings',
          style: TextStyle(
            fontWeight: AppTypography.bold,
            color: AppColors.cardBackground,
          ),
        ),
        backgroundColor: AppColors.primary,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.cardBackground),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.lg),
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
                        border: Border.all(color: Colors.blue[100]!),
                      ),
                      child: Row(
                        children: [
                          Icon(Iconsax.info_circle, color: Colors.blue[700]),
                          SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Text(
                              'QR Code akan dibuat otomatis untuk setiap kelas berdasarkan jadwal',
                              style: TextStyle(
                                fontSize: AppTypography.bodySmall,
                                color: Colors.blue[900],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: AppSpacing.xxl),

                    // Auto Generate Toggle
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      decoration: BoxDecoration(
                        color: AppColors.cardBackground,
                        borderRadius: AppSpacing.roundedMd,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.1),
                              borderRadius: AppSpacing.roundedSm,
                            ),
                            child: const Icon(
                              Iconsax.autobrightness,
                              color: AppColors.primary,
                            ),
                          ),
                          SizedBox(width: AppSpacing.lg),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Auto Generate QR Code',
                                  style: TextStyle(
                                    fontSize: AppTypography.titleLarge,
                                    fontWeight: AppTypography.bold,
                                  ),
                                ),
                                SizedBox(height: AppSpacing.xs),
                                Text(
                                  'Buat QR code otomatis untuk kelas',
                                  style: TextStyle(
                                    fontSize: AppTypography.labelMedium,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Switch(
                            value: _autoGenerate,
                            onChanged: (value) {
                              setState(() => _autoGenerate = value);
                            },
                            activeColor: AppColors.primary,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: AppSpacing.lg),

                    // Buffer Before
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      decoration: BoxDecoration(
                        color: AppColors.cardBackground,
                        borderRadius: AppSpacing.roundedMd,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: Colors.green.withValues(alpha: 0.1),
                                  borderRadius: AppSpacing.roundedSm,
                                ),
                                child: const Icon(
                                  Iconsax.timer_start,
                                  color: Colors.green,
                                ),
                              ),
                              SizedBox(width: AppSpacing.lg),
                              const Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Buffer Sebelum Kelas',
                                      style: TextStyle(
                                        fontSize: AppTypography.titleLarge,
                                        fontWeight: AppTypography.bold,
                                      ),
                                    ),
                                    SizedBox(height: AppSpacing.xs),
                                    Text(
                                      'QR code aktif sebelum kelas dimulai',
                                      style: TextStyle(
                                        fontSize: AppTypography.labelMedium,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: AppSpacing.lg),
                          TextFormField(
                            controller: _bufferBeforeController,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: 'Menit sebelum kelas',
                              hintText: 'Contoh: 30',
                              suffixText: 'menit',
                              border: OutlineInputBorder(
                                borderRadius: AppSpacing.roundedSm,
                              ),
                              filled: true,
                              fillColor: AppColors.backgroundGrey,
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Wajib diisi';
                              }
                              final number = int.tryParse(value);
                              if (number == null || number < 0) {
                                return 'Harus angka positif';
                              }
                              return null;
                            },
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: AppSpacing.lg),

                    // Buffer After
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      decoration: BoxDecoration(
                        color: AppColors.cardBackground,
                        borderRadius: AppSpacing.roundedMd,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: Colors.orange.withValues(alpha: 0.1),
                                  borderRadius: AppSpacing.roundedSm,
                                ),
                                child: const Icon(
                                  Iconsax.timer_pause,
                                  color: Colors.orange,
                                ),
                              ),
                              SizedBox(width: AppSpacing.lg),
                              const Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Buffer Setelah Kelas',
                                      style: TextStyle(
                                        fontSize: AppTypography.titleLarge,
                                        fontWeight: AppTypography.bold,
                                      ),
                                    ),
                                    SizedBox(height: AppSpacing.xs),
                                    Text(
                                      'QR code aktif setelah kelas selesai',
                                      style: TextStyle(
                                        fontSize: AppTypography.labelMedium,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: AppSpacing.lg),
                          TextFormField(
                            controller: _bufferAfterController,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: 'Menit setelah kelas',
                              hintText: 'Contoh: 0',
                              suffixText: 'menit',
                              border: OutlineInputBorder(
                                borderRadius: AppSpacing.roundedSm,
                              ),
                              filled: true,
                              fillColor: AppColors.backgroundGrey,
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Wajib diisi';
                              }
                              final number = int.tryParse(value);
                              if (number == null || number < 0) {
                                return 'Harus angka positif';
                              }
                              return null;
                            },
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: AppSpacing.xxl),

                    // Example Card
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      decoration: BoxDecoration(
                        color: Colors.green[50],
                        borderRadius: AppSpacing.roundedMd,
                        border: Border.all(color: Colors.green[100]!),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Iconsax.lamp_on, color: Colors.green[700]),
                              SizedBox(width: AppSpacing.md),
                              Text(
                                'Contoh',
                                style: TextStyle(
                                  fontSize: AppTypography.titleLarge,
                                  fontWeight: AppTypography.bold,
                                  color: Colors.green[900],
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: AppSpacing.md),
                          Text(
                            'Jika kelas dimulai jam 08:00 dan selesai jam 10:00:\n'
                            '• Buffer 30 menit sebelum = QR aktif dari 07:30\n'
                            '• Buffer 0 menit setelah = QR aktif sampai 10:00\n'
                            '• QR code berlaku: 07:30 - 10:00',
                            style: TextStyle(
                              fontSize: AppTypography.bodySmall,
                              color: Colors.green[900],
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: AppSpacing.xxl),

                    // Save Button
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _isSaving ? null : _saveSettings,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: AppSpacing.roundedMd,
                          ),
                          elevation: 0,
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
                            : const Text(
                                'Simpan Pengaturan',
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
    );
  }
}
