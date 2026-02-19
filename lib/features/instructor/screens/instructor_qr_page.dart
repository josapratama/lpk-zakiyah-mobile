import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';
import '../../../core/services/services_exports.dart';
import '../../../core/models/class_qr_code_model.dart';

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
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          'QR Code Kelas',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: const Color.fromARGB(255, 130, 160, 130),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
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
          Icon(Icons.qr_code_2, size: 80, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'Belum ada kelas',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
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
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Class Selector
          _buildClassSelector(),
          const SizedBox(height: 24),

          // QR Code Card
          if (qrCode != null) ...[
            _buildQRCodeCard(qrCode),
            const SizedBox(height: 16),
            _buildQRInfo(qrCode),
          ] else
            _buildNoQRCard(),
        ],
      ),
    );
  }

  Widget _buildClassSelector() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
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
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _selectedClassId,
            decoration: InputDecoration(
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              filled: true,
              fillColor: Colors.grey[50],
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
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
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
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              isValid
                  ? 'AKTIF'
                  : isExpired
                      ? 'KADALUARSA'
                      : 'BELUM AKTIF',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 24),

          // QR Code
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey[300]!, width: 2),
            ),
            child: QrImageView(
              data: qrCode.qrCodeData,
              version: QrVersions.auto,
              size: 250,
              backgroundColor: Colors.white,
            ),
          ),
          const SizedBox(height: 16),

          // Class Name
          Text(
            qrCode.className,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),

          // Date
          Text(
            DateFormat('EEEE, dd MMMM yyyy', 'id_ID').format(qrCode.classDate),
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQRInfo(ClassQRCodeModel qrCode) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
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
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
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
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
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
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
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
          Icon(Icons.qr_code_scanner, size: 80, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'Belum Ada QR Code',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.grey[700],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'QR code untuk kelas ini belum dibuat untuk hari ini.',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.orange[50],
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.orange[200]!),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.info_outline,
                        size: 20, color: Colors.orange[700]),
                    const SizedBox(width: 8),
                    Text(
                      'Kemungkinan Penyebab:',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Colors.orange[900],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '• Belum ada recurring schedule untuk hari ini\n'
                  '• QR code belum di-generate oleh admin\n'
                  '• Auto-generate QR belum diaktifkan\n'
                  '• Tanggal di luar periode valid schedule',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.orange[900],
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () {
              // Refresh data
              _loadInstructorClasses();
            },
            icon: const Icon(Icons.refresh),
            label: const Text('Refresh'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color.fromARGB(255, 130, 160, 130),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 12,
              ),
            ),
          ),
          const SizedBox(height: 8),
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
