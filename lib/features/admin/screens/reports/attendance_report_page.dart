import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/services/services_exports.dart';
import '../../../../core/models/attendance_model.dart';
import 'package:lpkzkyh/core/constants/constants.dart';

class AttendanceReportPage extends StatefulWidget {
  const AttendanceReportPage({super.key});

  @override
  State<AttendanceReportPage> createState() => _AttendanceReportPageState();
}

class _AttendanceReportPageState extends State<AttendanceReportPage> {
  final _attendanceService = AttendanceService();
  DateTime _selectedDate = DateTime.now();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Attendance Reports'),
        backgroundColor: AppColors.primary,
      ),
      body: Column(
        children: [
          // Date Selector
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            color: AppColors.backgroundGrey,
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    DateFormat('EEEE, dd MMMM yyyy').format(_selectedDate),
                    style: const TextStyle(
                      fontSize: AppTypography.titleLarge,
                      fontWeight: AppTypography.bold,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.calendar_today),
                  onPressed: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: _selectedDate,
                      firstDate: DateTime(2020),
                      lastDate: DateTime.now(),
                    );
                    if (date != null) {
                      setState(() => _selectedDate = date);
                    }
                  },
                ),
              ],
            ),
          ),

          // Attendance List
          Expanded(
            child: StreamBuilder<List<AttendanceModel>>(
              stream: _attendanceService.getAttendanceByDate(_selectedDate),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }

                final attendances = snapshot.data ?? [];

                if (attendances.isEmpty) {
                  return const Center(
                    child: Text('No attendance records for this date'),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  itemCount: attendances.length,
                  itemBuilder: (context, index) {
                    final attendance = attendances[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: attendance.status == 'Hadir'
                              ? Colors.green
                              : Colors.orange,
                          child: Text(
                            attendance.userName.substring(0, 1).toUpperCase(),
                            style: const TextStyle(color: AppColors.cardBackground),
                          ),
                        ),
                        title: Text(attendance.userName),
                        subtitle: Text(attendance.userEmail),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              attendance.status,
                              style: TextStyle(
                                color: attendance.status == 'Hadir'
                                    ? Colors.green
                                    : Colors.orange,
                                fontWeight: AppTypography.bold,
                              ),
                            ),
                            Text(
                              DateFormat('HH:mm')
                                  .format(attendance.checkInTime),
                              style: const TextStyle(fontSize: AppTypography.labelMedium),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
