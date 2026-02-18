import 'package:cloud_firestore/cloud_firestore.dart';

/// Model for auto-generated QR codes for class attendance
class ClassQRCodeModel {
  final String id;
  final String classId;
  final String className;
  final DateTime classDate;
  final DateTime startTime;
  final DateTime endTime;
  final DateTime qrValidFrom; // QR valid from (startTime - buffer)
  final DateTime qrValidUntil; // QR valid until (endTime)
  final String qrCodeData; // Unique QR code data
  final bool isActive;
  final DateTime createdAt;

  ClassQRCodeModel({
    required this.id,
    required this.classId,
    required this.className,
    required this.classDate,
    required this.startTime,
    required this.endTime,
    required this.qrValidFrom,
    required this.qrValidUntil,
    required this.qrCodeData,
    this.isActive = true,
    required this.createdAt,
  });

  // Check if QR code is currently valid
  bool get isValid {
    final now = DateTime.now();
    return isActive && now.isAfter(qrValidFrom) && now.isBefore(qrValidUntil);
  }

  // Check if QR code is expired
  bool get isExpired {
    return DateTime.now().isAfter(qrValidUntil);
  }

  // From Firestore
  factory ClassQRCodeModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ClassQRCodeModel(
      id: doc.id,
      classId: data['classId'] ?? '',
      className: data['className'] ?? '',
      classDate: (data['classDate'] as Timestamp).toDate(),
      startTime: (data['startTime'] as Timestamp).toDate(),
      endTime: (data['endTime'] as Timestamp).toDate(),
      qrValidFrom: (data['qrValidFrom'] as Timestamp).toDate(),
      qrValidUntil: (data['qrValidUntil'] as Timestamp).toDate(),
      qrCodeData: data['qrCodeData'] ?? '',
      isActive: data['isActive'] ?? true,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  // To Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'classId': classId,
      'className': className,
      'classDate': Timestamp.fromDate(classDate),
      'startTime': Timestamp.fromDate(startTime),
      'endTime': Timestamp.fromDate(endTime),
      'qrValidFrom': Timestamp.fromDate(qrValidFrom),
      'qrValidUntil': Timestamp.fromDate(qrValidUntil),
      'qrCodeData': qrCodeData,
      'isActive': isActive,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}

/// Model for QR code settings (admin configuration)
class QRCodeSettings {
  final String id;
  final int bufferMinutesBefore; // Minutes before class start
  final int bufferMinutesAfter; // Minutes after class end (usually 0)
  final bool autoGenerate; // Auto-generate QR codes
  final DateTime updatedAt;
  final String updatedBy;

  QRCodeSettings({
    required this.id,
    this.bufferMinutesBefore = 30,
    this.bufferMinutesAfter = 0,
    this.autoGenerate = true,
    required this.updatedAt,
    required this.updatedBy,
  });

  // From Firestore
  factory QRCodeSettings.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return QRCodeSettings(
      id: doc.id,
      bufferMinutesBefore: data['bufferMinutesBefore'] ?? 30,
      bufferMinutesAfter: data['bufferMinutesAfter'] ?? 0,
      autoGenerate: data['autoGenerate'] ?? true,
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
      updatedBy: data['updatedBy'] ?? '',
    );
  }

  // To Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'bufferMinutesBefore': bufferMinutesBefore,
      'bufferMinutesAfter': bufferMinutesAfter,
      'autoGenerate': autoGenerate,
      'updatedAt': Timestamp.fromDate(updatedAt),
      'updatedBy': updatedBy,
    };
  }
}
