import 'package:flutter/material.dart';
import '../../../../core/services/services_exports.dart';
import '../../../../core/models/room_model.dart';
import 'create_room_page.dart';
import 'package:lpkzkyh/core/constants/constants.dart';

class RoomManagementPage extends StatefulWidget {
  const RoomManagementPage({super.key});

  @override
  State<RoomManagementPage> createState() => _RoomManagementPageState();
}

class _RoomManagementPageState extends State<RoomManagementPage> {
  final _roomService = RoomService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Room Management'),
        backgroundColor: Colors.teal,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const CreateRoomPage()),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Add Room'),
        backgroundColor: Colors.teal,
      ),
      body: StreamBuilder<List<RoomModel>>(
        stream: _roomService.getAllRooms(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final rooms = snapshot.data ?? [];

          if (rooms.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.meeting_room, size: 64, color: Colors.grey),
                  SizedBox(height: AppSpacing.lg),
                  Text(
                    'No rooms yet',
                    style: TextStyle(fontSize: AppTypography.headlineSmall, color: Colors.grey),
                  ),
                  SizedBox(height: AppSpacing.sm),
                  Text(
                    'Tap + to create your first room',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(AppSpacing.lg),
            itemCount: rooms.length,
            itemBuilder: (context, index) {
              final room = rooms[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: _getStatusColor(room.status),
                    child: const Icon(Icons.meeting_room, color: AppColors.cardBackground),
                  ),
                  title: Text(
                    room.name,
                    style: const TextStyle(fontWeight: AppTypography.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: AppSpacing.xs),
                      Row(
                        children: [
                          const Icon(Icons.location_on, size: 14),
                          SizedBox(width: AppSpacing.xs),
                          Text(room.location),
                        ],
                      ),
                      Row(
                        children: [
                          const Icon(Icons.people, size: 14),
                          SizedBox(width: AppSpacing.xs),
                          Text('Capacity: ${room.capacity}'),
                        ],
                      ),
                      if (room.facilities != null) ...[
                        Row(
                          children: [
                            const Icon(Icons.devices, size: 14),
                            SizedBox(width: AppSpacing.xs),
                            Expanded(
                              child: Text(
                                room.facilities!,
                                style: const TextStyle(fontSize: AppTypography.labelMedium),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                  trailing: PopupMenuButton(
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(Icons.edit, size: 18),
                            SizedBox(width: AppSpacing.sm),
                            Text('Edit'),
                          ],
                        ),
                      ),
                      PopupMenuItem(
                        value: 'status',
                        child: Row(
                          children: [
                            Icon(Icons.toggle_on, size: 18),
                            SizedBox(width: AppSpacing.sm),
                            Text(room.isAvailable
                                ? 'Set Unavailable'
                                : 'Set Available'),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete, size: AppSpacing.iconSm, color: Colors.red),
                            SizedBox(width: AppSpacing.sm),
                            Text('Delete', style: TextStyle(color: Colors.red)),
                          ],
                        ),
                      ),
                    ],
                    onSelected: (value) {
                      switch (value) {
                        case 'edit':
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => CreateRoomPage(room: room),
                            ),
                          );
                          break;
                        case 'status':
                          _toggleStatus(room);
                          break;
                        case 'delete':
                          _deleteRoom(room);
                          break;
                      }
                    },
                  ),
                  isThreeLine: true,
                ),
              );
            },
          );
        },
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'available':
        return Colors.green;
      case 'maintenance':
        return Colors.orange;
      case 'unavailable':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Future<void> _toggleStatus(RoomModel room) async {
    try {
      final newStatus = room.isAvailable ? 'unavailable' : 'available';
      await _roomService.updateRoomStatus(room.id, newStatus);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Room status updated to $newStatus')),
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

  Future<void> _deleteRoom(RoomModel room) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Room'),
        content: Text('Are you sure you want to delete "${room.name}"?'),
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
        await _roomService.deleteRoom(room.id);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Room deleted successfully')),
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
