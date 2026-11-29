import 'package:cloud_firestore/cloud_firestore.dart';

class TeamMessage {
  const TeamMessage({
    required this.id,
    required this.teamId,
    required this.authorId,
    required this.authorName,
    required this.authorAvatarUrl,
    required this.content,
    required this.createdAt,
    required this.updatedAt,
    this.isEdited = false,
  });

  final String id;
  final String teamId;
  final String authorId;
  final String authorName;
  final String authorAvatarUrl;
  final String content;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isEdited;

  factory TeamMessage.fromJson(Map<String, dynamic> json, String id) {
    return TeamMessage(
      id: id,
      teamId: (json['teamId'] as String?)?.trim() ?? '',
      authorId: (json['authorId'] as String?)?.trim() ?? '',
      authorName: (json['authorName'] as String?)?.trim() ?? '',
      authorAvatarUrl: (json['authorAvatarUrl'] as String?)?.trim() ?? '',
      content: (json['content'] as String?)?.trim() ?? '',
      createdAt: (json['createdAt'] is Timestamp)
          ? (json['createdAt'] as Timestamp).toDate()
          : DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      updatedAt: (json['updatedAt'] is Timestamp)
          ? (json['updatedAt'] as Timestamp).toDate()
          : DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      isEdited: json['isEdited'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'teamId': teamId,
      'authorId': authorId,
      'authorName': authorName,
      'authorAvatarUrl': authorAvatarUrl,
      'content': content,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'isEdited': isEdited,
    };
  }

  TeamMessage copyWith({
    String? id,
    String? teamId,
    String? authorId,
    String? authorName,
    String? authorAvatarUrl,
    String? content,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isEdited,
  }) {
    return TeamMessage(
      id: id ?? this.id,
      teamId: teamId ?? this.teamId,
      authorId: authorId ?? this.authorId,
      authorName: authorName ?? this.authorName,
      authorAvatarUrl: authorAvatarUrl ?? this.authorAvatarUrl,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isEdited: isEdited ?? this.isEdited,
    );
  }

  bool get isValid {
    if (teamId.trim().isEmpty) return false;
    if (authorId.trim().isEmpty) return false;
    if (content.trim().isEmpty) return false;
    return true;
  }
}