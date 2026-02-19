import 'package:cloud_firestore/cloud_firestore.dart';

class UserSettingsModel {
  final String userId;
  final NotificationSettings notifications;
  final PrivacySettings privacy;
  final DateTime updatedAt;

  UserSettingsModel({
    required this.userId,
    required this.notifications,
    required this.privacy,
    required this.updatedAt,
  });

  // From Firestore
  factory UserSettingsModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserSettingsModel(
      userId: doc.id,
      notifications: NotificationSettings.fromMap(
          data['notifications'] ?? NotificationSettings.defaults().toMap()),
      privacy: PrivacySettings.fromMap(
          data['privacy'] ?? PrivacySettings.defaults().toMap()),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  // To Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'notifications': notifications.toMap(),
      'privacy': privacy.toMap(),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  // Copy with
  UserSettingsModel copyWith({
    String? userId,
    NotificationSettings? notifications,
    PrivacySettings? privacy,
    DateTime? updatedAt,
  }) {
    return UserSettingsModel(
      userId: userId ?? this.userId,
      notifications: notifications ?? this.notifications,
      privacy: privacy ?? this.privacy,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // Default settings
  factory UserSettingsModel.defaults(String userId) {
    return UserSettingsModel(
      userId: userId,
      notifications: NotificationSettings.defaults(),
      privacy: PrivacySettings.defaults(),
      updatedAt: DateTime.now(),
    );
  }
}

class NotificationSettings {
  final bool chatEnabled;
  final bool newsEnabled;
  final bool scheduleEnabled;
  final bool attendanceEnabled;
  final bool generalEnabled;

  NotificationSettings({
    required this.chatEnabled,
    required this.newsEnabled,
    required this.scheduleEnabled,
    required this.attendanceEnabled,
    required this.generalEnabled,
  });

  Map<String, dynamic> toMap() {
    return {
      'chatEnabled': chatEnabled,
      'newsEnabled': newsEnabled,
      'scheduleEnabled': scheduleEnabled,
      'attendanceEnabled': attendanceEnabled,
      'generalEnabled': generalEnabled,
    };
  }

  factory NotificationSettings.fromMap(Map<String, dynamic> map) {
    return NotificationSettings(
      chatEnabled: map['chatEnabled'] ?? true,
      newsEnabled: map['newsEnabled'] ?? true,
      scheduleEnabled: map['scheduleEnabled'] ?? true,
      attendanceEnabled: map['attendanceEnabled'] ?? true,
      generalEnabled: map['generalEnabled'] ?? true,
    );
  }

  factory NotificationSettings.defaults() {
    return NotificationSettings(
      chatEnabled: true,
      newsEnabled: true,
      scheduleEnabled: true,
      attendanceEnabled: true,
      generalEnabled: true,
    );
  }

  NotificationSettings copyWith({
    bool? chatEnabled,
    bool? newsEnabled,
    bool? scheduleEnabled,
    bool? attendanceEnabled,
    bool? generalEnabled,
  }) {
    return NotificationSettings(
      chatEnabled: chatEnabled ?? this.chatEnabled,
      newsEnabled: newsEnabled ?? this.newsEnabled,
      scheduleEnabled: scheduleEnabled ?? this.scheduleEnabled,
      attendanceEnabled: attendanceEnabled ?? this.attendanceEnabled,
      generalEnabled: generalEnabled ?? this.generalEnabled,
    );
  }
}

class PrivacySettings {
  final bool chatEnabled;
  final bool showOnlineStatus;
  final bool showLastSeen;

  PrivacySettings({
    required this.chatEnabled,
    required this.showOnlineStatus,
    required this.showLastSeen,
  });

  Map<String, dynamic> toMap() {
    return {
      'chatEnabled': chatEnabled,
      'showOnlineStatus': showOnlineStatus,
      'showLastSeen': showLastSeen,
    };
  }

  factory PrivacySettings.fromMap(Map<String, dynamic> map) {
    return PrivacySettings(
      chatEnabled: map['chatEnabled'] ?? true,
      showOnlineStatus: map['showOnlineStatus'] ?? true,
      showLastSeen: map['showLastSeen'] ?? true,
    );
  }

  factory PrivacySettings.defaults() {
    return PrivacySettings(
      chatEnabled: true,
      showOnlineStatus: true,
      showLastSeen: true,
    );
  }

  PrivacySettings copyWith({
    bool? chatEnabled,
    bool? showOnlineStatus,
    bool? showLastSeen,
  }) {
    return PrivacySettings(
      chatEnabled: chatEnabled ?? this.chatEnabled,
      showOnlineStatus: showOnlineStatus ?? this.showOnlineStatus,
      showLastSeen: showLastSeen ?? this.showLastSeen,
    );
  }
}
