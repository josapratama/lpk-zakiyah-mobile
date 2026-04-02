import 'package:flutter/material.dart';
import '../../../../core/services/services_exports.dart';
import '../../../../core/models/class_model.dart';
import '../../../../core/models/room_model.dart';
import 'package:lpkzkyh/core/constants/constants.dart';

class CreateClassPage extends StatefulWidget {
  final ClassModel? classItem;

  const CreateClassPage({super.key, this.classItem});

  @override
  State<CreateClassPage> createState() => _CreateClassPageState();
}

class _CreateClassPageState extends State<CreateClassPage> {
  final _formKey = GlobalKey<FormState>();
  final _classService = ClassService();
  final _roomService = RoomService();
  final _authService = AuthService();

  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  late TextEditingController _capacityController;

  String? _selectedRoomId;
  String? _selectedRoomName;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.classItem?.name ?? '');
    _descriptionController =
        TextEditingController(text: widget.classItem?.description ?? '');
    _capacityController = TextEditingController(
        text: widget.classItem?.capacity.toString() ?? '30');

    if (widget.classItem != null) {
      _selectedRoomId = widget.classItem!.roomId;
      _selectedRoomName = widget.classItem!.roomName;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _capacityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.classItem != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Class' : 'Create Class'),
        backgroundColor: AppColors.primary,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            // Class Name
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Class Name',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.class_),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter class name';
                }
                return null;
              },
            ),
            SizedBox(height: AppSpacing.lg),

            // Description
            TextFormField(
              controller: _descriptionController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Description',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.description),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter description';
                }
                return null;
              },
            ),
            SizedBox(height: AppSpacing.lg),

            // Capacity
            TextFormField(
              controller: _capacityController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Capacity',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.people),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter capacity';
                }
                if (int.tryParse(value) == null) {
                  return 'Please enter valid number';
                }
                return null;
              },
            ),
            SizedBox(height: AppSpacing.lg),

            // Room Selection (WAJIB)
            StreamBuilder<List<RoomModel>>(
              stream: _roomService.getAvailableRooms(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final rooms = snapshot.data ?? [];

                if (rooms.isEmpty) {
                  return Container(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.orange),
                      borderRadius: AppSpacing.roundedSm,
                    ),
                    child: const Text(
                      'No rooms available. Please create a room first.',
                      style: TextStyle(color: Colors.orange),
                    ),
                  );
                }

                return DropdownButtonFormField<String>(
                  value: _selectedRoomId,
                  decoration: const InputDecoration(
                    labelText: 'Room *',
                    hintText: 'Select a room',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.room),
                  ),
                  items: rooms.map((room) {
                    return DropdownMenuItem(
                      value: room.id,
                      child: Text(
                        '${room.name} (${room.capacity} seats) - ${room.location}',
                      ),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedRoomId = value;
                      _selectedRoomName = value == null
                          ? null
                          : rooms.firstWhere((r) => r.id == value).name;
                    });
                  },
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please select a room';
                    }
                    return null;
                  },
                );
              },
            ),
            SizedBox(height: AppSpacing.xxl),

            // Submit Button
            SizedBox(
              height: 50,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: AppColors.cardBackground)
                    : Text(isEdit ? 'Update Class' : 'Create Class'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final user = _authService.currentUser;
      if (user == null) throw Exception('Not logged in');

      // Use default dates (current date to 1 year from now)
      // Actual dates are managed in recurring schedules
      final defaultStartDate = DateTime.now();
      final defaultEndDate = DateTime.now().add(const Duration(days: 365));

      if (widget.classItem == null) {
        // Create new class
        await _classService.createClass(
          name: _nameController.text.trim(),
          description: _descriptionController.text.trim(),
          instructorId: user.uid,
          instructorName: user.displayName ?? 'Admin',
          roomId:
              _selectedRoomId!, // Safe because validator ensures it's not null
          roomName:
              _selectedRoomName!, // Safe because validator ensures it's not null
          capacity: int.parse(_capacityController.text),
          startDate: defaultStartDate,
          endDate: defaultEndDate,
        );
      } else {
        // Update existing class
        await _classService.updateClass(
          classId: widget.classItem!.id,
          name: _nameController.text.trim(),
          description: _descriptionController.text.trim(),
          instructorId: widget.classItem!.instructorId,
          instructorName: widget.classItem!.instructorName,
          roomId:
              _selectedRoomId!, // Safe because validator ensures it's not null
          roomName:
              _selectedRoomName!, // Safe because validator ensures it's not null
          capacity: int.parse(_capacityController.text),
          startDate: widget.classItem!.startDate,
          endDate: widget.classItem!.endDate,
        );
      }

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.classItem == null
                ? 'Class created successfully'
                : 'Class updated successfully'),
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
