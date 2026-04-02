import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/services/services_exports.dart';
import '../../../../core/models/recurring_schedule_model.dart';
import 'create_recurring_schedule_page.dart';
import 'package:lpkzkyh/core/constants/constants.dart';

class RecurringScheduleManagementPage extends StatefulWidget {
  const RecurringScheduleManagementPage({super.key});

  @override
  State<RecurringScheduleManagementPage> createState() =>
      _RecurringScheduleManagementPageState();
}

class _RecurringScheduleManagementPageState
    extends State<RecurringScheduleManagementPage> {
  final _scheduleService = RecurringScheduleService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Recurring Schedules'),
        backgroundColor: Colors.indigo,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
                builder: (context) => const CreateRecurringSchedulePage()),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Add Schedule'),
        backgroundColor: Colors.indigo,
      ),
      body: StreamBuilder<List<RecurringScheduleModel>>(
        stream: _scheduleService.getAllRecurringSchedules(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final schedules = snapshot.data ?? [];

          if (schedules.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.calendar_month, size: 64, color: Colors.grey),
                  SizedBox(height: AppSpacing.lg),
                  Text(
                    'No recurring schedules yet',
                    style: TextStyle(fontSize: AppTypography.headlineSmall, color: Colors.grey),
                  ),
                  SizedBox(height: AppSpacing.sm),
                  Text(
                    'Tap + to create your first schedule',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(AppSpacing.lg),
            itemCount: schedules.length,
            itemBuilder: (context, index) {
              final schedule = schedules[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ExpansionTile(
                  leading: CircleAvatar(
                    backgroundColor: _getStatusColor(schedule.status),
                    child: const Icon(Icons.repeat, color: AppColors.cardBackground),
                  ),
                  title: Text(
                    schedule.className,
                    style: const TextStyle(fontWeight: AppTypography.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: AppSpacing.xs),
                      Text(schedule.getDayNamesIndonesian()),
                      Text(
                        '${schedule.startTime} - ${schedule.endTime}',
                        style: const TextStyle(fontSize: AppTypography.labelMedium),
                      ),
                    ],
                  ),
                  trailing: _buildStatusChip(schedule.status),
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildInfoRow(
                            Icons.person,
                            'Instructor',
                            schedule.instructorName,
                          ),
                          if (schedule.roomName != null)
                            _buildInfoRow(
                              Icons.room,
                              'Room',
                              schedule.roomName!,
                            ),
                          _buildInfoRow(
                            Icons.calendar_today,
                            'Valid From',
                            DateFormat('dd MMM yyyy')
                                .format(schedule.validFrom),
                          ),
                          _buildInfoRow(
                            Icons.event,
                            'Valid Until',
                            DateFormat('dd MMM yyyy')
                                .format(schedule.validUntil),
                          ),
                          SizedBox(height: AppSpacing.md),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              TextButton.icon(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          CreateRecurringSchedulePage(
                                              schedule: schedule),
                                    ),
                                  );
                                },
                                icon: const Icon(Icons.edit, size: 18),
                                label: const Text('Edit'),
                              ),
                              SizedBox(width: AppSpacing.sm),
                              TextButton.icon(
                                onPressed: () => _deleteSchedule(schedule),
                                icon: const Icon(Icons.delete,
                                    size: AppSpacing.iconSm, color: Colors.red),
                                label: const Text('Delete',
                                    style: TextStyle(color: Colors.red)),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppColors.textSecondary),
          SizedBox(width: AppSpacing.sm),
          Text(
            '$label: ',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: AppTypography.titleSmall,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontWeight: AppTypography.medium,
              fontSize: AppTypography.titleSmall,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusChip(String status) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: _getStatusColor(status).withOpacity(0.2),
        borderRadius: AppSpacing.roundedMd,
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          color: _getStatusColor(status),
          fontSize: AppTypography.caption,
          fontWeight: AppTypography.bold,
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'active':
        return Colors.green;
      case 'completed':
        return Colors.blue;
      case 'inactive':
        return Colors.grey;
      default:
        return Colors.grey;
    }
  }

  Future<void> _deleteSchedule(RecurringScheduleModel schedule) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Schedule'),
        content: Text(
            'Are you sure you want to delete schedule for "${schedule.className}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await _scheduleService.deleteRecurringSchedule(schedule.id);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Schedule deleted successfully')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: $e')),
          );
        }
      }
    }
  }
}
