import 'package:cloud_firestore/cloud_firestore.dart';

/// Model for student absence request (izin/sakit)
class AbsenceRequestModel {
  final String id;
  final String studentId;
  final String studentName;
  final String classId;
  final String className;
  final DateTime absenceDate;
  final String reason; // 'sick', 'permission', 'other'
  final String description;
  final String? proofImageUrl; // Photo bukti
  final String status; // 'pending', 'approved', 'rejected'
  final String? reviewedBy; // Instructor ID
  final String? reviewedByName;
  final DateTime? reviewedAt;
  final String? reviewNote;
  final DateTime createdAt;

  AbsenceRequestModel({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.classId,
    required this.className,
    required this.absenceDate,
    required this.reason,
    required this.description,
    this.proofImageUrl,
    this.status = 'pending',
    this.reviewedBy,
    this.reviewedByName,
    this.reviewedAt,
    this.reviewNote,
    required this.createdAt,
  });

  bool get isPending => status == 'pending';
  bool get isApproved => status == 'approved';
  bool get isRejected => status == 'rejected';

  // From Firestore
  factory AbsenceRequestModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return AbsenceRequestModel(
      id: doc.id,
      studentId: data['studentId'] ?? '',
      studentName: data['studentName'] ?? '',
      classId: data['classId'] ?? '',
      className: data['className'] ?? '',
      absenceDate: (data['absenceDate'] as Timestamp).toDate(),
      reason: data['reason'] ?? 'other',
      description: data['description'] ?? '',
      proofImageUrl: data['proofImageUrl'],
      status: data['status'] ?? 'pending',
      reviewedBy: data['reviewedBy'],
      reviewedByName: data['reviewedByName'],
      reviewedAt: data['reviewedAt'] != null
          ? (data['reviewedAt'] as Timestamp).toDate()
          : null,
      reviewNote: data['reviewNote'],
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  // To Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'studentId': studentId,
      'studentName': studentName,
      'classId': classId,
      'className': className,
      'absenceDate': Timestamp.fromDate(absenceDate),
      'reason': reason,
      'description': description,
      'proofImageUrl': proofImageUrl,
      'status': status,
      'reviewedBy': reviewedBy,
      'reviewedByName': reviewedByName,
      'reviewedAt': reviewedAt != null ? Timestamp.fromDate(reviewedAt!) : null,
      'reviewNote': reviewNote,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  // Copy with
  AbsenceRequestModel copyWith({
    String? id,
    String? studentId,
    String? studentName,
    String? classId,
    String? className,
    DateTime? absenceDate,
    String? reason,
    String? description,
    String? proofImageUrl,
    String? status,
    String? reviewedBy,
    String? reviewedByName,
    DateTime? reviewedAt,
    String? reviewNote,
    DateTime? createdAt,
  }) {
    return AbsenceRequestModel(
      id: id ?? this.id,
      studentId: studentId ?? this.studentId,
      studentName: studentName ?? this.studentName,
      classId: classId ?? this.classId,
      className: className ?? this.className,
      absenceDate: absenceDate ?? this.absenceDate,
      reason: reason ?? this.reason,
      description: description ?? this.description,
      proofImageUrl: proofImageUrl ?? this.proofImageUrl,
      status: status ?? this.status,
      reviewedBy: reviewedBy ?? this.reviewedBy,
      reviewedByName: reviewedByName ?? this.reviewedByName,
      reviewedAt: reviewedAt ?? this.reviewedAt,
      reviewNote: reviewNote ?? this.reviewNote,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
