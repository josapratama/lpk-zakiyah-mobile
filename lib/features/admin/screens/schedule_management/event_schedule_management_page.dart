import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import '../../../../core/services/services_exports.dart';
import '../../../../core/models/schedule_model.dart';
import '../../../../core/models/user_model.dart';
import 'event_qr_attendance_page.dart';
import 'event_attendance_list_page.dart';
import 'package:lpkzkyh/core/constants/constants.dart';

class EventScheduleManagementPage extends StatefulWidget {
  const EventScheduleManagementPage({super.key});

  @override
  State<EventScheduleManagementPage> createState() =>
      _EventScheduleManagementPageState();
}

class _EventScheduleManagementPageState
    extends State<EventScheduleManagementPage> {
  final _scheduleService = ScheduleService();
  final _userService = UserService();
  final _attendanceService = EventAttendanceService();
  String _selectedFilter = 'all';
  String _searchQuery = '';

  final List<String> _filters = [
    'all',
    'scheduled',
    'ongoing',
    'completed',
    'cancelled'
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('One-Time Events'),
        backgroundColor: AppColors.primary,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddScheduleDialog(),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add),
        label: const Text('Add Event'),
      ),
      body: Column(
        children: [
          // Search and Filter
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            color: AppColors.backgroundGrey,
            child: Column(
              children: [
                TextField(
                  decoration: InputDecoration(
                    hintText: 'Search events...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: AppSpacing.roundedMd,
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    fillColor: AppColors.background,
                  ),
                  onChanged: (value) {
                    setState(() => _searchQuery = value.toLowerCase());
                  },
                ),
                SizedBox(height: AppSpacing.md),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _filters.map((filter) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(_getFilterLabel(filter)),
                          selected: _selectedFilter == filter,
                          onSelected: (selected) {
                            setState(() => _selectedFilter = filter);
                          },
                          selectedColor: AppColors.primary,
                          labelStyle: TextStyle(
                            color: _selectedFilter == filter
                                ? Colors.white
                                : AppColors.textPrimary,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
          // Events List
          Expanded(
            child: StreamBuilder<List<ScheduleModel>>(
              stream: _scheduleService.getAllSchedules(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }

                var schedules = snapshot.data ?? [];

                // Apply status filter
                if (_selectedFilter != 'all') {
                  schedules = schedules
                      .where((s) => s.status == _selectedFilter)
                      .toList();
                }

                // Apply search
                if (_searchQuery.isNotEmpty) {
                  schedules = schedules.where((s) {
                    return s.title.toLowerCase().contains(_searchQuery) ||
                        s.instructor.toLowerCase().contains(_searchQuery);
                  }).toList();
                }

                // Sort by date
                schedules.sort((a, b) => a.date.compareTo(b.date));

                if (schedules.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.event_outlined,
                            size: 80, color: AppColors.border),
                        SizedBox(height: AppSpacing.lg),
                        Text('No events found',
                            style: TextStyle(
                                fontSize: AppTypography.headlineSmall, color: AppColors.textSecondary)),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  itemCount: schedules.length,
                  itemBuilder: (context, index) {
                    final schedule = schedules[index];
                    return _buildScheduleCard(schedule);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  String _getFilterLabel(String filter) {
    switch (filter) {
      case 'all':
        return 'All';
      case 'scheduled':
        return 'Scheduled';
      case 'ongoing':
        return 'Ongoing';
      case 'completed':
        return 'Completed';
      case 'cancelled':
        return 'Cancelled';
      default:
        return filter;
    }
  }

  Widget _buildScheduleCard(ScheduleModel schedule) {
    final isQRValid = _attendanceService.isQRCodeValid(schedule);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: _getStatusColor(schedule.status).withAlpha(25),
                    borderRadius: AppSpacing.roundedSm,
                  ),
                  child: Icon(
                    _getTypeIcon(schedule.type),
                    color: _getStatusColor(schedule.status),
                    size: AppSpacing.iconMd,
                  ),
                ),
                SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(schedule.title,
                          style: const TextStyle(
                              fontSize: AppTypography.titleLarge, fontWeight: AppTypography.bold)),
                      Text(schedule.instructor,
                          style:
                              TextStyle(fontSize: AppTypography.titleSmall, color: AppColors.textSecondary)),
                    ],
                  ),
                ),
                _buildStatusBadge(schedule.status),
              ],
            ),
            SizedBox(height: AppSpacing.md),
            Text(schedule.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: AppColors.textPrimary)),
            SizedBox(height: AppSpacing.md),
            Row(
              children: [
                _buildInfoChip(Icons.calendar_today,
                    DateFormat('dd MMM yyyy').format(schedule.date)),
                SizedBox(width: AppSpacing.sm),
                _buildInfoChip(Icons.access_time,
                    '${schedule.startTime} - ${schedule.endTime}'),
              ],
            ),
            SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                _buildInfoChip(Icons.location_on, schedule.location),
                SizedBox(width: AppSpacing.sm),
                _buildInfoChip(
                    schedule.type == 'online' ? Icons.videocam : Icons.room,
                    schedule.type),
              ],
            ),
            SizedBox(height: AppSpacing.md),
            // QR Code Status
            if (isQRValid)
              Container(
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: Colors.green[50],
                  borderRadius: AppSpacing.roundedSm,
                  border: Border.all(color: Colors.green),
                ),
                child: Row(
                  children: [
                    Icon(Icons.qr_code, color: Colors.green[700], size: 20),
                    SizedBox(width: AppSpacing.sm),
                    const Text(
                      'QR Code Active - Attendance Open',
                      style: TextStyle(
                        color: Colors.green,
                        fontWeight: AppTypography.bold,
                        fontSize: AppTypography.labelMedium,
                      ),
                    ),
                  ],
                ),
              ),
            SizedBox(height: AppSpacing.md),
            // Action Buttons
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ElevatedButton.icon(
                  onPressed: () => _showQRCode(schedule),
                  icon: const Icon(Icons.qr_code, size: 18),
                  label: const Text('QR Code'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: () => _viewAttendances(schedule),
                  icon: const Icon(Icons.people, size: 18),
                  label: const Text('Attendances'),
                ),
                OutlinedButton.icon(
                  onPressed: () => _editSchedule(schedule),
                  icon: const Icon(Icons.edit, size: 18),
                  label: const Text('Edit'),
                ),
                if (schedule.status == 'scheduled')
                  OutlinedButton.icon(
                    onPressed: () => _cancelSchedule(schedule),
                    icon: const Icon(Icons.cancel, size: 18),
                    label: const Text('Cancel'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.orange,
                    ),
                  ),
                IconButton(
                  onPressed: () => _deleteSchedule(schedule),
                  icon: const Icon(Icons.delete, color: Colors.red),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: _getStatusColor(status).withAlpha(50),
        borderRadius: AppSpacing.roundedSm,
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
            fontSize: AppTypography.labelSmall,
            color: _getStatusColor(status),
            fontWeight: AppTypography.bold),
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: AppSpacing.roundedMd,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: AppSpacing.iconXs, color: AppColors.textPrimary),
          SizedBox(width: AppSpacing.xs),
          Text(label, style: TextStyle(fontSize: AppTypography.labelMedium, color: AppColors.textPrimary)),
        ],
      ),
    );
  }

  IconData _getTypeIcon(String type) {
    return type == 'online' ? Icons.videocam : Icons.room;
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'scheduled':
        return Colors.blue;
      case 'ongoing':
        return Colors.green;
      case 'completed':
        return Colors.grey;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  void _showQRCode(ScheduleModel schedule) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EventQRAttendancePage(schedule: schedule),
      ),
    );
  }

  void _viewAttendances(ScheduleModel schedule) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EventAttendanceListPage(schedule: schedule),
      ),
    );
  }

  Future<void> _showAddScheduleDialog() async {
    // Load instructors
    final users = await _userService.getAllUsers();
    final instructors = users
        .where((u) => u.status == 'approved' && u.role == 'instructor')
        .toList();

    if (instructors.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
                'Belum ada instructor. Approve user dengan role instructor dulu.'),
            backgroundColor: Colors.orange,
          ),
        );
      }
      return;
    }

    final titleController = TextEditingController();
    final descController = TextEditingController();
    final locationController = TextEditingController();
    final meetingLinkController = TextEditingController();
    final maxParticipantsController = TextEditingController(text: '100');

    DateTime selectedDate = DateTime.now();
    TimeOfDay startTime = TimeOfDay.now();
    TimeOfDay endTime = TimeOfDay(hour: TimeOfDay.now().hour + 2, minute: 0);
    String selectedType = 'offline';
    UserModel? selectedInstructor;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Add Event'),
          content: SingleChildScrollView(
            child: SizedBox(
              width: MediaQuery.of(context).size.width * 0.9,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: titleController,
                    decoration: const InputDecoration(
                        labelText: 'Event Title *',
                        border: OutlineInputBorder()),
                  ),
                  SizedBox(height: AppSpacing.md),
                  TextField(
                    controller: descController,
                    decoration: const InputDecoration(
                        labelText: 'Description *',
                        border: OutlineInputBorder()),
                    maxLines: 3,
                  ),
                  SizedBox(height: AppSpacing.md),
                  // Instructor Dropdown
                  DropdownButtonFormField<UserModel>(
                    value: selectedInstructor,
                    decoration: const InputDecoration(
                      labelText: 'Instructor *',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.person),
                    ),
                    items: instructors.map((instructor) {
                      return DropdownMenuItem(
                        value: instructor,
                        child: Text(instructor.displayName),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() => selectedInstructor = value);
                    },
                  ),
                  SizedBox(height: AppSpacing.md),
                  ListTile(
                    title: Text(
                        'Date: ${DateFormat('dd MMM yyyy').format(selectedDate)}'),
                    trailing: const Icon(Icons.calendar_today),
                    onTap: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: selectedDate,
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 365)),
                      );
                      if (date != null) setState(() => selectedDate = date);
                    },
                  ),
                  ListTile(
                    title: Text('Start: ${startTime.format(context)}'),
                    trailing: const Icon(Icons.access_time),
                    onTap: () async {
                      final time = await showTimePicker(
                          context: context, initialTime: startTime);
                      if (time != null) setState(() => startTime = time);
                    },
                  ),
                  ListTile(
                    title: Text('End: ${endTime.format(context)}'),
                    trailing: const Icon(Icons.access_time),
                    onTap: () async {
                      final time = await showTimePicker(
                          context: context, initialTime: endTime);
                      if (time != null) setState(() => endTime = time);
                    },
                  ),
                  SizedBox(height: AppSpacing.md),
                  DropdownButtonFormField<String>(
                    value: selectedType,
                    decoration: const InputDecoration(
                        labelText: 'Type', border: OutlineInputBorder()),
                    items: const [
                      DropdownMenuItem(
                          value: 'offline', child: Text('Offline')),
                      DropdownMenuItem(value: 'online', child: Text('Online')),
                    ],
                    onChanged: (value) => setState(() => selectedType = value!),
                  ),
                  SizedBox(height: AppSpacing.md),
                  TextField(
                    controller: locationController,
                    decoration: InputDecoration(
                      labelText: selectedType == 'online'
                          ? 'Meeting Platform'
                          : 'Location *',
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  if (selectedType == 'online') ...[
                    SizedBox(height: AppSpacing.md),
                    TextField(
                      controller: meetingLinkController,
                      decoration: const InputDecoration(
                          labelText: 'Meeting Link',
                          border: OutlineInputBorder()),
                    ),
                  ],
                  SizedBox(height: AppSpacing.md),
                  TextField(
                    controller: maxParticipantsController,
                    decoration: const InputDecoration(
                        labelText: 'Max Participants',
                        border: OutlineInputBorder()),
                    keyboardType: TextInputType.number,
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel')),
            ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Create')),
          ],
        ),
      ),
    );

    if (confirmed == true && selectedInstructor != null) {
      try {
        final currentUser = FirebaseAuth.instance.currentUser;
        if (currentUser == null) return;

        await _scheduleService.createSchedule(
          title: titleController.text,
          description: descController.text,
          instructor: selectedInstructor!.displayName,
          instructorId: selectedInstructor!.id,
          date: selectedDate,
          startTime:
              '${startTime.hour.toString().padLeft(2, '0')}:${startTime.minute.toString().padLeft(2, '0')}',
          endTime:
              '${endTime.hour.toString().padLeft(2, '0')}:${endTime.minute.toString().padLeft(2, '0')}',
          location: locationController.text,
          type: selectedType,
          meetingLink:
              selectedType == 'online' ? meetingLinkController.text : null,
          maxParticipants: int.tryParse(maxParticipantsController.text) ?? 100,
          createdBy: currentUser.uid,
        );

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Event created successfully')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
          );
        }
      }
    }
  }

  Future<void> _editSchedule(ScheduleModel schedule) async {
    // Load instructors
    final users = await _userService.getAllUsers();
    final instructors = users
        .where((u) => u.status == 'approved' && u.role == 'instructor')
        .toList();

    if (instructors.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Belum ada instructor tersedia'),
            backgroundColor: Colors.orange,
          ),
        );
      }
      return;
    }

    final titleController = TextEditingController(text: schedule.title);
    final descController = TextEditingController(text: schedule.description);
    final locationController = TextEditingController(text: schedule.location);
    final meetingLinkController =
        TextEditingController(text: schedule.meetingLink);
    final maxParticipantsController =
        TextEditingController(text: schedule.maxParticipants.toString());

    DateTime selectedDate = schedule.date;
    TimeOfDay startTime = TimeOfDay(
      hour: int.parse(schedule.startTime.split(':')[0]),
      minute: int.parse(schedule.startTime.split(':')[1]),
    );
    TimeOfDay endTime = TimeOfDay(
      hour: int.parse(schedule.endTime.split(':')[0]),
      minute: int.parse(schedule.endTime.split(':')[1]),
    );
    String selectedType = schedule.type;
    UserModel? selectedInstructor = instructors.firstWhere(
      (i) => i.id == schedule.instructorId,
      orElse: () => instructors.first,
    );

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Edit Event'),
          content: SingleChildScrollView(
            child: SizedBox(
              width: MediaQuery.of(context).size.width * 0.9,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: titleController,
                    decoration: const InputDecoration(
                        labelText: 'Event Title *',
                        border: OutlineInputBorder()),
                  ),
                  SizedBox(height: AppSpacing.md),
                  TextField(
                    controller: descController,
                    decoration: const InputDecoration(
                        labelText: 'Description *',
                        border: OutlineInputBorder()),
                    maxLines: 3,
                  ),
                  SizedBox(height: AppSpacing.md),
                  // Instructor Dropdown
                  DropdownButtonFormField<UserModel>(
                    value: selectedInstructor,
                    decoration: const InputDecoration(
                      labelText: 'Instructor *',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.person),
                    ),
                    items: instructors.map((instructor) {
                      return DropdownMenuItem(
                        value: instructor,
                        child: Text(instructor.displayName),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() => selectedInstructor = value);
                    },
                  ),
                  SizedBox(height: AppSpacing.md),
                  ListTile(
                    title: Text(
                        'Date: ${DateFormat('dd MMM yyyy').format(selectedDate)}'),
                    trailing: const Icon(Icons.calendar_today),
                    onTap: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: selectedDate,
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 365)),
                      );
                      if (date != null) setState(() => selectedDate = date);
                    },
                  ),
                  ListTile(
                    title: Text('Start: ${startTime.format(context)}'),
                    trailing: const Icon(Icons.access_time),
                    onTap: () async {
                      final time = await showTimePicker(
                          context: context, initialTime: startTime);
                      if (time != null) setState(() => startTime = time);
                    },
                  ),
                  ListTile(
                    title: Text('End: ${endTime.format(context)}'),
                    trailing: const Icon(Icons.access_time),
                    onTap: () async {
                      final time = await showTimePicker(
                          context: context, initialTime: endTime);
                      if (time != null) setState(() => endTime = time);
                    },
                  ),
                  SizedBox(height: AppSpacing.md),
                  DropdownButtonFormField<String>(
                    value: selectedType,
                    decoration: const InputDecoration(
                        labelText: 'Type', border: OutlineInputBorder()),
                    items: const [
                      DropdownMenuItem(
                          value: 'offline', child: Text('Offline')),
                      DropdownMenuItem(value: 'online', child: Text('Online')),
                    ],
                    onChanged: (value) => setState(() => selectedType = value!),
                  ),
                  SizedBox(height: AppSpacing.md),
                  TextField(
                    controller: locationController,
                    decoration: InputDecoration(
                      labelText: selectedType == 'online'
                          ? 'Meeting Platform'
                          : 'Location *',
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  if (selectedType == 'online') ...[
                    SizedBox(height: AppSpacing.md),
                    TextField(
                      controller: meetingLinkController,
                      decoration: const InputDecoration(
                          labelText: 'Meeting Link',
                          border: OutlineInputBorder()),
                    ),
                  ],
                  SizedBox(height: AppSpacing.md),
                  TextField(
                    controller: maxParticipantsController,
                    decoration: const InputDecoration(
                        labelText: 'Max Participants',
                        border: OutlineInputBorder()),
                    keyboardType: TextInputType.number,
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel')),
            ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Update')),
          ],
        ),
      ),
    );

    if (confirmed == true && selectedInstructor != null) {
      try {
        await _scheduleService.updateSchedule(schedule.id, {
          'title': titleController.text,
          'description': descController.text,
          'instructor': selectedInstructor!.displayName,
          'instructorId': selectedInstructor!.id,
          'date': selectedDate,
          'startTime':
              '${startTime.hour.toString().padLeft(2, '0')}:${startTime.minute.toString().padLeft(2, '0')}',
          'endTime':
              '${endTime.hour.toString().padLeft(2, '0')}:${endTime.minute.toString().padLeft(2, '0')}',
          'location': locationController.text,
          'type': selectedType,
          'meetingLink':
              selectedType == 'online' ? meetingLinkController.text : null,
          'maxParticipants':
              int.tryParse(maxParticipantsController.text) ?? 100,
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Event updated successfully')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
          );
        }
      }
    }
  }

  Future<void> _cancelSchedule(ScheduleModel schedule) async {
    final reasonController = TextEditingController();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel Event'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Are you sure you want to cancel "${schedule.title}"?'),
            SizedBox(height: AppSpacing.md),
            TextField(
              controller: reasonController,
              decoration: const InputDecoration(
                labelText: 'Cancellation Reason (optional)',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('No')),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            child: const Text('Cancel Event'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await _scheduleService.cancelSchedule(
            schedule.id, reasonController.text);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Event cancelled')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
          );
        }
      }
    }
  }

  Future<void> _deleteSchedule(ScheduleModel schedule) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Event'),
        content: Text(
            'Are you sure you want to delete "${schedule.title}"? This action cannot be undone.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await _scheduleService.deleteSchedule(schedule.id);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Event deleted')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
          );
        }
      }
    }
  }
}
