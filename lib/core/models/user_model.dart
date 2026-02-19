import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String id;
  final String email;
  final String displayName;
  final String? username; // Username unik
  final int usernameChangeCount; // Jumlah perubahan username (max 2)
  final String role; // 'admin' | 'user' | 'instructor'
  final String status; // 'pending' | 'approved' | 'rejected' | 'suspended'
  final String userType; // 'siswa' | 'karyawan' | 'admin'
  final String? phoneNumber;
  final String? address;
  final String? photoURL;
  final DateTime? registrationDate;
  final String? approvedBy;
  final DateTime? approvedAt;
  final String? rejectionReason;
  final String? suspensionReason;
  final DateTime? lastPasswordChange; // Tanggal terakhir ganti password
  final DateTime createdAt;
  final DateTime updatedAt;

  UserModel({
    required this.id,
    required this.email,
    required this.displayName,
    this.username,
    this.usernameChangeCount = 0,
    required this.role,
    required this.status,
    required this.userType,
    this.phoneNumber,
    this.address,
    this.photoURL,
    this.registrationDate,
    this.approvedBy,
    this.approvedAt,
    this.rejectionReason,
    this.suspensionReason,
    this.lastPasswordChange,
    required this.createdAt,
    required this.updatedAt,
  });

  // Computed properties
  bool get isPending => status == 'pending';
  bool get isApproved => status == 'approved';
  bool get isRejected => status == 'rejected';
  bool get isSuspended => status == 'suspended';
  bool get isAdmin => role == 'admin';
  bool get isInstructor => role == 'instructor';
  bool get isUser => role == 'user';
  bool get canLogin => isApproved && !isSuspended;
  bool get canChangeUsername => usernameChangeCount < 2;
  bool get canChangePassword {
    if (lastPasswordChange == null) return true;
    final daysSinceLastChange =
        DateTime.now().difference(lastPasswordChange!).inDays;
    return daysSinceLastChange >= 30; // 1 bulan = 30 hari
  }

  int get daysUntilPasswordChange {
    if (lastPasswordChange == null) return 0;
    final daysSinceLastChange =
        DateTime.now().difference(lastPasswordChange!).inDays;
    return 30 - daysSinceLastChange;
  }

  // JSON serialization
  factory UserModel.fromJson(Map<String, dynamic> json, String id) {
    return UserModel(
      id: id,
      email: json['email'] ?? '',
      displayName: json['displayName'] ?? '',
      username: json['username'],
      usernameChangeCount: json['usernameChangeCount'] ?? 0,
      role: json['role'] ?? 'user',
      status: json['status'] ?? 'pending',
      userType: json['userType'] ?? 'siswa',
      phoneNumber: json['phoneNumber'],
      address: json['address'],
      photoURL: json['photoURL'],
      registrationDate: json['registrationDate'] != null
          ? (json['registrationDate'] as Timestamp).toDate()
          : null,
      approvedBy: json['approvedBy'],
      approvedAt: json['approvedAt'] != null
          ? (json['approvedAt'] as Timestamp).toDate()
          : null,
      rejectionReason: json['rejectionReason'],
      suspensionReason: json['suspensionReason'],
      lastPasswordChange: json['lastPasswordChange'] != null
          ? (json['lastPasswordChange'] as Timestamp).toDate()
          : null,
      createdAt: json['createdAt'] != null
          ? (json['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? (json['updatedAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'displayName': displayName,
      'username': username,
      'usernameChangeCount': usernameChangeCount,
      'role': role,
      'status': status,
      'userType': userType,
      'phoneNumber': phoneNumber,
      'address': address,
      'photoURL': photoURL,
      'registrationDate': registrationDate != null
          ? Timestamp.fromDate(registrationDate!)
          : null,
      'approvedBy': approvedBy,
      'approvedAt': approvedAt != null ? Timestamp.fromDate(approvedAt!) : null,
      'rejectionReason': rejectionReason,
      'suspensionReason': suspensionReason,
      'lastPasswordChange': lastPasswordChange != null
          ? Timestamp.fromDate(lastPasswordChange!)
          : null,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  // Copy with method
  UserModel copyWith({
    String? id,
    String? email,
    String? displayName,
    String? username,
    int? usernameChangeCount,
    String? role,
    String? status,
    String? userType,
    String? phoneNumber,
    String? address,
    String? photoURL,
    DateTime? registrationDate,
    String? approvedBy,
    DateTime? approvedAt,
    String? rejectionReason,
    String? suspensionReason,
    DateTime? lastPasswordChange,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      username: username ?? this.username,
      usernameChangeCount: usernameChangeCount ?? this.usernameChangeCount,
      role: role ?? this.role,
      status: status ?? this.status,
      userType: userType ?? this.userType,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      address: address ?? this.address,
      photoURL: photoURL ?? this.photoURL,
      registrationDate: registrationDate ?? this.registrationDate,
      approvedBy: approvedBy ?? this.approvedBy,
      approvedAt: approvedAt ?? this.approvedAt,
      rejectionReason: rejectionReason ?? this.rejectionReason,
      suspensionReason: suspensionReason ?? this.suspensionReason,
      lastPasswordChange: lastPasswordChange ?? this.lastPasswordChange,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
