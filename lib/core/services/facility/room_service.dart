import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/room_model.dart';

class RoomService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'rooms';

  /// Create new room
  Future<String> createRoom({
    required String name,
    required String location,
    required int capacity,
    String? facilities,
  }) async {
    try {
      final now = DateTime.now();
      final docRef = await _firestore.collection(_collection).add({
        'name': name,
        'location': location,
        'capacity': capacity,
        'facilities': facilities,
        'status': 'available',
        'createdAt': Timestamp.fromDate(now),
        'updatedAt': Timestamp.fromDate(now),
      });

      return docRef.id;
    } catch (e) {
      throw Exception('Failed to create room: $e');
    }
  }

  /// Update room
  Future<void> updateRoom({
    required String roomId,
    required String name,
    required String location,
    required int capacity,
    String? facilities,
  }) async {
    try {
      await _firestore.collection(_collection).doc(roomId).update({
        'name': name,
        'location': location,
        'capacity': capacity,
        'facilities': facilities,
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });
    } catch (e) {
      throw Exception('Failed to update room: $e');
    }
  }

  /// Delete room
  Future<void> deleteRoom(String roomId) async {
    try {
      await _firestore.collection(_collection).doc(roomId).delete();
    } catch (e) {
      throw Exception('Failed to delete room: $e');
    }
  }

  /// Get all rooms
  Stream<List<RoomModel>> getAllRooms() {
    return _firestore.collection(_collection).snapshots().map((snapshot) {
      // Get all rooms and sort in client side to avoid index requirement
      final rooms = snapshot.docs
          .map((doc) => RoomModel.fromJson(doc.data(), doc.id))
          .toList();

      // Sort by name
      rooms.sort((a, b) => a.name.compareTo(b.name));

      return rooms;
    });
  }

  /// Get available rooms
  Stream<List<RoomModel>> getAvailableRooms() {
    return _firestore.collection(_collection).snapshots().map((snapshot) {
      // Get all rooms and filter + sort in client side to avoid index requirement
      final rooms = snapshot.docs
          .map((doc) => RoomModel.fromJson(doc.data(), doc.id))
          .where((room) => room.status == 'available')
          .toList();

      // Sort by name
      rooms.sort((a, b) => a.name.compareTo(b.name));

      return rooms;
    });
  }

  /// Get room by ID
  Future<RoomModel?> getRoomById(String roomId) async {
    try {
      final doc = await _firestore.collection(_collection).doc(roomId).get();
      if (!doc.exists) return null;
      return RoomModel.fromJson(doc.data()!, doc.id);
    } catch (e) {
      throw Exception('Failed to get room: $e');
    }
  }

  /// Update room status
  Future<void> updateRoomStatus(String roomId, String status) async {
    try {
      await _firestore.collection(_collection).doc(roomId).update({
        'status': status,
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });
    } catch (e) {
      throw Exception('Failed to update room status: $e');
    }
  }

  /// Check room availability for specific time
  Future<bool> isRoomAvailable({
    required String roomId,
    required DateTime date,
    required String startTime,
    required String endTime,
  }) async {
    try {
      // Check if room has any schedule at that time
      final schedules = await _firestore
          .collection('recurring_schedules')
          .where('roomId', isEqualTo: roomId)
          .where('status', isEqualTo: 'active')
          .get();

      for (var doc in schedules.docs) {
        final schedule = doc.data();
        final validFrom = (schedule['validFrom'] as Timestamp).toDate();
        final validUntil = (schedule['validUntil'] as Timestamp).toDate();
        final daysOfWeek = List<int>.from(schedule['daysOfWeek'] ?? []);

        // Check if date is in range and day matches
        if (date.isAfter(validFrom) &&
            date.isBefore(validUntil) &&
            daysOfWeek.contains(date.weekday)) {
          // Check time overlap
          final scheduleStart = schedule['startTime'] as String;
          final scheduleEnd = schedule['endTime'] as String;

          if (_timeOverlaps(startTime, endTime, scheduleStart, scheduleEnd)) {
            return false; // Room is occupied
          }
        }
      }

      return true; // Room is available
    } catch (e) {
      throw Exception('Failed to check room availability: $e');
    }
  }

  /// Check if two time ranges overlap
  bool _timeOverlaps(String start1, String end1, String start2, String end2) {
    final s1 = _timeToMinutes(start1);
    final e1 = _timeToMinutes(end1);
    final s2 = _timeToMinutes(start2);
    final e2 = _timeToMinutes(end2);

    return (s1 < e2 && e1 > s2);
  }

  /// Convert time string to minutes
  int _timeToMinutes(String time) {
    final parts = time.split(':');
    return int.parse(parts[0]) * 60 + int.parse(parts[1]);
  }
}
