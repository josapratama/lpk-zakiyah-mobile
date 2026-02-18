import 'package:cloud_firestore/cloud_firestore.dart';

/// Model untuk Ruangan
class RoomModel {
  final String id;
  final String name;
  final String location;
  final int capacity;
  final String? facilities; // AC, Projector, Whiteboard, etc
  final String status; // available, maintenance, unavailable
  final DateTime createdAt;
  final DateTime updatedAt;

  RoomModel({
    required this.id,
    required this.name,
    required this.location,
    required this.capacity,
    this.facilities,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  factory RoomModel.fromJson(Map<String, dynamic> json, String id) {
    return RoomModel(
      id: id,
      name: json['name'] ?? '',
      location: json['location'] ?? '',
      capacity: json['capacity'] ?? 0,
      facilities: json['facilities'],
      status: json['status'] ?? 'available',
      createdAt: (json['createdAt'] as Timestamp).toDate(),
      updatedAt: (json['updatedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'location': location,
      'capacity': capacity,
      'facilities': facilities,
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  bool get isAvailable => status == 'available';
}
