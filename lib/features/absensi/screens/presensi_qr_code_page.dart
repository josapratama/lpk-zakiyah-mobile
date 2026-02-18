import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

// Core
import '../../../core/services/attendance_service.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/models/attendance_model.dart';

class PresensiQRCodePage extends StatefulWidget {
  const PresensiQRCodePage({super.key});

  @override
  State<PresensiQRCodePage> createState() => _PresensiQRCodePageState();
}

class _PresensiQRCodePageState extends State<PresensiQRCodePage> {
  final AttendanceService _attendanceService = AttendanceService();
  final AuthService _authService = AuthService();
  bool _hasCheckedIn = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _checkTodayAttendance();
  }

  Future<void> _checkTodayAttendance() async {
    final user = _authService.currentUser;
    if (user != null) {
      final hasCheckedIn = await _attendanceService.hasCheckedInToday(user.uid);
      setState(() {
        _hasCheckedIn = hasCheckedIn;
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('Presensi QR Code'),
        backgroundColor: const Color.fromARGB(255, 130, 160, 130),
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  // Status Card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: _hasCheckedIn
                            ? [Colors.green, Colors.green.shade700]
                            : [
                                const Color.fromARGB(255, 130, 160, 130),
                                const Color.fromARGB(255, 100, 140, 100)
                              ],
                      ),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Icon(
                          _hasCheckedIn
                              ? Iconsax.tick_circle5
                              : Iconsax.scan_barcode,
                          size: 80,
                          color: Colors.white,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _hasCheckedIn
                              ? 'Anda Sudah Absen Hari Ini'
                              : 'Belum Absen',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _hasCheckedIn
                              ? 'Terima kasih sudah melakukan presensi'
                              : 'Scan QR Code untuk melakukan presensi',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 30),

                  // QR Code Image
                  if (!_hasCheckedIn)
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Image.asset(
                            'assets/qr_code.png',
                            width: 200,
                            height: 200,
                          ),
                          const SizedBox(height: 20),
                          const Text(
                            'Arahkan kamera ke QR Code',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),

                  const SizedBox(height: 20),

                  // Scan Button
                  if (!_hasCheckedIn)
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton.icon(
                        onPressed: () => _openScanner(),
                        icon: const Icon(Iconsax.scan_barcode, size: 24),
                        label: const Text(
                          'Scan QR Code',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              const Color.fromARGB(255, 130, 160, 130),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 2,
                        ),
                      ),
                    ),

                  const SizedBox(height: 20),

                  // Attendance History
                  _buildAttendanceHistory(),
                ],
              ),
            ),
    );
  }

  Widget _buildAttendanceHistory() {
    final user = _authService.currentUser;
    if (user == null) return const SizedBox();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Riwayat Absensi',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          StreamBuilder<List<AttendanceModel>>(
            stream: _attendanceService.getUserAttendance(user.uid),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Text('Belum ada riwayat absensi'),
                  ),
                );
              }

              final attendances = snapshot.data!.take(5).toList();

              return ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: attendances.length,
                separatorBuilder: (context, index) => const Divider(),
                itemBuilder: (context, index) {
                  final attendance = attendances[index];
                  return _buildAttendanceItem(attendance);
                },
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildAttendanceItem(AttendanceModel attendance) {
    Color statusColor;
    IconData statusIcon;

    switch (attendance.status) {
      case 'hadir':
        statusColor = Colors.green;
        statusIcon = Iconsax.tick_circle;
        break;
      case 'terlambat':
        statusColor = Colors.orange;
        statusIcon = Iconsax.clock;
        break;
      case 'izin':
        statusColor = Colors.blue;
        statusIcon = Iconsax.document_text;
        break;
      case 'sakit':
        statusColor = Colors.red;
        statusIcon = Iconsax.health;
        break;
      default:
        statusColor = Colors.grey;
        statusIcon = Iconsax.info_circle;
    }

    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: statusColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(statusIcon, color: statusColor, size: 24),
      ),
      title: Text(
        attendance.status.toUpperCase(),
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: statusColor,
        ),
      ),
      subtitle: Text(
        '${attendance.checkInTime.day}/${attendance.checkInTime.month}/${attendance.checkInTime.year} - ${attendance.checkInTime.hour}:${attendance.checkInTime.minute.toString().padLeft(2, '0')}',
        style: const TextStyle(fontSize: 12),
      ),
    );
  }

  void _openScanner() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => QRScannerPage(
          onScanSuccess: (code) => _handleQRCode(code),
        ),
      ),
    );
  }

  Future<void> _handleQRCode(String code) async {
    try {
      // Validate QR Code
      final qrCode = await _attendanceService.getQRCodeByCode(code);

      if (qrCode == null) {
        _showError('QR Code tidak valid');
        return;
      }

      if (!qrCode.isValid()) {
        _showError('QR Code sudah tidak berlaku');
        return;
      }

      // Check in
      final user = _authService.currentUser;
      if (user == null) {
        _showError('Silakan login terlebih dahulu');
        return;
      }

      await _attendanceService.checkIn(
        userId: user.uid,
        userName: user.displayName ?? user.email ?? 'User',
        userEmail: user.email ?? '',
        qrCodeId: qrCode.id,
      );

      setState(() => _hasCheckedIn = true);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Presensi berhasil!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      _showError(e.toString());
    }
  }

  void _showError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}

// QR Scanner Page
class QRScannerPage extends StatefulWidget {
  final Function(String) onScanSuccess;

  const QRScannerPage({super.key, required this.onScanSuccess});

  @override
  State<QRScannerPage> createState() => _QRScannerPageState();
}

class _QRScannerPageState extends State<QRScannerPage> {
  final MobileScannerController cameraController = MobileScannerController();
  bool _isProcessing = false;
  bool _torchOn = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan QR Code'),
        backgroundColor: const Color.fromARGB(255, 130, 160, 130),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: Icon(
              _torchOn ? Icons.flash_on : Icons.flash_off,
              color: _torchOn ? Colors.yellow : Colors.grey,
            ),
            onPressed: () {
              setState(() => _torchOn = !_torchOn);
              cameraController.toggleTorch();
            },
          ),
          IconButton(
            icon: const Icon(Icons.cameraswitch),
            onPressed: () => cameraController.switchCamera(),
          ),
        ],
      ),
      body: Stack(
        children: [
          MobileScanner(
            controller: cameraController,
            onDetect: (capture) {
              if (_isProcessing) return;

              final List<Barcode> barcodes = capture.barcodes;
              for (final barcode in barcodes) {
                if (barcode.rawValue != null) {
                  setState(() => _isProcessing = true);
                  widget.onScanSuccess(barcode.rawValue!);
                  Navigator.pop(context);
                  return;
                }
              }
            },
          ),
          // Overlay
          Center(
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.white, width: 3),
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          // Instructions
          Positioned(
            bottom: 50,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(16),
              margin: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'Arahkan kamera ke QR Code untuk melakukan presensi',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    cameraController.dispose();
    super.dispose();
  }
}
