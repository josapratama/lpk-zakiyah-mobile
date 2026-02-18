import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:intl/intl.dart';
import '../../../core/models/schedule_model.dart';
import '../../../core/services/event_attendance_service.dart';

class EventQRAttendancePage extends StatefulWidget {
  final ScheduleModel schedule;

  const EventQRAttendancePage({super.key, required this.schedule});

  @override
  State<EventQRAttendancePage> createState() => _EventQRAttendancePageState();
}

class _EventQRAttendancePageState extends State<EventQRAttendancePage> {
  final _attendanceService = EventAttendanceService();
  late bool _isQRValid;
  late Map<String, DateTime> _validityRange;

  @override
  void initState() {
    super.initState();
    _isQRValid = _attendanceService.isQRCodeValid(widget.schedule);
    _validityRange = _attendanceService.getQRValidityRange(widget.schedule);
  }

  @override
  Widget build(BuildContext context) {
    // QR data contains full URL for web access
    // Format: https://your-domain.com/attendance?event={scheduleId}
    // For development/testing, use a placeholder URL
    final qrData =
        'https://lpkzakiyah.com/attendance?event=${widget.schedule.id}';
    // Alternative for local testing:
    // final qrData = 'lpkzakiyah://attendance?event=${widget.schedule.id}';

    return Scaffold(
      appBar: AppBar(
        title: const Text('QR Code Attendance'),
        backgroundColor: Colors.purple,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Event Info Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.schedule.title,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      widget.schedule.description,
                      style: TextStyle(color: Colors.grey[700]),
                    ),
                    const Divider(height: 24),
                    _buildInfoRow(
                      Icons.person,
                      'Instructor',
                      widget.schedule.instructor,
                    ),
                    _buildInfoRow(
                      Icons.calendar_today,
                      'Date',
                      DateFormat('EEEE, dd MMMM yyyy')
                          .format(widget.schedule.date),
                    ),
                    _buildInfoRow(
                      Icons.access_time,
                      'Time',
                      '${widget.schedule.startTime} - ${widget.schedule.endTime}',
                    ),
                    _buildInfoRow(
                      Icons.location_on,
                      'Location',
                      widget.schedule.location,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // QR Code Status
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _isQRValid ? Colors.green[50] : Colors.orange[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _isQRValid ? Colors.green : Colors.orange,
                  width: 2,
                ),
              ),
              child: Column(
                children: [
                  Icon(
                    _isQRValid ? Icons.check_circle : Icons.schedule,
                    color: _isQRValid ? Colors.green : Colors.orange,
                    size: 48,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _isQRValid ? 'QR Code Active' : 'QR Code Not Active Yet',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: _isQRValid ? Colors.green : Colors.orange,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _isQRValid
                        ? 'Peserta dapat melakukan absensi sekarang'
                        : 'QR akan aktif 30 menit sebelum event dimulai',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.grey[700],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // QR Validity Info
            Card(
              color: Colors.blue[50],
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Icon(Icons.info, color: Colors.blue[700]),
                        const SizedBox(width: 8),
                        const Text(
                          'QR Code Validity Period',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _buildValidityRow(
                      'Valid From',
                      DateFormat('HH:mm, dd MMM yyyy')
                          .format(_validityRange['validFrom']!),
                    ),
                    _buildValidityRow(
                      'Valid Until',
                      DateFormat('HH:mm, dd MMM yyyy')
                          .format(_validityRange['validUntil']!),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // QR Code
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Column(
                children: [
                  QrImageView(
                    data: qrData,
                    version: QrVersions.auto,
                    size: 280,
                    backgroundColor: Colors.white,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Scan QR Code untuk Absensi',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Event ID: ${widget.schedule.id}',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                      fontFamily: 'monospace',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Instructions
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Instruksi untuk Peserta:',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildInstructionItem(
                      '1',
                      'Scan QR Code menggunakan aplikasi atau kamera',
                    ),
                    _buildInstructionItem(
                      '2',
                      'Isi formulir pendaftaran dengan lengkap dan benar',
                    ),
                    _buildInstructionItem(
                      '3',
                      'Pastikan email yang diisi benar untuk sertifikat',
                    ),
                    _buildInstructionItem(
                      '4',
                      'Submit formulir untuk mencatat kehadiran',
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.orange[50],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.warning_amber, color: Colors.orange[700]),
                          const SizedBox(width: 8),
                          const Expanded(
                            child: Text(
                              'Data yang diisi akan digunakan untuk pembuatan sertifikat. Pastikan data benar!',
                              style: TextStyle(fontSize: 12),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.grey[600]),
          const SizedBox(width: 8),
          Text(
            '$label: ',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.grey[700],
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(color: Colors.grey[700]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildValidityRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildInstructionItem(String number, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: Colors.purple,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                number,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: TextStyle(color: Colors.grey[700]),
            ),
          ),
        ],
      ),
    );
  }
}
