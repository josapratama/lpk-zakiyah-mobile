import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/services/class_service.dart';
import '../../../core/services/room_service.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/models/class_model.dart';
import '../../../core/models/room_model.dart';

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

  DateTime _startDate = DateTime.now();
  DateTime _endDate = DateTime.now().add(const Duration(days: 90));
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
      _startDate = widget.classItem!.startDate;
      _endDate = widget.classItem!.endDate;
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
        backgroundColor: Colors.deepPurple,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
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
            const SizedBox(height: 16),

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
            const SizedBox(height: 16),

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
            const SizedBox(height: 16),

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
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.orange),
                      borderRadius: BorderRadius.circular(8),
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
            const SizedBox(height: 16),

            // Start Date
            ListTile(
              title: const Text('Start Date'),
              subtitle: Text(DateFormat('dd MMMM yyyy').format(_startDate)),
              leading: const Icon(Icons.calendar_today),
              trailing: const Icon(Icons.edit),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
                side: BorderSide(color: Colors.grey[300]!),
              ),
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: _startDate,
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
                );
                if (date != null) {
                  setState(() => _startDate = date);
                }
              },
            ),
            const SizedBox(height: 16),

            // End Date
            ListTile(
              title: const Text('End Date'),
              subtitle: Text(DateFormat('dd MMMM yyyy').format(_endDate)),
              leading: const Icon(Icons.event),
              trailing: const Icon(Icons.edit),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
                side: BorderSide(color: Colors.grey[300]!),
              ),
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: _endDate,
                  firstDate: _startDate,
                  lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
                );
                if (date != null) {
                  setState(() => _endDate = date);
                }
              },
            ),
            const SizedBox(height: 24),

            // Submit Button
            SizedBox(
              height: 50,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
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
          startDate: _startDate,
          endDate: _endDate,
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
          startDate: _startDate,
          endDate: _endDate,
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
