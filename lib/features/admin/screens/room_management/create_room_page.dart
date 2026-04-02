import 'package:flutter/material.dart';
import '../../../../core/constants/constants.dart';
import '../../../../core/services/services_exports.dart';
import '../../../../core/models/room_model.dart';

class CreateRoomPage extends StatefulWidget {
  final RoomModel? room;

  const CreateRoomPage({super.key, this.room});

  @override
  State<CreateRoomPage> createState() => _CreateRoomPageState();
}

class _CreateRoomPageState extends State<CreateRoomPage> {
  final _formKey = GlobalKey<FormState>();
  final _roomService = RoomService();

  late TextEditingController _nameController;
  late TextEditingController _locationController;
  late TextEditingController _capacityController;
  late TextEditingController _facilitiesController;

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.room?.name ?? '');
    _locationController =
        TextEditingController(text: widget.room?.location ?? '');
    _capacityController =
        TextEditingController(text: widget.room?.capacity.toString() ?? '30');
    _facilitiesController =
        TextEditingController(text: widget.room?.facilities ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _locationController.dispose();
    _capacityController.dispose();
    _facilitiesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.room != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Room' : 'Create Room'),
        backgroundColor: AppColors.primary,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            // Room Name
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Room Name',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.meeting_room),
                hintText: 'e.g., Lab Komputer 1',
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter room name';
                }
                return null;
              },
            ),
            SizedBox(height: AppSpacing.lg),

            // Location
            TextFormField(
              controller: _locationController,
              decoration: const InputDecoration(
                labelText: 'Location',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.location_on),
                hintText: 'e.g., Lantai 2, Gedung A',
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter location';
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
                hintText: 'Number of seats',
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

            // Facilities
            TextFormField(
              controller: _facilitiesController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Facilities (Optional)',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.devices),
                hintText: 'e.g., AC, Projector, Whiteboard, WiFi',
              ),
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
                    ? const CircularProgressIndicator(
                        color: AppColors.cardBackground)
                    : Text(isEdit ? 'Update Room' : 'Create Room'),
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
      if (widget.room == null) {
        // Create new room
        await _roomService.createRoom(
          name: _nameController.text.trim(),
          location: _locationController.text.trim(),
          capacity: int.parse(_capacityController.text),
          facilities: _facilitiesController.text.trim().isEmpty
              ? null
              : _facilitiesController.text.trim(),
        );
      } else {
        // Update existing room
        await _roomService.updateRoom(
          roomId: widget.room!.id,
          name: _nameController.text.trim(),
          location: _locationController.text.trim(),
          capacity: int.parse(_capacityController.text),
          facilities: _facilitiesController.text.trim().isEmpty
              ? null
              : _facilitiesController.text.trim(),
        );
      }

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.room == null
                ? 'Room created successfully'
                : 'Room updated successfully'),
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
