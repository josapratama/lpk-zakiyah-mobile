import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart';
import '../../../../core/services/services_exports.dart';
import '../../../../core/models/recurring_schedule_model.dart';
import '../../../../core/providers/language_provider.dart';

class StudentClassScheduleInfo extends StatefulWidget {
  const StudentClassScheduleInfo({super.key});

  @override
  State<StudentClassScheduleInfo> createState() =>
      _StudentClassScheduleInfoState();
}

class _StudentClassScheduleInfoState extends State<StudentClassScheduleInfo> {
  final _classService = ClassService();
  final _scheduleService = RecurringScheduleService();
  Timer? _timer;
  RecurringScheduleModel? _nextSchedule;
  String _status = 'loading';
  Duration? _timeUntilStart;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTodaySchedule();
    // Update every second for countdown
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_nextSchedule != null) {
        _updateCountdown();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _loadTodaySchedule() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      // Get student's classes
      final classes = await _classService.getStudentClasses(user.uid);

      if (classes.isEmpty) {
        setState(() {
          _status = 'no_class';
          _isLoading = false;
        });
        return;
      }

      // Get today's schedules for all student's classes
      final today = DateTime.now();
      final List<RecurringScheduleModel> todaySchedules = [];

      for (final classItem in classes) {
        final schedules = await _scheduleService
            .getRecurringSchedulesByClass(classItem.id)
            .first;

        for (final schedule in schedules) {
          if (schedule.isValidForDate(today)) {
            todaySchedules.add(schedule);
          }
        }
      }

      if (todaySchedules.isEmpty) {
        setState(() {
          _status = 'no_class_today';
          _isLoading = false;
        });
        return;
      }

      // Sort by start time
      todaySchedules.sort((a, b) => a.startTime.compareTo(b.startTime));

      // Find next or current schedule
      final now = DateTime.now();
      final currentTime =
          '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

      RecurringScheduleModel? nextSchedule;
      for (final schedule in todaySchedules) {
        if (currentTime.compareTo(schedule.endTime) < 0) {
          nextSchedule = schedule;
          break;
        }
      }

      if (nextSchedule == null) {
        // All classes finished
        setState(() {
          _nextSchedule = todaySchedules.last;
          _status = 'finished';
          _isLoading = false;
        });
      } else {
        setState(() {
          _nextSchedule = nextSchedule;
          _isLoading = false;
        });
        _updateCountdown();
      }
    } catch (e) {
      setState(() {
        _status = 'error';
        _isLoading = false;
      });
    }
  }

  void _updateCountdown() {
    if (_nextSchedule == null) return;

    final now = DateTime.now();
    final currentTime =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

    // Parse start and end time
    final startParts = _nextSchedule!.startTime.split(':');
    final endParts = _nextSchedule!.endTime.split(':');

    final startDateTime = DateTime(
      now.year,
      now.month,
      now.day,
      int.parse(startParts[0]),
      int.parse(startParts[1]),
    );

    final endDateTime = DateTime(
      now.year,
      now.month,
      now.day,
      int.parse(endParts[0]),
      int.parse(endParts[1]),
    );

    if (currentTime.compareTo(_nextSchedule!.startTime) < 0) {
      // Before class starts
      setState(() {
        _timeUntilStart = startDateTime.difference(now);
        _status = 'upcoming';
      });
    } else if (currentTime.compareTo(_nextSchedule!.endTime) < 0) {
      // Class is ongoing
      setState(() {
        _timeUntilStart = endDateTime.difference(now);
        _status = 'ongoing';
      });
    } else {
      // Class finished
      setState(() {
        _status = 'finished';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = Provider.of<LanguageProvider>(context);

    if (_isLoading) {
      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        padding: const EdgeInsets.all(16),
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
        child: const Center(
          child: SizedBox(
            height: 20,
            width: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      );
    }

    if (_status == 'no_class') {
      return const SizedBox.shrink();
    }

    if (_status == 'no_class_today') {
      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey[300]!),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Iconsax.calendar_remove,
                color: Colors.grey,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    lang.t('no_class_today'),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    lang.t('today_no_schedule'),
                    style: const TextStyle(
                      fontSize: 13,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    if (_nextSchedule == null) {
      return const SizedBox.shrink();
    }

    Color statusColor;
    String statusText;
    IconData statusIcon;
    String timeText;

    switch (_status) {
      case 'upcoming':
        statusColor = const Color(0xFF2196F3);
        statusText = 'Akan Dimulai';
        statusIcon = Iconsax.clock;
        final hours = _timeUntilStart!.inHours;
        final minutes = _timeUntilStart!.inMinutes % 60;
        final seconds = _timeUntilStart!.inSeconds % 60;
        if (hours > 0) {
          timeText = '${hours}j ${minutes}m lagi';
        } else if (minutes > 0) {
          timeText = '${minutes}m ${seconds}d lagi';
        } else {
          timeText = '${seconds}d lagi';
        }
        break;
      case 'ongoing':
        statusColor = const Color(0xFF4CAF50);
        statusText = 'Sedang Berlangsung';
        statusIcon = Iconsax.play_circle;
        final minutes = _timeUntilStart!.inMinutes;
        final seconds = _timeUntilStart!.inSeconds % 60;
        timeText = 'Selesai dalam ${minutes}m ${seconds}d';
        break;
      case 'finished':
        statusColor = Colors.grey;
        statusText = 'Selesai';
        statusIcon = Iconsax.tick_circle;
        timeText = 'Kelas telah selesai';
        break;
      default:
        return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            statusColor.withValues(alpha: 0.1),
            statusColor.withValues(alpha: 0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: statusColor.withValues(alpha: 0.3),
          width: 2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: statusColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  statusIcon,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _nextSchedule!.className,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Icon(
                          Iconsax.location,
                          size: 14,
                          color: Colors.grey[600],
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            _nextSchedule!.roomName ?? 'No room',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey[600],
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: statusColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  statusText,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Icon(
                        Iconsax.clock,
                        size: 16,
                        color: Colors.grey[700],
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          '${_nextSchedule!.startTime} - ${_nextSchedule!.endTime}',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey[800],
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    timeText,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: statusColor,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.right,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
