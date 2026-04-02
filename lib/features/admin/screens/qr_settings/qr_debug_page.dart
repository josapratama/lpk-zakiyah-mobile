import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/services/services_exports.dart';
import '../../../../core/models/class_qr_code_model.dart';
import '../../../../core/models/recurring_schedule_model.dart';
import 'package:lpkzkyh/core/constants/constants.dart';

class QRDebugPage extends StatefulWidget {
  const QRDebugPage({super.key});

  @override
  State<QRDebugPage> createState() => _QRDebugPageState();
}

class _QRDebugPageState extends State<QRDebugPage> {
  final _qrService = ClassQRService();
  final _scheduleService = RecurringScheduleService();

  bool _isLoading = true;
  List<RecurringScheduleModel> _schedules = [];
  Map<String, List<ClassQRCodeModel>> _qrCodesByClass = {};
  QRCodeSettings? _settings;

  @override
  void initState() {
    super.initState();
    _loadDebugData();
  }

  Future<void> _loadDebugData() async {
    try {
      // Load QR settings
      final settings = await _qrService.getQRSettings();

      // Load all active schedules
      final schedulesSnapshot =
          await _scheduleService.getActiveRecurringSchedules().first;

      // Load QR codes for each schedule
      final qrCodesByClass = <String, List<ClassQRCodeModel>>{};
      for (var schedule in schedulesSnapshot) {
        final qrCodes =
            await _qrService.getQRCodesForClass(schedule.classId).first;
        qrCodesByClass[schedule.classId] = qrCodes;
      }

      setState(() {
        _settings = settings;
        _schedules = schedulesSnapshot;
        _qrCodesByClass = qrCodesByClass;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'QR Debug Info',
          style: TextStyle(
            fontWeight: AppTypography.bold,
            color: AppColors.cardBackground,
          ),
        ),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(() => _isLoading = true);
              _loadDebugData();
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSettingsCard(),
                  SizedBox(height: AppSpacing.lg),
                  _buildSchedulesCard(),
                  SizedBox(height: AppSpacing.lg),
                  _buildTodaySchedulesCard(),
                ],
              ),
            ),
    );
  }

  Widget _buildSettingsCard() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'QR Settings',
              style: TextStyle(
                fontSize: AppTypography.headlineSmall,
                fontWeight: AppTypography.bold,
              ),
            ),
            SizedBox(height: AppSpacing.md),
            _buildInfoRow('Buffer Before',
                '${_settings?.bufferMinutesBefore ?? 0} minutes'),
            _buildInfoRow('Buffer After',
                '${_settings?.bufferMinutesAfter ?? 0} minutes'),
            _buildInfoRow(
              'Auto Generate',
              _settings?.autoGenerate == true ? '✅ Enabled' : '❌ Disabled',
            ),
            _buildInfoRow(
              'Last Updated',
              _settings != null
                  ? DateFormat('dd MMM yyyy HH:mm').format(_settings!.updatedAt)
                  : '-',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSchedulesCard() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Active Recurring Schedules (${_schedules.length})',
              style: const TextStyle(
                fontSize: AppTypography.headlineSmall,
                fontWeight: AppTypography.bold,
              ),
            ),
            SizedBox(height: AppSpacing.md),
            if (_schedules.isEmpty)
              const Text('No active schedules found')
            else
              ..._schedules.map((schedule) => _buildScheduleItem(schedule)),
          ],
        ),
      ),
    );
  }

  Widget _buildScheduleItem(RecurringScheduleModel schedule) {
    final qrCodes = _qrCodesByClass[schedule.classId] ?? [];
    final todayQR = qrCodes.where((qr) {
      final today = DateTime.now();
      return qr.classDate.year == today.year &&
          qr.classDate.month == today.month &&
          qr.classDate.day == today.day;
    }).toList();

    final daysStr = schedule.daysOfWeek
        .map((d) => ['', 'Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'][d])
        .join(', ');

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.backgroundGrey,
        borderRadius: AppSpacing.roundedSm,
        border: Border.all(color: AppColors.divider!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  schedule.className,
                  style: const TextStyle(
                    fontSize: AppTypography.titleLarge,
                    fontWeight: AppTypography.bold,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: todayQR.isNotEmpty ? Colors.green : Colors.orange,
                  borderRadius: AppSpacing.roundedMd,
                ),
                child: Text(
                  todayQR.isNotEmpty ? 'QR Today ✓' : 'No QR Today',
                  style: const TextStyle(
                    color: AppColors.cardBackground,
                    fontSize: AppTypography.labelSmall,
                    fontWeight: AppTypography.bold,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.sm),
          Text('Days: $daysStr', style: const TextStyle(fontSize: AppTypography.bodySmall)),
          Text('Time: ${schedule.startTime} - ${schedule.endTime}',
              style: const TextStyle(fontSize: AppTypography.bodySmall)),
          Text(
            'Valid: ${DateFormat('dd/MM/yy').format(schedule.validFrom)} - ${DateFormat('dd/MM/yy').format(schedule.validUntil)}',
            style: const TextStyle(fontSize: AppTypography.bodySmall),
          ),
          Text('Total QR Codes: ${qrCodes.length}',
              style: const TextStyle(fontSize: AppTypography.bodySmall)),
          if (todayQR.isNotEmpty)
            Text(
              'Today QR: ${todayQR.first.qrCodeData.substring(0, 30)}...',
              style: const TextStyle(fontSize: AppTypography.labelSmall, color: Colors.green),
            ),
        ],
      ),
    );
  }

  Widget _buildTodaySchedulesCard() {
    final today = DateTime.now();
    final todayWeekday = today.weekday;

    final todaySchedules = _schedules.where((schedule) {
      return schedule.daysOfWeek.contains(todayWeekday) &&
          schedule.isValidForDate(today);
    }).toList();

    return Card(
      elevation: 2,
      color: Colors.blue[50],
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.today, color: Colors.blue[700]),
                SizedBox(width: AppSpacing.sm),
                Text(
                  'Today\'s Schedules (${DateFormat('EEEE, dd MMM yyyy', 'id_ID').format(today)})',
                  style: TextStyle(
                    fontSize: AppTypography.titleLarge,
                    fontWeight: AppTypography.bold,
                    color: Colors.blue[900],
                  ),
                ),
              ],
            ),
            SizedBox(height: AppSpacing.md),
            if (todaySchedules.isEmpty)
              Text(
                'No schedules for today (Weekday: $todayWeekday)',
                style: TextStyle(color: Colors.blue[900]),
              )
            else
              ...todaySchedules.map((schedule) {
                final qrCodes = _qrCodesByClass[schedule.classId] ?? [];
                final todayQR = qrCodes.where((qr) {
                  return qr.classDate.year == today.year &&
                      qr.classDate.month == today.month &&
                      qr.classDate.day == today.day;
                }).toList();

                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: AppColors.cardBackground,
                    borderRadius: AppSpacing.roundedSm,
                    border: Border.all(
                      color: todayQR.isNotEmpty ? Colors.green : Colors.red,
                      width: 2,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              schedule.className,
                              style: const TextStyle(
                                fontWeight: AppTypography.bold,
                              ),
                            ),
                          ),
                          Icon(
                            todayQR.isNotEmpty
                                ? Icons.check_circle
                                : Icons.error,
                            color:
                                todayQR.isNotEmpty ? Colors.green : Colors.red,
                            size: AppSpacing.iconSm,
                          ),
                        ],
                      ),
                      SizedBox(height: AppSpacing.xs),
                      Text(
                        '${schedule.startTime} - ${schedule.endTime}',
                        style: const TextStyle(fontSize: AppTypography.bodySmall),
                      ),
                      if (todayQR.isEmpty)
                        Text(
                          '⚠️ QR Code belum di-generate!',
                          style: TextStyle(
                            fontSize: AppTypography.labelMedium,
                            color: Colors.red[700],
                            fontWeight: AppTypography.bold,
                          ),
                        )
                      else
                        Text(
                          '✓ QR Code tersedia',
                          style: TextStyle(
                            fontSize: AppTypography.labelMedium,
                            color: Colors.green[700],
                            fontWeight: AppTypography.bold,
                          ),
                        ),
                    ],
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: AppTypography.titleSmall,
              color: AppColors.textPrimary,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: AppTypography.titleSmall,
              fontWeight: AppTypography.semiBold,
            ),
          ),
        ],
      ),
    );
  }
}
