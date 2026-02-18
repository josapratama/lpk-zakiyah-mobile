import 'package:cloud_firestore/cloud_firestore.dart';

/// Model untuk Group Chat dalam Kelas
class ClassChatModel {
  final String id;
  final String classId;
  final String senderId;
  final String senderName;
  final String senderRole; // student, instructor, admin
  final String message;
  final String? imageUrl;
  final String? fileUrl;
  final String? fileName;
  final DateTime sentAt;
  final bool isRead;

  ClassChatModel({
    required this.id,
    required this.classId,
    required this.senderId,
    required this.senderName,
    required this.senderRole,
    required this.message,
    this.imageUrl,
    this.fileUrl,
    this.fileName,
    required this.sentAt,
    this.isRead = false,
  });

  factory ClassChatModel.fromJson(Map<String, dynamic> json, String id) {
    return ClassChatModel(
      id: id,
      classId: json['classId'] ?? '',
      senderId: json['senderId'] ?? '',
      senderName: json['senderName'] ?? '',
      senderRole: json['senderRole'] ?? 'student',
      message: json['message'] ?? '',
      imageUrl: json['imageUrl'],
      fileUrl: json['fileUrl'],
      fileName: json['fileName'],
      sentAt: (json['sentAt'] as Timestamp).toDate(),
      isRead: json['isRead'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'classId': classId,
      'senderId': senderId,
      'senderName': senderName,
      'senderRole': senderRole,
      'message': message,
      'imageUrl': imageUrl,
      'fileUrl': fileUrl,
      'fileName': fileName,
      'sentAt': Timestamp.fromDate(sentAt),
      'isRead': isRead,
    };
  }

  bool get hasAttachment => imageUrl != null || fileUrl != null;
}
