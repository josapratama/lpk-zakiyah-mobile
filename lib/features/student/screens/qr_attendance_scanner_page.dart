import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:iconsax/iconsax.dart';
import '../../../core/services/services_exports.dart';
import '../../../core/services/qr/class_qr_service.dart';
import '../../../core/services/attendance/attendance_service.dart';
import 'package:lpkzkyh/core/constants/constants.dart';

class QRAttendanceScannerPage extends StatefulWidget {
  const QRAttendanceScannerPage({super.key});

  @override
  State<QRAttendanceScannerPage> createState() =>
      _QRAttendanceScannerPageState();
}

class _QRAttendanceScannerPageState extends State<QRAttendanceScannerPage> {
  final MobileScannerController _controller = MobileScannerController();
  final _authService = AuthService();
  final _qrService = ClassQRService();
  final _attendanceService = AttendanceService();

  bool _isProcessing = false;
  bool _hasScanned = false;
  bool _torchEnabled = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text(
          'Scan QR Presensi',
          style: TextStyle(
            fontWeight: AppTypography.bold,
            color: AppColors.cardBackground,
          ),
        ),
        backgroundColor: Colors.black,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.cardBackground),
        actions: [
          IconButton(
            icon: Icon(
              _torchEnabled ? Icons.flash_on : Icons.flash_off,
              color: _torchEnabled ? Colors.yellow : Colors.grey,
            ),
            onPressed: () {
              setState(() => _torchEnabled = !_torchEnabled);
              _controller.toggleTorch();
            },
          ),
          IconButton(
            icon: const Icon(Icons.cameraswitch),
            onPressed: () => _controller.switchCamera(),
          ),
        ],
      ),
      body: Stack(
        children: [
          // Camera Scanner
          MobileScanner(
            controller: _controller,
            onDetect: (capture) {
              if (_isProcessing || _hasScanned) return;

              final List<Barcode> barcodes = capture.barcodes;
              for (final barcode in barcodes) {
                if (barcode.rawValue != null) {
                  _handleQRCode(barcode.rawValue!);
                  break;
                }
              }
            },
          ),

          // Scan Frame Overlay
          Center(
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                border: Border.all(
                  color: AppColors.cardBackground,
                  width: 3,
                ),
                borderRadius: AppSpacing.roundedMd,
              ),
              child: Stack(
                children: [
                  // Corner decorations
                  Positioned(
                    top: 0,
                    left: 0,
                    child: Container(
                      width: 30,
                      height: 30,
                      decoration: const BoxDecoration(
                        border: Border(
                          top: BorderSide(color: Colors.green, width: 5),
                          left: BorderSide(color: Colors.green, width: 5),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 0,
                    right: 0,
                    child: Container(
                      width: 30,
                      height: 30,
                      decoration: const BoxDecoration(
                        border: Border(
                          top: BorderSide(color: Colors.green, width: 5),
                          right: BorderSide(color: Colors.green, width: 5),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    left: 0,
                    child: Container(
                      width: 30,
                      height: 30,
                      decoration: const BoxDecoration(
                        border: Border(
                          bottom: BorderSide(color: Colors.green, width: 5),
                          left: BorderSide(color: Colors.green, width: 5),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      width: 30,
                      height: 30,
                      decoration: const BoxDecoration(
                        border: Border(
                          bottom: BorderSide(color: Colors.green, width: 5),
                          right: BorderSide(color: Colors.green, width: 5),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Instructions
          Positioned(
            bottom: 100,
            left: 0,
            right: 0,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 32),
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.7),
                borderRadius: AppSpacing.roundedMd,
              ),
              child: const Column(
                children: [
                  Icon(Iconsax.scan_barcode, color: AppColors.cardBackground, size: 32),
                  SizedBox(height: AppSpacing.sm),
                  Text(
                    'Arahkan kamera ke QR Code',
                    style: TextStyle(
                      color: AppColors.cardBackground,
                      fontSize: AppTypography.titleLarge,
                      fontWeight: AppTypography.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: AppSpacing.xs),
                  Text(
                    'QR code akan terdeteksi otomatis',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: AppTypography.titleSmall,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),

          // Loading Overlay
          if (_isProcessing)
            Container(
              color: Colors.black.withValues(alpha: 0.7),
              child: const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(color: AppColors.cardBackground),
                    SizedBox(height: AppSpacing.lg),
                    Text(
                      'Memproses...',
                      style: TextStyle(
                        color: AppColors.cardBackground,
                        fontSize: AppTypography.titleLarge,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _handleQRCode(String qrData) async {
    setState(() {
      _isProcessing = true;
      _hasScanned = true;
    });

    try {
      // Validate QR code
      final validation = await _qrService.validateQRCode(qrData);

      if (!validation['valid']) {
        _showErrorDialog(
          'QR Code Tidak Valid',
          validation['message'] ?? 'QR code tidak dapat digunakan',
        );
        return;
      }

      // Get user
      final user = _authService.currentUser;
      if (user == null) {
        _showErrorDialog('Error', 'User tidak ditemukan');
        return;
      }

      // Check if already attended
      final hasAttended = await _attendanceService.hasCheckedInToday(user.uid);
      if (hasAttended) {
        _showErrorDialog(
          'Sudah Presensi',
          'Anda sudah melakukan presensi hari ini',
        );
        return;
      }

      // Record attendance
      await _attendanceService.recordClassAttendance(
        userId: user.uid,
        userName: user.displayName ?? user.email ?? 'Student',
        userEmail: user.email ?? '',
        classId: validation['classId'],
        className: validation['className'],
        qrCodeId: validation['qrCodeId'],
        classDate: validation['classDate'],
      );

      // Show success
      _showSuccessDialog(
        'Presensi Berhasil!',
        'Presensi untuk ${validation['className']} berhasil dicatat',
      );
    } catch (e) {
      _showErrorDialog('Error', 'Gagal memproses QR code: $e');
    } finally {
      setState(() => _isProcessing = false);
    }
  }

  void _showSuccessDialog(String title, String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: AppSpacing.roundedLg),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: const BoxDecoration(
                color: Colors.green,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Iconsax.tick_circle,
                color: AppColors.cardBackground,
                size: AppSpacing.iconXxl,
              ),
            ),
            SizedBox(height: AppSpacing.lg),
            Text(
              title,
              style: const TextStyle(
                fontSize: AppTypography.headlineMedium,
                fontWeight: AppTypography.bold,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: AppSpacing.sm),
            Text(
              message,
              style: TextStyle(
                fontSize: AppTypography.titleSmall,
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.pop(context); // Close dialog
                Navigator.pop(context); // Close scanner
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.all(AppSpacing.lg),
                shape: RoundedRectangleBorder(
                  borderRadius: AppSpacing.roundedSm,
                ),
              ),
              child: const Text('OK'),
            ),
          ),
        ],
      ),
    );
  }

  void _showErrorDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: AppSpacing.roundedLg),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: const BoxDecoration(
                color: Colors.red,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Iconsax.close_circle,
                color: AppColors.cardBackground,
                size: AppSpacing.iconXxl,
              ),
            ),
            SizedBox(height: AppSpacing.lg),
            Text(
              title,
              style: const TextStyle(
                fontSize: AppTypography.headlineMedium,
                fontWeight: AppTypography.bold,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: AppSpacing.sm),
            Text(
              message,
              style: TextStyle(
                fontSize: AppTypography.titleSmall,
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                setState(() => _hasScanned = false);
                _controller.start();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.all(AppSpacing.lg),
                shape: RoundedRectangleBorder(
                  borderRadius: AppSpacing.roundedSm,
                ),
              ),
              child: const Text('Coba Lagi'),
            ),
          ),
        ],
      ),
    );
  }
}
