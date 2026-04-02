import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:lpkzkyh/core/constants/constants.dart';
import '../widgets/schedule_day_chip.dart';
import '../widgets/schedule_class_card.dart';
import '../models/schedule_model.dart';

class SchedulePage extends StatefulWidget {
  const SchedulePage({super.key});

  @override
  State<SchedulePage> createState() => _SchedulePageState();
}

class _SchedulePageState extends State<SchedulePage> {
  int _selectedDayIndex = DateTime.now().weekday - 1; // 0=Mon

  final List<String> _days = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab'];
  final List<String> _fullDays = [
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu'
  ];

  // Mock data - replace with real service
  final Map<int, List<ScheduleItem>> _scheduleData = {
    0: [
      ScheduleItem(
          subject: 'Bahasa Jepang',
          instructor: 'Sensei Tanaka',
          room: 'Ruang A1',
          startTime: '08:00',
          endTime: '10:00',
          color: AppColors.primary),
      ScheduleItem(
          subject: 'Budaya Kerja',
          instructor: 'Bpk. Ahmad',
          room: 'Ruang B2',
          startTime: '10:30',
          endTime: '12:00',
          color: AppColors.accentTeal),
      ScheduleItem(
          subject: 'Keselamatan Kerja',
          instructor: 'Ibu Sari',
          room: 'Lab K3',
          startTime: '13:00',
          endTime: '15:00',
          color: Colors.orange),
    ],
    1: [
      ScheduleItem(
          subject: 'Komunikasi',
          instructor: 'Ibu Dewi',
          room: 'Ruang C1',
          startTime: '08:00',
          endTime: '09:30',
          color: Colors.blue),
      ScheduleItem(
          subject: 'Teknik Dasar',
          instructor: 'Bpk. Rudi',
          room: 'Workshop',
          startTime: '10:00',
          endTime: '12:30',
          color: Colors.purple),
    ],
    2: [
      ScheduleItem(
          subject: 'Bahasa Jepang',
          instructor: 'Sensei Tanaka',
          room: 'Ruang A1',
          startTime: '08:00',
          endTime: '10:00',
          color: AppColors.primary),
      ScheduleItem(
          subject: 'Etika Profesi',
          instructor: 'Bpk. Hendra',
          room: 'Ruang D1',
          startTime: '13:00',
          endTime: '14:30',
          color: Colors.red),
    ],
    3: [
      ScheduleItem(
          subject: 'Budaya Kerja',
          instructor: 'Bpk. Ahmad',
          room: 'Ruang B2',
          startTime: '09:00',
          endTime: '11:00',
          color: AppColors.accentTeal),
      ScheduleItem(
          subject: 'Teknik Dasar',
          instructor: 'Bpk. Rudi',
          room: 'Workshop',
          startTime: '13:00',
          endTime: '15:30',
          color: Colors.purple),
    ],
    4: [
      ScheduleItem(
          subject: 'Keselamatan Kerja',
          instructor: 'Ibu Sari',
          room: 'Lab K3',
          startTime: '08:00',
          endTime: '10:00',
          color: Colors.orange),
      ScheduleItem(
          subject: 'Komunikasi',
          instructor: 'Ibu Dewi',
          room: 'Ruang C1',
          startTime: '10:30',
          endTime: '12:00',
          color: Colors.blue),
    ],
    5: [
      ScheduleItem(
          subject: 'Praktik Umum',
          instructor: 'Tim Instruktur',
          room: 'Workshop',
          startTime: '08:00',
          endTime: '12:00',
          color: AppColors.primary),
    ],
  };

  @override
  Widget build(BuildContext context) {
    final todaySchedule = _scheduleData[_selectedDayIndex] ?? [];

    return Scaffold(
      backgroundColor: AppColors.backgroundGrey,
      appBar: AppBar(
        title: const Text('Jadwal Pelajaran',
            style: AppTypography.appBarTitle),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(icon: const Icon(Iconsax.calendar_1), onPressed: () {}),
        ],
      ),
      body: Column(
        children: [
          _buildWeekHeader(),
          Expanded(
            child: todaySchedule.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    padding: AppSpacing.pagePadding,
                    itemCount: todaySchedule.length,
                    itemBuilder: (_, i) =>
                        ScheduleClassCard(item: todaySchedule[i]),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeekHeader() {
    return Container(
      color: AppColors.primary,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _fullDays[_selectedDayIndex],
            style: const TextStyle(color: Colors.white70, fontSize: AppTypography.bodySmall),
          ),
          SizedBox(height: AppSpacing.md),
          SizedBox(
            height: 56,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _days.length,
              separatorBuilder: (_, __) => SizedBox(width: AppSpacing.sm),
              itemBuilder: (_, i) => ScheduleDayChip(
                label: _days[i],
                isSelected: _selectedDayIndex == i,
                hasClass: (_scheduleData[i] ?? []).isNotEmpty,
                onTap: () => setState(() => _selectedDayIndex = i),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Iconsax.calendar_remove, size: 64, color: AppColors.divider),
          SizedBox(height: AppSpacing.lg),
          Text('Tidak ada jadwal',
              style: TextStyle(color: AppColors.textSecondary, fontSize: AppTypography.titleLarge)),
          SizedBox(height: AppSpacing.sm),
          Text('Hari ini bebas!',
              style: TextStyle(color: AppColors.border, fontSize: AppTypography.bodySmall)),
        ],
      ),
    );
  }
}
