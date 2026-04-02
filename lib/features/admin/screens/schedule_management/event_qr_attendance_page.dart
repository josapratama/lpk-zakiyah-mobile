import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:intl/intl.dart';
import '../../../../core/models/schedule_model.dart';
import '../../../../core/services/services_exports.dart';
import 'package:lpkzkyh/core/constants/constants.dart';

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
    // QR data contains full URL for web access via Firebase Hosting
    // Format: https://your-firebase-app.web.app/attendance?event={scheduleId}
    final qrData =
        'https://lpk-zakiyah-5981b.web.app/#/attendance?event=${widget.schedule.id}';

    return Scaffold(
      appBar: AppBar(
        title: const Text('QR Code Attendance'),
        backgroundColor: AppColors.primary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Event Info Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.schedule.title,
                      style: const TextStyle(
                        fontSize: AppTypography.headlineMedium,
                        fontWeight: AppTypography.bold,
                      ),
                    ),
                    SizedBox(height: AppSpacing.sm),
                    Text(
                      widget.schedule.description,
                      style: TextStyle(color: AppColors.textPrimary),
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
            SizedBox(height: AppSpacing.xxl),

            // QR Code Status
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: _isQRValid ? Colors.green[50] : Colors.orange[50],
                borderRadius: AppSpacing.roundedMd,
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
                    size: AppSpacing.iconXxl,
                  ),
                  SizedBox(height: AppSpacing.sm),
                  Text(
                    _isQRValid ? 'QR Code Active' : 'QR Code Not Active Yet',
                    style: TextStyle(
                      fontSize: AppTypography.headlineSmall,
                      fontWeight: AppTypography.bold,
                      color: _isQRValid ? Colors.green : Colors.orange,
                    ),
                  ),
                  SizedBox(height: AppSpacing.sm),
                  Text(
                    _isQRValid
                        ? 'Peserta dapat melakukan absensi sekarang'
                        : 'QR akan aktif 30 menit sebelum event dimulai',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: AppSpacing.xxl),

            // QR Validity Info
            Card(
              color: Colors.blue[50],
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Icon(Icons.info, color: Colors.blue[700]),
                        SizedBox(width: AppSpacing.sm),
                        const Text(
                          'QR Code Validity Period',
                          style: TextStyle(
                            fontWeight: AppTypography.bold,
                            fontSize: AppTypography.titleLarge,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: AppSpacing.md),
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
            SizedBox(height: AppSpacing.xxl),

            // QR Code
            Container(
              padding: const EdgeInsets.all(AppSpacing.xxl),
              decoration: BoxDecoration(
                color: AppColors.cardBackground,
                borderRadius: AppSpacing.roundedLg,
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
                    backgroundColor: AppColors.background,
                  ),
                  SizedBox(height: AppSpacing.lg),
                  const Text(
                    'Scan QR Code untuk Absensi',
                    style: TextStyle(
                      fontSize: AppTypography.titleLarge,
                      fontWeight: AppTypography.bold,
                    ),
                  ),
                  SizedBox(height: AppSpacing.sm),
                  Text(
                    'Event ID: ${widget.schedule.id}',
                    style: TextStyle(
                      fontSize: AppTypography.labelMedium,
                      color: AppColors.textSecondary,
                      fontFamily: 'monospace',
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: AppSpacing.xxl),

            // Instructions
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Instruksi untuk Peserta:',
                      style: TextStyle(
                        fontWeight: AppTypography.bold,
                        fontSize: AppTypography.titleLarge,
                      ),
                    ),
                    SizedBox(height: AppSpacing.md),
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
                    SizedBox(height: AppSpacing.md),
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: Colors.orange[50],
                        borderRadius: AppSpacing.roundedSm,
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.warning_amber, color: Colors.orange[700]),
                          SizedBox(width: AppSpacing.sm),
                          const Expanded(
                            child: Text(
                              'Data yang diisi akan digunakan untuk pembuatan sertifikat. Pastikan data benar!',
                              style: TextStyle(fontSize: AppTypography.labelMedium),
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
          Icon(icon, size: AppSpacing.iconSm, color: AppColors.textSecondary),
          SizedBox(width: AppSpacing.sm),
          Text(
            '$label: ',
            style: TextStyle(
              fontWeight: AppTypography.bold,
              color: AppColors.textPrimary,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(color: AppColors.textPrimary),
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
            style: const TextStyle(fontWeight: AppTypography.medium),
          ),
          Text(
            value,
            style: const TextStyle(fontWeight: AppTypography.bold),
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
              color: AppColors.primary,
              borderRadius: AppSpacing.roundedMd,
            ),
            child: Center(
              child: Text(
                number,
                style: const TextStyle(
                  color: AppColors.cardBackground,
                  fontWeight: AppTypography.bold,
                  fontSize: AppTypography.labelMedium,
                ),
              ),
            ),
          ),
          SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              text,
              style: TextStyle(color: AppColors.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}
