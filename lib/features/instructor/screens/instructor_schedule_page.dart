import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';
import '../../../core/services/services_exports.dart';
import '../../../core/models/recurring_schedule_model.dart';
import 'package:lpkzkyh/core/constants/constants.dart';

class InstructorSchedulePage extends StatefulWidget {
  const InstructorSchedulePage({super.key});

  @override
  State<InstructorSchedulePage> createState() => _InstructorSchedulePageState();
}

class _InstructorSchedulePageState extends State<InstructorSchedulePage> {
  final _authService = AuthService();
  final _scheduleService = RecurringScheduleService();
  final _classService = ClassService();

  bool _isLoading = true;
  List<RecurringScheduleModel> _schedules = [];

  @override
  void initState() {
    super.initState();
    _loadSchedules();
  }

  Future<void> _loadSchedules() async {
    try {
      final user = _authService.currentUser;
      if (user == null) return;

      // Get instructor's classes
      final classes = await _classService.getInstructorClasses(user.uid);

      // Get schedules for all instructor's classes
      final List<RecurringScheduleModel> allSchedules = [];
      for (final classItem in classes) {
        final snapshot = await _scheduleService
            .getRecurringSchedulesByClass(classItem.id)
            .first;
        allSchedules.addAll(snapshot);
      }

      setState(() {
        _schedules = allSchedules;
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
      backgroundColor: AppColors.backgroundGrey,
      appBar: AppBar(
        title: const Text(
          'My Schedule',
          style: TextStyle(fontWeight: AppTypography.bold),
        ),
        backgroundColor: AppColors.primary,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _schedules.isEmpty
              ? _buildEmptyState()
              : RefreshIndicator(
                  onRefresh: _loadSchedules,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    itemCount: _schedules.length,
                    itemBuilder: (context, index) {
                      return _buildScheduleCard(_schedules[index]);
                    },
                  ),
                ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Iconsax.calendar_1, size: 80, color: AppColors.border),
          SizedBox(height: AppSpacing.lg),
          Text(
            'No Schedule Yet',
            style: TextStyle(
              fontSize: AppTypography.headlineMedium,
              fontWeight: AppTypography.bold,
              color: AppColors.textSecondary,
            ),
          ),
          SizedBox(height: AppSpacing.sm),
          Text(
            'Your teaching schedule will appear here',
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildScheduleCard(RecurringScheduleModel schedule) {
    final isActive = schedule.status == 'active';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: AppSpacing.roundedLg,
        border: Border.all(
          color: isActive
              ? AppColors.primary.withValues(alpha: 0.3)
              : Colors.grey.withValues(alpha: 0.2),
          width: 2,
        ),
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
          // Header
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: isActive
                  ? AppColors.primary.withValues(alpha: 0.1)
                  : Colors.grey.withValues(alpha: 0.1),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(14),
                topRight: Radius.circular(14),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: isActive ? AppColors.primary : Colors.grey,
                    borderRadius: AppSpacing.roundedMd,
                  ),
                  child: const Icon(
                    Iconsax.book_1,
                    color: AppColors.cardBackground,
                    size: AppSpacing.iconMd,
                  ),
                ),
                SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        schedule.className,
                        style: const TextStyle(
                          fontSize: AppTypography.headlineSmall,
                          fontWeight: AppTypography.bold,
                        ),
                      ),
                      SizedBox(height: AppSpacing.xs),
                      Row(
                        children: [
                          Icon(Iconsax.location,
                              size: AppSpacing.iconXs, color: AppColors.textSecondary),
                          SizedBox(width: AppSpacing.xs),
                          Text(
                            schedule.roomName ?? 'No room',
                            style: TextStyle(
                              fontSize: AppTypography.bodySmall,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: isActive ? Colors.green : Colors.grey,
                    borderRadius: AppSpacing.roundedFull,
                  ),
                  child: Text(
                    schedule.status.toUpperCase(),
                    style: const TextStyle(
                      fontSize: AppTypography.labelSmall,
                      fontWeight: AppTypography.bold,
                      color: AppColors.cardBackground,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Body
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              children: [
                _buildInfoRow(
                  Iconsax.calendar_2,
                  'Days',
                  schedule.getDayNamesIndonesian(),
                  Colors.blue,
                ),
                SizedBox(height: AppSpacing.md),
                _buildInfoRow(
                  Iconsax.clock,
                  'Time',
                  '${schedule.startTime} - ${schedule.endTime}',
                  Colors.orange,
                ),
                SizedBox(height: AppSpacing.md),
                _buildInfoRow(
                  Iconsax.calendar_tick,
                  'Period',
                  '${_formatDate(schedule.validFrom)} - ${_formatDate(schedule.validUntil)}',
                  AppColors.accentTeal,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value, Color color) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(AppSpacing.sm),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: AppSpacing.roundedSm,
          ),
          child: Icon(icon, size: AppSpacing.iconSm, color: color),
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
                  fontWeight: AppTypography.medium,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: AppTypography.titleSmall,
                  fontWeight: AppTypography.semiBold,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    return DateFormat('dd MMM yyyy').format(date);
  }
}
