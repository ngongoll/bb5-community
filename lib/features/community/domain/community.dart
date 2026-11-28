import 'package:cloud_firestore/cloud_firestore.dart';

enum CommunityType {
  sport,
  region,
  custom,
}

enum CommunityRegionLevel {
  continent,
  country,
  state,
  city,
}

class Community {
  const Community({
    required this.id,
    required this.name,
    required this.type,
    this.description,
    this.parentId,
    this.sport,
    this.countryCode,
    this.regionCode,
    this.city,
    this.regionLevel,
    this.isPublic = true,
    this.location,
    this.radiusKm,
    this.memberCount = 0,
    this.moderatorUids = const [],
    required this.createdAt,
    required this.updatedAt,
    this.createdBy,
  });

  final String id;
  final String name;
  final CommunityType type;
  final String? description;
  final String? parentId;
  final String? sport; // 'baseball', 'softball', 'baseball5'
  final String? countryCode;
  final String? regionCode;
  final String? city;
  final CommunityRegionLevel? regionLevel;
  final bool isPublic;
  final GeoPoint? location;
  final int? radiusKm;
  final int memberCount;
  final List<String> moderatorUids;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? createdBy;

  factory Community.fromJson(Map<String, dynamic> json) {
    final createdAtValue = json['createdAt'];
    final updatedAtValue = json['updatedAt'];

    return Community(
      id: json['id'] as String,
      name: json['name'] as String,
      type: CommunityType.values.byName(json['type'] as String),
      description: json['description'] as String?,
      parentId: json['parentId'] as String?,
      sport: json['sport'] as String?,
      countryCode: json['countryCode'] as String?,
      regionCode: json['regionCode'] as String?,
      city: json['city'] as String?,
      regionLevel: json['regionLevel'] != null
          ? CommunityRegionLevel.values.byName(json['regionLevel'] as String)
          : null,
      isPublic: json['isPublic'] as bool? ?? true,
      location: json['location'] as GeoPoint?,
      radiusKm: json['radiusKm'] as int?,
      memberCount: json['memberCount'] as int? ?? 0,
      moderatorUids: (json['moderatorUids'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      createdAt: createdAtValue is DateTime
          ? createdAtValue
          : (createdAtValue is Timestamp
                ? createdAtValue.toDate()
                : DateTime.fromMillisecondsSinceEpoch(0, isUtc: true)),
      updatedAt: updatedAtValue is DateTime
          ? updatedAtValue
          : (updatedAtValue is Timestamp
                ? updatedAtValue.toDate()
                : DateTime.fromMillisecondsSinceEpoch(0, isUtc: true)),
      createdBy: json['createdBy'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type.name,
      'description': description,
      'parentId': parentId,
      'sport': sport,
      'countryCode': countryCode,
      'regionCode': regionCode,
      'city': city,
      'regionLevel': regionLevel?.name,
      'isPublic': isPublic,
      'location': location,
      'radiusKm': radiusKm,
      'memberCount': memberCount,
      'moderatorUids': moderatorUids,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'createdBy': createdBy,
    };
  }

  Community copyWith({
    String? id,
    String? name,
    CommunityType? type,
    String? description,
    String? parentId,
    String? sport,
    String? countryCode,
    String? regionCode,
    String? city,
    CommunityRegionLevel? regionLevel,
    bool? isPublic,
    GeoPoint? location,
    int? radiusKm,
    int? memberCount,
    List<String>? moderatorUids,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? createdBy,
  }) {
    return Community(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      description: description ?? this.description,
      parentId: parentId ?? this.parentId,
      sport: sport ?? this.sport,
      countryCode: countryCode ?? this.countryCode,
      regionCode: regionCode ?? this.regionCode,
      city: city ?? this.city,
      regionLevel: regionLevel ?? this.regionLevel,
      isPublic: isPublic ?? this.isPublic,
      location: location ?? this.location,
      radiusKm: radiusKm ?? this.radiusKm,
      memberCount: memberCount ?? this.memberCount,
      moderatorUids: moderatorUids ?? this.moderatorUids,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      createdBy: createdBy ?? this.createdBy,
    );
  }

  bool get isSport => type == CommunityType.sport;
  bool get isRegion => type == CommunityType.region;
  bool get isCustom => type == CommunityType.custom;

  String get sportLabel {
    switch (sport) {
      case 'baseball':
        return 'Baseball';
      case 'softball':
        return 'Softball';
      case 'baseball5':
        return 'Baseball5';
      default:
        return sport ?? '';
    }
  }

  String get typeLabel {
    switch (type) {
      case CommunityType.sport:
        return 'communityTypeSport';
      case CommunityType.region:
        return 'communityTypeRegion';
      case CommunityType.custom:
        return 'communityTypeCustom';
    }
  }

  String get regionLabel {
    final parts = <String>[];
    if (countryCode != null && countryCode!.isNotEmpty) parts.add(countryCode!.toUpperCase());
    if (regionCode != null && regionCode!.isNotEmpty) parts.add(regionCode!);
    if (city != null && city!.isNotEmpty) parts.add(city!);
    return parts.join(', ');
  }
}

class CommunityMember {
  const CommunityMember({
    required this.communityId,
    required this.userId,
    required this.role,
    required this.joinedAt,
  });

  final String communityId;
  final String userId;
  final CommunityMemberRole role;
  final DateTime joinedAt;

  factory CommunityMember.fromJson(Map<String, dynamic> json) {
    final joinedAtValue = json['joinedAt'];
    return CommunityMember(
      communityId: json['communityId'] as String,
      userId: json['userId'] as String,
      role: CommunityMemberRole.values.byName(json['role'] as String),
      joinedAt: joinedAtValue is DateTime
          ? joinedAtValue
          : (joinedAtValue is Timestamp
                ? joinedAtValue.toDate()
                : DateTime.fromMillisecondsSinceEpoch(0, isUtc: true)),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'communityId': communityId,
      'userId': userId,
      'role': role.name,
      'joinedAt': joinedAt,
    };
  }
}

enum CommunityMemberRole {
  member,
  moderator,
  admin,
}