import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';
import '../../../core/services/services_exports.dart';
import '../../../core/models/class_qr_code_model.dart';
import 'package:lpkzkyh/core/constants/constants.dart';

class InstructorQRPage extends StatefulWidget {
  const InstructorQRPage({super.key});

  @override
  State<InstructorQRPage> createState() => _InstructorQRPageState();
}

class _InstructorQRPageState extends State<InstructorQRPage> {
  final _authService = AuthService();
  final _classService = ClassService();
  final _qrService = ClassQRService();

  bool _isLoading = true;
  List<Map<String, dynamic>> _classesWithQR = [];
  String? _selectedClassId;

  @override
  void initState() {
    super.initState();
    _loadInstructorClasses();
  }

  Future<void> _loadInstructorClasses() async {
    try {
      final user = _authService.currentUser;
      if (user == null) return;

      final classes = await _classService.getInstructorClasses(user.uid);

      // Get today's QR codes for each class
      final classesWithQR = <Map<String, dynamic>>[];
      for (var classItem in classes) {
        final qrCode = await _qrService.getActiveQRCodeForClass(
          classItem.id,
          DateTime.now(),
        );

        classesWithQR.add({
          'class': classItem,
          'qrCode': qrCode,
        });

        // Debug: Print QR code status
        debugPrint(
            'Class: ${classItem.name}, QR Code: ${qrCode != null ? "Found" : "Not Found"}');
        if (qrCode != null) {
          debugPrint(
              'QR Valid: ${qrCode.isValid}, Expired: ${qrCode.isExpired}');
          debugPrint('QR Date: ${qrCode.classDate}');
        }
      }

      setState(() {
        _classesWithQR = classesWithQR;
        _isLoading = false;
        if (classesWithQR.isNotEmpty) {
          _selectedClassId = classesWithQR.first['class'].id;
        }
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal memuat data: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundGrey,
      appBar: AppBar(
        title: const Text(
          'QR Code Kelas',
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
          : _classesWithQR.isEmpty
              ? _buildEmptyState()
              : _buildContent(),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.qr_code_2, size: 80, color: AppColors.border),
          SizedBox(height: AppSpacing.lg),
          Text(
            'Belum ada kelas',
            style: TextStyle(
              fontSize: AppTypography.headlineSmall,
              color: AppColors.textSecondary,
              fontWeight: AppTypography.medium,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    final selectedClass = _classesWithQR.firstWhere(
      (item) => item['class'].id == _selectedClassId,
      orElse: () => _classesWithQR.first,
    );

    final qrCode = selectedClass['qrCode'] as ClassQRCodeModel?;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Class Selector
          _buildClassSelector(),
          SizedBox(height: AppSpacing.xxl),

          // QR Code Card
          if (qrCode != null) ...[
            _buildQRCodeCard(qrCode),
            SizedBox(height: AppSpacing.lg),
            _buildQRInfo(qrCode),
          ] else
            _buildNoQRCard(),
        ],
      ),
    );
  }

  Widget _buildClassSelector() {
    return Container(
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
          const Text(
            'Pilih Kelas',
            style: TextStyle(
              fontSize: AppTypography.titleLarge,
              fontWeight: AppTypography.bold,
            ),
          ),
          SizedBox(height: AppSpacing.md),
          DropdownButtonFormField<String>(
            initialValue: _selectedClassId,
            decoration: InputDecoration(
              border: OutlineInputBorder(
                borderRadius: AppSpacing.roundedSm,
              ),
              filled: true,
              fillColor: AppColors.backgroundGrey,
            ),
            items: _classesWithQR.map((item) {
              final classItem = item['class'];
              return DropdownMenuItem<String>(
                value: classItem.id,
                child: Text(classItem.name),
              );
            }).toList(),
            onChanged: (value) {
              setState(() => _selectedClassId = value);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildQRCodeCard(ClassQRCodeModel qrCode) {
    final isValid = qrCode.isValid;
    final isExpired = qrCode.isExpired;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.xxl),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: AppSpacing.roundedLg,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Status Badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: isValid
                  ? Colors.green
                  : isExpired
                      ? Colors.red
                      : Colors.orange,
              borderRadius: AppSpacing.roundedFull,
            ),
            child: Text(
              isValid
                  ? 'AKTIF'
                  : isExpired
                      ? 'KADALUARSA'
                      : 'BELUM AKTIF',
              style: const TextStyle(
                color: AppColors.cardBackground,
                fontSize: AppTypography.labelMedium,
                fontWeight: AppTypography.bold,
              ),
            ),
          ),
          SizedBox(height: AppSpacing.xxl),

          // QR Code
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: AppColors.cardBackground,
              borderRadius: AppSpacing.roundedMd,
              border: Border.all(color: AppColors.divider!, width: 2),
            ),
            child: QrImageView(
              data: qrCode.qrCodeData,
              version: QrVersions.auto,
              size: 250,
              backgroundColor: AppColors.background,
            ),
          ),
          SizedBox(height: AppSpacing.lg),

          // Class Name
          Text(
            qrCode.className,
            style: const TextStyle(
              fontSize: AppTypography.headlineMedium,
              fontWeight: AppTypography.bold,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: AppSpacing.sm),

          // Date
          Text(
            DateFormat('EEEE, dd MMMM yyyy', 'id_ID').format(qrCode.classDate),
            style: TextStyle(
              fontSize: AppTypography.titleSmall,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQRInfo(ClassQRCodeModel qrCode) {
    return Container(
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
          const Text(
            'Informasi QR Code',
            style: TextStyle(
              fontSize: AppTypography.titleLarge,
              fontWeight: AppTypography.bold,
            ),
          ),
          SizedBox(height: AppSpacing.lg),
          _buildInfoRow(
            icon: Iconsax.timer_start,
            label: 'Waktu Kelas',
            value:
                '${DateFormat('HH:mm').format(qrCode.startTime)} - ${DateFormat('HH:mm').format(qrCode.endTime)}',
            color: Colors.blue,
          ),
          const Divider(height: 24),
          _buildInfoRow(
            icon: Iconsax.clock,
            label: 'QR Aktif Dari',
            value: DateFormat('HH:mm').format(qrCode.qrValidFrom),
            color: Colors.green,
          ),
          const Divider(height: 24),
          _buildInfoRow(
            icon: Iconsax.timer_pause,
            label: 'QR Aktif Sampai',
            value: DateFormat('HH:mm').format(qrCode.qrValidUntil),
            color: Colors.orange,
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(AppSpacing.sm),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: AppSpacing.roundedSm,
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: AppTypography.labelMedium,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: AppTypography.titleLarge,
                  fontWeight: AppTypography.semiBold,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildNoQRCard() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xxl),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: AppSpacing.roundedLg,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(Icons.qr_code_scanner, size: 80, color: AppColors.border),
          SizedBox(height: AppSpacing.lg),
          Text(
            'Belum Ada QR Code',
            style: TextStyle(
              fontSize: AppTypography.headlineSmall,
              fontWeight: AppTypography.bold,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: AppSpacing.sm),
          Text(
            'QR code untuk kelas ini belum dibuat untuk hari ini.',
            style: TextStyle(
              fontSize: AppTypography.titleSmall,
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: AppSpacing.lg),
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: Colors.orange[50],
              borderRadius: AppSpacing.roundedSm,
              border: Border.all(color: Colors.orange[200]!),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.info_outline,
                        size: AppSpacing.iconSm, color: Colors.orange[700]),
                    SizedBox(width: AppSpacing.sm),
                    Text(
                      'Kemungkinan Penyebab:',
                      style: TextStyle(
                        fontSize: AppTypography.bodySmall,
                        fontWeight: AppTypography.bold,
                        color: Colors.orange[900],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: AppSpacing.sm),
                Text(
                  '• Belum ada recurring schedule untuk hari ini\n'
                  '• QR code belum di-generate oleh admin\n'
                  '• Auto-generate QR belum diaktifkan\n'
                  '• Tanggal di luar periode valid schedule',
                  style: TextStyle(
                    fontSize: AppTypography.labelMedium,
                    color: Colors.orange[900],
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: AppSpacing.lg),
          ElevatedButton.icon(
            onPressed: () {
              // Refresh data
              _loadInstructorClasses();
            },
            icon: const Icon(Icons.refresh),
            label: const Text('Refresh'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 12,
              ),
            ),
          ),
          SizedBox(height: AppSpacing.sm),
          TextButton(
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Hubungi Admin'),
                  content: const Text(
                    'Jika QR code tidak muncul:\n\n'
                    '1. Pastikan ada recurring schedule untuk kelas ini\n'
                    '2. Minta admin untuk generate QR code\n'
                    '3. Admin bisa generate di: Admin → QR Code Settings → Generate QR untuk Semua Jadwal',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('OK'),
                    ),
                  ],
                ),
              );
            },
            child: const Text('Bantuan'),
          ),
        ],
      ),
    );
  }
}
