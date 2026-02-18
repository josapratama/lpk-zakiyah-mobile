import 'package:cloud_firestore/cloud_firestore.dart';

class MaterialModel {
  final String id;
  final String title;
  final String description;
  final String category;
  final String fileUrl;
  final String fileType; // 'pdf' | 'video' | 'document'
  final String? thumbnailUrl;
  final String createdBy;
  final String createdByName;
  final bool isPublished;
  final int viewCount;
  final int downloadCount;
  final DateTime createdAt;
  final DateTime updatedAt;

  MaterialModel({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.fileUrl,
    required this.fileType,
    this.thumbnailUrl,
    required this.createdBy,
    required this.createdByName,
    required this.isPublished,
    this.viewCount = 0,
    this.downloadCount = 0,
    required this.createdAt,
    required this.updatedAt,
  });

  // JSON serialization
  factory MaterialModel.fromJson(Map<String, dynamic> json, String id) {
    return MaterialModel(
      id: id,
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      category: json['category'] ?? '',
      fileUrl: json['fileUrl'] ?? '',
      fileType: json['fileType'] ?? 'pdf',
      thumbnailUrl: json['thumbnailUrl'],
      createdBy: json['createdBy'] ?? '',
      createdByName: json['createdByName'] ?? '',
      isPublished: json['isPublished'] ?? false,
      viewCount: json['viewCount'] ?? 0,
      downloadCount: json['downloadCount'] ?? 0,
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
      'title': title,
      'description': description,
      'category': category,
      'fileUrl': fileUrl,
      'fileType': fileType,
      'thumbnailUrl': thumbnailUrl,
      'createdBy': createdBy,
      'createdByName': createdByName,
      'isPublished': isPublished,
      'viewCount': viewCount,
      'downloadCount': downloadCount,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  // Copy with method
  MaterialModel copyWith({
    String? id,
    String? title,
    String? description,
    String? category,
    String? fileUrl,
    String? fileType,
    String? thumbnailUrl,
    String? createdBy,
    String? createdByName,
    bool? isPublished,
    int? viewCount,
    int? downloadCount,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return MaterialModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      fileUrl: fileUrl ?? this.fileUrl,
      fileType: fileType ?? this.fileType,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      createdBy: createdBy ?? this.createdBy,
      createdByName: createdByName ?? this.createdByName,
      isPublished: isPublished ?? this.isPublished,
      viewCount: viewCount ?? this.viewCount,
      downloadCount: downloadCount ?? this.downloadCount,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
