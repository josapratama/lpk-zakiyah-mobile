import 'package:flutter/material.dart';
import '../../../../core/services/services_exports.dart';
import 'qr_debug_page.dart';

class QRSettingsPage extends StatefulWidget {
  const QRSettingsPage({super.key});

  @override
  State<QRSettingsPage> createState() => _QRSettingsPageState();
}

class _QRSettingsPageState extends State<QRSettingsPage> {
  final _qrService = ClassQRService();
  final _scheduleService = RecurringScheduleService();
  final _authService = AuthService();

  bool _isLoading = true;
  bool _isSaving = false;
  bool _isGenerating = false;

  late int _bufferBefore;
  late int _bufferAfter;
  late bool _autoGenerate;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    try {
      final settings = await _qrService.getQRSettings();
      setState(() {
        _bufferBefore = settings.bufferMinutesBefore;
        _bufferAfter = settings.bufferMinutesAfter;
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
    setState(() => _isSaving = true);

    try {
      final user = _authService.currentUser;
      if (user == null) throw Exception('Not logged in');

      await _qrService.updateQRSettings(
        bufferMinutesBefore: _bufferBefore,
        bufferMinutesAfter: _bufferAfter,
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

  Future<void> _generateQRCodesForAllSchedules() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Generate QR Codes'),
        content: const Text(
          'Generate QR codes untuk semua jadwal aktif untuk 2 minggu ke depan?\n\n'
          'Proses ini mungkin memakan waktu beberapa menit.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color.fromARGB(255, 130, 160, 130),
            ),
            child: const Text('Generate'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => _isGenerating = true);

    try {
      // Get all active schedules
      final schedulesSnapshot =
          await _scheduleService.getActiveRecurringSchedules().first;

      final startDate = DateTime.now();
      final endDate = startDate.add(const Duration(days: 14));

      int generatedCount = 0;

      for (var schedule in schedulesSnapshot) {
        await _qrService.autoGenerateQRCodesForSchedule(
          schedule,
          startDate,
          endDate,
        );
        generatedCount++;
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Berhasil generate QR codes untuk $generatedCount jadwal',
            ),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal generate QR codes: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() => _isGenerating = false);
    }
  }

  Future<void> _cleanupExpiredQRCodes() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cleanup QR Codes'),
        content: const Text(
          'Nonaktifkan semua QR codes yang sudah kadaluarsa?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            child: const Text('Cleanup'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await _qrService.cleanupExpiredQRCodes();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('QR codes kadaluarsa berhasil dibersihkan'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal cleanup: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          'QR Code Settings',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: const Color.fromARGB(255, 130, 160, 130),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.bug_report),
            tooltip: 'Debug Info',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const QRDebugPage(),
                ),
              );
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSettingsCard(),
                  const SizedBox(height: 16),
                  _buildActionsCard(),
                  const SizedBox(height: 16),
                  _buildInfoCard(),
                ],
              ),
            ),
    );
  }

  Widget _buildSettingsCard() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Pengaturan QR Code',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),

            // Buffer Before
            const Text(
              'Menit Sebelum Kelas',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Slider(
                    value: _bufferBefore.toDouble(),
                    min: 0,
                    max: 60,
                    divisions: 12,
                    label: '$_bufferBefore menit',
                    activeColor: const Color.fromARGB(255, 130, 160, 130),
                    onChanged: (value) {
                      setState(() => _bufferBefore = value.toInt());
                    },
                  ),
                ),
                SizedBox(
                  width: 60,
                  child: Text(
                    '$_bufferBefore min',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
            Text(
              'QR code akan aktif $_bufferBefore menit sebelum kelas dimulai',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 16),

            // Buffer After
            const Text(
              'Menit Setelah Kelas',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Slider(
                    value: _bufferAfter.toDouble(),
                    min: 0,
                    max: 60,
                    divisions: 12,
                    label: '$_bufferAfter menit',
                    activeColor: const Color.fromARGB(255, 130, 160, 130),
                    onChanged: (value) {
                      setState(() => _bufferAfter = value.toInt());
                    },
                  ),
                ),
                SizedBox(
                  width: 60,
                  child: Text(
                    '$_bufferAfter min',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
            Text(
              'QR code akan tetap aktif $_bufferAfter menit setelah kelas selesai',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 16),

            // Auto Generate
            SwitchListTile(
              title: const Text(
                'Auto Generate QR Code',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: const Text(
                'Otomatis generate QR code saat jadwal dibuat',
              ),
              value: _autoGenerate,
              activeColor: const Color.fromARGB(255, 130, 160, 130),
              onChanged: (value) {
                setState(() => _autoGenerate = value);
              },
            ),
            const SizedBox(height: 16),

            // Save Button
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: _isSaving ? null : _saveSettings,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color.fromARGB(255, 130, 160, 130),
                  foregroundColor: Colors.white,
                ),
                child: _isSaving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text('Simpan Pengaturan'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionsCard() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Aksi Manual',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),

            // Generate All
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed:
                    _isGenerating ? null : _generateQRCodesForAllSchedules,
                icon: _isGenerating
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(Icons.qr_code_2),
                label: const Text('Generate QR untuk Semua Jadwal'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color.fromARGB(255, 130, 160, 130),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.all(16),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Cleanup
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _cleanupExpiredQRCodes,
                icon: const Icon(Icons.cleaning_services),
                label: const Text('Cleanup QR Kadaluarsa'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.orange,
                  side: const BorderSide(color: Colors.orange),
                  padding: const EdgeInsets.all(16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard() {
    return Card(
      elevation: 2,
      color: Colors.blue[50],
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.info_outline, color: Colors.blue[700]),
                const SizedBox(width: 8),
                Text(
                  'Informasi',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue[700],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              '• QR code otomatis dibuat saat recurring schedule dibuat/diupdate\n'
              '• QR code valid sesuai buffer time yang diatur\n'
              '• Generate manual untuk membuat QR 2 minggu ke depan\n'
              '• Cleanup untuk nonaktifkan QR yang sudah lewat',
              style: TextStyle(
                fontSize: 13,
                color: Colors.blue[900],
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
