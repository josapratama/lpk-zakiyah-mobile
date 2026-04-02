import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/services/services_exports.dart';
import '../../../../core/models/recurring_schedule_model.dart';
import '../../../../core/models/class_model.dart';
import '../../../../core/models/room_model.dart';
import 'package:lpkzkyh/core/constants/constants.dart';

class CreateRecurringSchedulePage extends StatefulWidget {
  final RecurringScheduleModel? schedule;

  const CreateRecurringSchedulePage({super.key, this.schedule});

  @override
  State<CreateRecurringSchedulePage> createState() =>
      _CreateRecurringSchedulePageState();
}

class _CreateRecurringSchedulePageState
    extends State<CreateRecurringSchedulePage> {
  final _formKey = GlobalKey<FormState>();
  final _scheduleService = RecurringScheduleService();
  final _classService = ClassService();
  final _roomService = RoomService();
  final _qrService = ClassQRService();

  String? _selectedClassId;
  String? _selectedClassName;
  String? _selectedInstructorId;
  String? _selectedInstructorName;
  String? _selectedRoomId;
  String? _selectedRoomName;

  final List<int> _selectedDays = [];
  TimeOfDay _startTime = const TimeOfDay(hour: 9, minute: 0);
  TimeOfDay _endTime = const TimeOfDay(hour: 11, minute: 0);
  DateTime _validFrom = DateTime.now();
  DateTime _validUntil = DateTime.now().add(const Duration(days: 90));

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.schedule != null) {
      _selectedClassId = widget.schedule!.classId;
      _selectedClassName = widget.schedule!.className;
      _selectedInstructorId = widget.schedule!.instructorId;
      _selectedInstructorName = widget.schedule!.instructorName;
      _selectedRoomId = widget.schedule!.roomId;
      _selectedRoomName = widget.schedule!.roomName;
      _selectedDays.addAll(widget.schedule!.daysOfWeek);
      _validFrom = widget.schedule!.validFrom;
      _validUntil = widget.schedule!.validUntil;

      // Parse time
      final startParts = widget.schedule!.startTime.split(':');
      _startTime = TimeOfDay(
          hour: int.parse(startParts[0]), minute: int.parse(startParts[1]));
      final endParts = widget.schedule!.endTime.split(':');
      _endTime = TimeOfDay(
          hour: int.parse(endParts[0]), minute: int.parse(endParts[1]));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.schedule != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Schedule' : 'Create Recurring Schedule'),
        backgroundColor: Colors.indigo,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            // Class Selection
            StreamBuilder<List<ClassModel>>(
              stream: _classService.getActiveClasses(),
              builder: (context, snapshot) {
                final classes = snapshot.data ?? [];
                return DropdownButtonFormField<String>(
                  value: _selectedClassId,
                  decoration: const InputDecoration(
                    labelText: 'Select Class',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.class_),
                  ),
                  items: classes.map((classItem) {
                    return DropdownMenuItem(
                      value: classItem.id,
                      child: Text(classItem.name),
                    );
                  }).toList(),
                  onChanged: (value) {
                    final selectedClass =
                        classes.firstWhere((c) => c.id == value);
                    setState(() {
                      _selectedClassId = value;
                      _selectedClassName = selectedClass.name;
                      _selectedInstructorId = selectedClass.instructorId;
                      _selectedInstructorName = selectedClass.instructorName;
                    });
                  },
                  validator: (value) {
                    if (value == null) {
                      return 'Please select a class';
                    }
                    return null;
                  },
                );
              },
            ),
            SizedBox(height: AppSpacing.lg),

            // Days of Week Selection
            const Text(
              'Select Days',
              style: TextStyle(fontSize: AppTypography.titleLarge, fontWeight: AppTypography.bold),
            ),
            SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: 8,
              children: [
                _buildDayChip(1, 'Sen'),
                _buildDayChip(2, 'Sel'),
                _buildDayChip(3, 'Rab'),
                _buildDayChip(4, 'Kam'),
                _buildDayChip(5, 'Jum'),
                _buildDayChip(6, 'Sab'),
                _buildDayChip(7, 'Min'),
              ],
            ),
            if (_selectedDays.isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text(
                  'Please select at least one day',
                  style: TextStyle(color: Colors.red, fontSize: AppTypography.labelMedium),
                ),
              ),
            SizedBox(height: AppSpacing.lg),

            // Time Selection
            Row(
              children: [
                Expanded(
                  child: ListTile(
                    title: const Text('Start Time'),
                    subtitle: Text(_startTime.format(context)),
                    leading: const Icon(Icons.access_time),
                    shape: RoundedRectangleBorder(
                      borderRadius: AppSpacing.roundedSm,
                      side: BorderSide(color: AppColors.divider!),
                    ),
                    onTap: () async {
                      final time = await showTimePicker(
                        context: context,
                        initialTime: _startTime,
                      );
                      if (time != null) {
                        setState(() => _startTime = time);
                      }
                    },
                  ),
                ),
                SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: ListTile(
                    title: const Text('End Time'),
                    subtitle: Text(_endTime.format(context)),
                    leading: const Icon(Icons.access_time),
                    shape: RoundedRectangleBorder(
                      borderRadius: AppSpacing.roundedSm,
                      side: BorderSide(color: AppColors.divider!),
                    ),
                    onTap: () async {
                      final time = await showTimePicker(
                        context: context,
                        initialTime: _endTime,
                      );
                      if (time != null) {
                        setState(() => _endTime = time);
                      }
                    },
                  ),
                ),
              ],
            ),
            SizedBox(height: AppSpacing.lg),

            // Room Selection
            StreamBuilder<List<RoomModel>>(
              stream: _roomService.getAvailableRooms(),
              builder: (context, snapshot) {
                final rooms = snapshot.data ?? [];
                return DropdownButtonFormField<String>(
                  value: _selectedRoomId,
                  decoration: const InputDecoration(
                    labelText: 'Room',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.room),
                  ),
                  items: [
                    const DropdownMenuItem(
                      value: null,
                      child: Text('No Room'),
                    ),
                    ...rooms.map((room) {
                      return DropdownMenuItem(
                        value: room.id,
                        child: Text('${room.name} (${room.capacity} seats)'),
                      );
                    }),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _selectedRoomId = value;
                      _selectedRoomName = value == null
                          ? null
                          : rooms.firstWhere((r) => r.id == value).name;
                    });
                  },
                );
              },
            ),
            SizedBox(height: AppSpacing.lg),

            // Valid From
            ListTile(
              title: const Text('Valid From'),
              subtitle: Text(DateFormat('dd MMMM yyyy').format(_validFrom)),
              leading: const Icon(Icons.calendar_today),
              trailing: const Icon(Icons.edit),
              shape: RoundedRectangleBorder(
                borderRadius: AppSpacing.roundedSm,
                side: BorderSide(color: AppColors.divider!),
              ),
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: _validFrom,
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
                );
                if (date != null) {
                  setState(() => _validFrom = date);
                }
              },
            ),
            SizedBox(height: AppSpacing.lg),

            // Valid Until
            ListTile(
              title: const Text('Valid Until'),
              subtitle: Text(DateFormat('dd MMMM yyyy').format(_validUntil)),
              leading: const Icon(Icons.event),
              trailing: const Icon(Icons.edit),
              shape: RoundedRectangleBorder(
                borderRadius: AppSpacing.roundedSm,
                side: BorderSide(color: AppColors.divider!),
              ),
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: _validUntil,
                  firstDate: _validFrom,
                  lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
                );
                if (date != null) {
                  setState(() => _validUntil = date);
                }
              },
            ),
            SizedBox(height: AppSpacing.xxl),

            // Submit Button
            SizedBox(
              height: 50,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.indigo,
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: AppColors.cardBackground)
                    : Text(isEdit ? 'Update Schedule' : 'Create Schedule'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDayChip(int day, String label) {
    final isSelected = _selectedDays.contains(day);
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          if (selected) {
            _selectedDays.add(day);
            _selectedDays.sort();
          } else {
            _selectedDays.remove(day);
          }
        });
      },
      selectedColor: Colors.indigo,
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : Colors.black,
      ),
    );
  }

  String _formatTime(TimeOfDay time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedDays.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select at least one day')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Check for conflicts
      final hasConflict = await _scheduleService.hasConflict(
        roomId: _selectedRoomId,
        daysOfWeek: _selectedDays,
        startTime: _formatTime(_startTime),
        endTime: _formatTime(_endTime),
        validFrom: _validFrom,
        validUntil: _validUntil,
        excludeScheduleId: widget.schedule?.id,
      );

      if (hasConflict) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content:
                  Text('Schedule conflict detected! Room is already booked.'),
              backgroundColor: Colors.red,
            ),
          );
        }
        setState(() => _isLoading = false);
        return;
      }

      if (widget.schedule == null) {
        // Create new schedule
        final scheduleId = await _scheduleService.createRecurringSchedule(
          classId: _selectedClassId!,
          className: _selectedClassName!,
          instructorId: _selectedInstructorId!,
          instructorName: _selectedInstructorName!,
          roomId: _selectedRoomId,
          roomName: _selectedRoomName,
          daysOfWeek: _selectedDays,
          startTime: _formatTime(_startTime),
          endTime: _formatTime(_endTime),
          validFrom: _validFrom,
          validUntil: _validUntil,
        );

        // Auto-generate QR codes for the next 2 weeks
        try {
          final schedule = await _scheduleService.getScheduleById(scheduleId);
          if (schedule != null) {
            await _qrService.generateQRCodesForNextWeeks(schedule, 2);
          }
        } catch (e) {
          // Log error but don't fail the schedule creation
          debugPrint('Failed to generate QR codes: $e');
        }
      } else {
        // Update existing schedule
        await _scheduleService.updateRecurringSchedule(
          scheduleId: widget.schedule!.id,
          classId: _selectedClassId!,
          className: _selectedClassName!,
          instructorId: _selectedInstructorId!,
          instructorName: _selectedInstructorName!,
          roomId: _selectedRoomId,
          roomName: _selectedRoomName,
          daysOfWeek: _selectedDays,
          startTime: _formatTime(_startTime),
          endTime: _formatTime(_endTime),
          validFrom: _validFrom,
          validUntil: _validUntil,
        );

        // Regenerate QR codes for updated schedule
        try {
          final schedule =
              await _scheduleService.getScheduleById(widget.schedule!.id);
          if (schedule != null) {
            await _qrService.generateQRCodesForNextWeeks(schedule, 2);
          }
        } catch (e) {
          debugPrint('Failed to regenerate QR codes: $e');
        }
      }

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.schedule == null
                ? 'Schedule created successfully'
                : 'Schedule updated successfully'),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }
}
