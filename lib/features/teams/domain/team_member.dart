import 'package:cloud_firestore/cloud_firestore.dart';

class TeamMember {
  const TeamMember({
    required this.id,
    required this.teamId,
    required this.userId,
    required this.displayName,
    required this.email,
    required this.role,
    required this.avatarPhotoUrl,
    required this.joinedAt,
    required this.updatedAt,
  });

  final String id;
  final String teamId;
  final String userId;
  final String displayName;
  final String email;
  final TeamMemberRole role;
  final String avatarPhotoUrl;
  final DateTime joinedAt;
  final DateTime updatedAt;

  factory TeamMember.fromJson(Map<String, dynamic> json, String id) {
    return TeamMember(
      id: id,
      teamId: (json['teamId'] as String?)?.trim() ?? '',
      userId: (json['userId'] as String?)?.trim() ?? '',
      displayName: (json['displayName'] as String?)?.trim() ?? '',
      email: (json['email'] as String?)?.trim() ?? '',
      role: TeamMemberRole.values.firstWhere(
        (e) => e.name == (json['role'] as String? ?? 'player'),
        orElse: () => TeamMemberRole.player,
      ),
      avatarPhotoUrl: (json['avatarPhotoUrl'] as String?)?.trim() ?? '',
      joinedAt: (json['joinedAt'] is Timestamp)
          ? (json['joinedAt'] as Timestamp).toDate()
          : DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      updatedAt: (json['updatedAt'] is Timestamp)
          ? (json['updatedAt'] as Timestamp).toDate()
          : DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'teamId': teamId,
      'userId': userId,
      'displayName': displayName,
      'email': email,
      'role': role.name,
      'avatarPhotoUrl': avatarPhotoUrl,
      'joinedAt': Timestamp.fromDate(joinedAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  TeamMember copyWith({
    String? id,
    String? teamId,
    String? userId,
    String? displayName,
    String? email,
    TeamMemberRole? role,
    String? avatarPhotoUrl,
    DateTime? joinedAt,
    DateTime? updatedAt,
  }) {
    return TeamMember(
      id: id ?? this.id,
      teamId: teamId ?? this.teamId,
      userId: userId ?? this.userId,
      displayName: displayName ?? this.displayName,
      email: email ?? this.email,
      role: role ?? this.role,
      avatarPhotoUrl: avatarPhotoUrl ?? this.avatarPhotoUrl,
      joinedAt: joinedAt ?? this.joinedAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  bool get isAdminOrCoach =>
      role == TeamMemberRole.admin || role == TeamMemberRole.coach;

  bool get canManageMembers =>
      role == TeamMemberRole.admin || role == TeamMemberRole.coach;

  bool get canManageTrainings =>
      role == TeamMemberRole.admin || role == TeamMemberRole.coach;

  bool get canPostMessages =>
      role != TeamMemberRole.pending;
}

enum TeamMemberRole {
  admin,
  coach,
  player,
  pending,
}

extension TeamMemberRoleX on TeamMemberRole {
  String getDisplayName(String locale) {
    switch (locale) {
      case 'de':
        switch (this) {
          case TeamMemberRole.admin:
            return 'Admin';
          case TeamMemberRole.coach:
            return 'Trainer';
          case TeamMemberRole.player:
            return 'Spieler';
          case TeamMemberRole.pending:
            return 'Ausstehend';
        }
      default:
        switch (this) {
          case TeamMemberRole.admin:
            return 'Admin';
          case TeamMemberRole.coach:
            return 'Coach';
          case TeamMemberRole.player:
            return 'Player';
          case TeamMemberRole.pending:
            return 'Pending';
        }
    }
  }
}