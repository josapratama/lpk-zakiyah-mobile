import 'package:cloud_firestore/cloud_firestore.dart';

class AttendanceModel {
  final String id;
  final String userId;
  final String userName;
  final String userEmail;
  final DateTime checkInTime;
  final String status; // 'hadir', 'terlambat', 'izin', 'sakit'
  final String? notes;
  final String? photoUrl;
  final GeoPoint? location; // Optional: lokasi absen
  final String qrCodeId; // ID QR Code yang di-scan

  AttendanceModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userEmail,
    required this.checkInTime,
    required this.status,
    this.notes,
    this.photoUrl,
    this.location,
    required this.qrCodeId,
  });

  // Convert to Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'userName': userName,
      'userEmail': userEmail,
      'checkInTime': Timestamp.fromDate(checkInTime),
      'status': status,
      'notes': notes,
      'photoUrl': photoUrl,
      'location': location,
      'qrCodeId': qrCodeId,
    };
  }

  // Create from Firestore
  factory AttendanceModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return AttendanceModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      userName: data['userName'] ?? '',
      userEmail: data['userEmail'] ?? '',
      checkInTime: (data['checkInTime'] as Timestamp).toDate(),
      status: data['status'] ?? 'hadir',
      notes: data['notes'],
      photoUrl: data['photoUrl'],
      location: data['location'],
      qrCodeId: data['qrCodeId'] ?? '',
    );
  }
}

class QRCodeModel {
  final String id;
  final String code; // QR Code string
  final String title; // e.g., "Kelas Flutter - 17 Feb 2026"
  final DateTime validFrom;
  final DateTime validUntil;
  final bool isActive;
  final String createdBy; // Admin user ID
  final DateTime createdAt;

  QRCodeModel({
    required this.id,
    required this.code,
    required this.title,
    required this.validFrom,
    required this.validUntil,
    required this.isActive,
    required this.createdBy,
    required this.createdAt,
  });

  // Convert to Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'code': code,
      'title': title,
      'validFrom': Timestamp.fromDate(validFrom),
      'validUntil': Timestamp.fromDate(validUntil),
      'isActive': isActive,
      'createdBy': createdBy,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  // Create from Firestore
  factory QRCodeModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return QRCodeModel(
      id: doc.id,
      code: data['code'] ?? '',
      title: data['title'] ?? '',
      validFrom: (data['validFrom'] as Timestamp).toDate(),
      validUntil: (data['validUntil'] as Timestamp).toDate(),
      isActive: data['isActive'] ?? false,
      createdBy: data['createdBy'] ?? '',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  // Check if QR Code is valid
  bool isValid() {
    final now = DateTime.now();
    return isActive && now.isAfter(validFrom) && now.isBefore(validUntil);
  }
}
