import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/team.dart';
import '../domain/training_time.dart';
import '../domain/team_member.dart';
import '../domain/team_message.dart';

class TeamRepository {
  TeamRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _teamsRef =>
      _firestore.collection('teams');

  CollectionReference<Map<String, dynamic>> _trainingTimesRef(String teamId) =>
      _teamsRef.doc(teamId).collection('trainingTimes');

  CollectionReference<Map<String, dynamic>> _membersRef(String teamId) =>
      _teamsRef.doc(teamId).collection('members');

  CollectionReference<Map<String, dynamic>> _messagesRef(String teamId) =>
      _teamsRef.doc(teamId).collection('messages');

  Stream<List<Team>> watchMyTeams(String ownerUid) {
    if (Firebase.apps.isEmpty || ownerUid.trim().isEmpty) {
      return const Stream<List<Team>>.empty();
    }

    return _teamsRef.where('createdBy', isEqualTo: ownerUid).snapshots().map((
      snapshot,
    ) {
      final teams = snapshot.docs
          .map((doc) => Team.fromJson({...doc.data(), 'id': doc.id}, doc.id))
          .toList();

      teams.sort(
        (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
      );
      return teams;
    });
  }

  Future<List<Team>> fetchMyTeams(String ownerUid) async {
    if (Firebase.apps.isEmpty || ownerUid.trim().isEmpty) {
      return const <Team>[];
    }

    final snapshot = await _teamsRef
        .where('createdBy', isEqualTo: ownerUid)
        .get();

    final teams = snapshot.docs
        .map((doc) => Team.fromJson({...doc.data(), 'id': doc.id}, doc.id))
        .toList();

    teams.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return teams;
  }

  Stream<List<Team>> watchPublicTeams({
    String? city,
    String? countryCode,
    String query = '',
  }) {
    if (Firebase.apps.isEmpty) {
      return const Stream<List<Team>>.empty();
    }

    Query<Map<String, dynamic>> baseQuery = _teamsRef
        .where('visibility', isEqualTo: 'public')
        .where('status', isEqualTo: 'active');

    if (city != null && city.trim().isNotEmpty) {
      baseQuery = baseQuery.where('city', isEqualTo: city.trim());
    }

    if (countryCode != null && countryCode.trim().isNotEmpty) {
      baseQuery = baseQuery.where(
        'countryCode',
        isEqualTo: countryCode.trim().toUpperCase(),
      );
    }

    final trimmedQuery = query.trim();

    return baseQuery.snapshots().map((snapshot) {
      final teams = snapshot.docs
          .map((doc) => Team.fromJson({...doc.data(), 'id': doc.id}, doc.id))
          .where((team) => team.isPublicAndActive)
          .where((team) {
            if (trimmedQuery.isEmpty) {
              return true;
            }
            final haystack = '${team.name} ${team.city} ${team.countryCode}'
                .toLowerCase();
            return haystack.contains(trimmedQuery.toLowerCase());
          })
          .toList();

      teams.sort(
        (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
      );
      return teams;
    });
  }

  Future<List<Team>> fetchPublicTeams({
    String? city,
    String? countryCode,
    String query = '',
  }) async {
    if (Firebase.apps.isEmpty) {
      return const <Team>[];
    }

    Query<Map<String, dynamic>> baseQuery = _teamsRef
        .where('visibility', isEqualTo: 'public')
        .where('status', isEqualTo: 'active');

    if (city != null && city.trim().isNotEmpty) {
      baseQuery = baseQuery.where('city', isEqualTo: city.trim());
    }

    if (countryCode != null && countryCode.trim().isNotEmpty) {
      baseQuery = baseQuery.where(
        'countryCode',
        isEqualTo: countryCode.trim().toUpperCase(),
      );
    }

    final snapshot = await baseQuery.get();
    final trimmedQuery = query.trim();

    final teams = snapshot.docs
        .map((doc) => Team.fromJson({...doc.data(), 'id': doc.id}, doc.id))
        .where((team) => team.isPublicAndActive)
        .where((team) {
          if (trimmedQuery.isEmpty) {
            return true;
          }
          final haystack = '${team.name} ${team.city} ${team.countryCode}'
              .toLowerCase();
          return haystack.contains(trimmedQuery.toLowerCase());
        })
        .toList();

    teams.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return teams;
  }

  Future<Team> createTeam({
    required String ownerUid,
    required Team team,
    String? ownerDisplayName,
    String? ownerEmail,
  }) async {
    if (Firebase.apps.isEmpty) {
      throw StateError('Firebase is not initialized for this platform.');
    }

    final normalizedOwnerUid = ownerUid.trim();
    final projectId = Firebase.app().options.projectId;

    final validatedTeam = team.copyWith(
      createdBy: normalizedOwnerUid,
      status: 'active',
      visibility: team.visibility.trim().toLowerCase(),
      organizationType: team.organizationType.trim().toLowerCase(),
      countryCode: team.countryCode.trim().toUpperCase(),
      city: team.city.trim(),
      description: team.description.trim(),
      name: team.name.trim(),
      createdAt: DateTime.now().toUtc(),
      updatedAt: DateTime.now().toUtc(),
    );
    validatedTeam.validate();

    final docRef = _teamsRef.doc();
    final payload = <String, dynamic>{
      'name': validatedTeam.name,
      'description': validatedTeam.description,
      'city': validatedTeam.city,
      'countryCode': validatedTeam.countryCode,
      'organizationType': validatedTeam.organizationType,
      'visibility': validatedTeam.visibility,
      'recruitingEnabled': validatedTeam.recruitingEnabled,
      'status': validatedTeam.status,
      'createdBy': normalizedOwnerUid,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };

    debugPrint(
      'Attempting team creation: project=$projectId userUid=$normalizedOwnerUid payloadKeys=${payload.keys.toList()}',
    );

    try {
      await docRef.set(payload);
    } on FirebaseException catch (error) {
      debugPrint(
        'Team creation failed: code=${error.code}; message=${error.message}; '
        'project=$projectId; userUid=$normalizedOwnerUid',
      );
      rethrow;
    } catch (error, stackTrace) {
      debugPrint(
        'Team creation failed unexpectedly: $error; '
        'project=$projectId; userUid=$normalizedOwnerUid',
      );
      Error.throwWithStackTrace(error, stackTrace);
    }

    // Add creator as admin member
    final now = DateTime.now().toUtc();
    final member = TeamMember(
      id: normalizedOwnerUid,
      teamId: docRef.id,
      userId: normalizedOwnerUid,
      displayName: ownerDisplayName?.trim() ?? '',
      email: ownerEmail?.trim() ?? '',
      role: TeamMemberRole.admin,
      avatarPhotoUrl: '',
      joinedAt: now,
      updatedAt: now,
    );
    await _membersRef(docRef.id).doc(normalizedOwnerUid).set(member.toJson());

    return validatedTeam.copyWith(
      id: docRef.id,
      createdBy: normalizedOwnerUid,
      createdAt: DateTime.now().toUtc(),
      updatedAt: DateTime.now().toUtc(),
    );
  }

  Future<Team?> fetchOwnedTeam({
    required String teamId,
    required String ownerUid,
  }) async {
    if (Firebase.apps.isEmpty || ownerUid.trim().isEmpty) {
      return null;
    }

    final snapshot = await _teamsRef.doc(teamId).get();
    if (!snapshot.exists) {
      return null;
    }

    final team = Team.fromJson({
      ...snapshot.data() ?? {},
      'id': snapshot.id,
    }, snapshot.id);

    if (team.createdBy != ownerUid.trim()) {
      return null;
    }

    return team;
  }

  Future<Team> updateTeam({
    required String ownerUid,
    required String teamId,
    required Team team,
  }) async {
    if (Firebase.apps.isEmpty) {
      throw StateError('Firebase is not initialized for this platform.');
    }

    final currentTeam = await fetchOwnedTeam(
      teamId: teamId,
      ownerUid: ownerUid,
    );
    if (currentTeam == null) {
      throw StateError('You can only edit your own teams.');
    }

    final validatedTeam = team.copyWith(
      createdBy: currentTeam.createdBy,
      createdAt: currentTeam.createdAt,
      updatedAt: DateTime.now().toUtc(),
      visibility: team.visibility.trim().toLowerCase(),
      organizationType: team.organizationType.trim().toLowerCase(),
      countryCode: team.countryCode.trim().toUpperCase(),
      city: team.city.trim(),
      description: team.description.trim(),
      name: team.name.trim(),
    );
    validatedTeam.validate();

    final payload = <String, dynamic>{
      'name': validatedTeam.name,
      'description': validatedTeam.description,
      'city': validatedTeam.city,
      'countryCode': validatedTeam.countryCode,
      'organizationType': validatedTeam.organizationType,
      'visibility': validatedTeam.visibility,
      'recruitingEnabled': validatedTeam.recruitingEnabled,
      'status': validatedTeam.status,
      'createdBy': currentTeam.createdBy,
      'createdAt': Timestamp.fromDate(currentTeam.createdAt.toUtc()),
      'updatedAt': FieldValue.serverTimestamp(),
    };

    await _teamsRef.doc(teamId).update(payload);

    return validatedTeam.copyWith(
      id: teamId,
      createdBy: currentTeam.createdBy,
      createdAt: currentTeam.createdAt,
      updatedAt: DateTime.now().toUtc(),
    );
  }

  Future<void> deleteTeam({
    required String ownerUid,
    required String teamId,
  }) async {
    if (Firebase.apps.isEmpty) {
      throw StateError('Firebase is not initialized for this platform.');
    }

    final team = await fetchOwnedTeam(teamId: teamId, ownerUid: ownerUid);
    if (team == null) {
      throw StateError('You can only delete your own teams.');
    }

    await _teamsRef.doc(teamId).delete();
  }

  Future<Team?> fetchTeam(String teamId) async {
    if (Firebase.apps.isEmpty) {
      return null;
    }

    final snapshot = await _teamsRef.doc(teamId).get();
    if (!snapshot.exists) {
      return null;
    }

    final team = Team.fromJson({
      ...snapshot.data() ?? {},
      'id': snapshot.id,
    }, snapshot.id);
    return team.isPublicAndActive ? team : null;
  }

  Future<Team?> fetchTeamById(String teamId) async {
    if (Firebase.apps.isEmpty) {
      return null;
    }

    final snapshot = await _teamsRef.doc(teamId).get();
    if (!snapshot.exists) {
      return null;
    }

    return Team.fromJson({
      ...snapshot.data() ?? {},
      'id': snapshot.id,
    }, snapshot.id);
  }

  // Training Times
  Stream<List<TrainingTime>> watchTrainingTimes(String teamId) {
    if (Firebase.apps.isEmpty || teamId.trim().isEmpty) {
      return const Stream<List<TrainingTime>>.empty();
    }

    return _trainingTimesRef(teamId)
        .orderBy('dayOfWeek')
        .orderBy('startTime')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) =>
              TrainingTime.fromJson({...doc.data(), 'id': doc.id}, doc.id))
          .toList();
    });
  }

  Future<List<TrainingTime>> fetchTrainingTimes(String teamId) async {
    if (Firebase.apps.isEmpty || teamId.trim().isEmpty) {
      return const <TrainingTime>[];
    }

    final snapshot = await _trainingTimesRef(teamId)
        .orderBy('dayOfWeek')
        .orderBy('startTime')
        .get();

    return snapshot.docs
        .map((doc) =>
            TrainingTime.fromJson({...doc.data(), 'id': doc.id}, doc.id))
        .toList();
  }

  Future<TrainingTime> createTrainingTime({
    required String teamId,
    required TrainingTime trainingTime,
  }) async {
    if (Firebase.apps.isEmpty) {
      throw StateError('Firebase is not initialized for this platform.');
    }

    final validated = trainingTime.copyWith(
      teamId: teamId,
      createdAt: DateTime.now().toUtc(),
      updatedAt: DateTime.now().toUtc(),
    );

    final docRef = _trainingTimesRef(teamId).doc();
    await docRef.set(validated.toJson());

    return validated.copyWith(id: docRef.id);
  }

  Future<TrainingTime> updateTrainingTime({
    required String teamId,
    required TrainingTime trainingTime,
  }) async {
    if (Firebase.apps.isEmpty) {
      throw StateError('Firebase is not initialized for this platform.');
    }

    final validated = trainingTime.copyWith(updatedAt: DateTime.now().toUtc());
    await _trainingTimesRef(teamId).doc(trainingTime.id).update(validated.toJson());

    return validated;
  }

  Future<void> deleteTrainingTime({
    required String teamId,
    required String trainingTimeId,
  }) async {
    if (Firebase.apps.isEmpty) {
      throw StateError('Firebase is not initialized for this platform.');
    }

    await _trainingTimesRef(teamId).doc(trainingTimeId).delete();
  }

  // Team Members
  Stream<List<TeamMember>> watchMembers(String teamId) {
    if (Firebase.apps.isEmpty || teamId.trim().isEmpty) {
      return const Stream<List<TeamMember>>.empty();
    }

    return _membersRef(teamId)
        .orderBy('role')
        .orderBy('displayName')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) =>
              TeamMember.fromJson({...doc.data(), 'id': doc.id}, doc.id))
          .toList();
    });
  }

  Future<List<TeamMember>> fetchMembers(String teamId) async {
    if (Firebase.apps.isEmpty || teamId.trim().isEmpty) {
      return const <TeamMember>[];
    }

    final snapshot = await _membersRef(teamId)
        .orderBy('role')
        .orderBy('displayName')
        .get();

    return snapshot.docs
        .map((doc) =>
            TeamMember.fromJson({...doc.data(), 'id': doc.id}, doc.id))
        .toList();
  }

  Future<TeamMember?> fetchMember(String teamId, String userId) async {
    debugPrint('🔍 [TeamRepository] fetchMember called: teamId=$teamId, userId=$userId');
    if (Firebase.apps.isEmpty || teamId.trim().isEmpty || userId.trim().isEmpty) {
      debugPrint('🔍 [TeamRepository] fetchMember: empty params, returning null');
      return null;
    }

    try {
      debugPrint('🔍 [TeamRepository] fetchMember: getting doc...');
      final doc = await _membersRef(teamId).doc(userId).get();
      debugPrint('🔍 [TeamRepository] fetchMember: doc exists=${doc.exists}, data=${doc.data()}');

      if (!doc.exists) {
        debugPrint('🔍 [TeamRepository] fetchMember: document does not exist');
        return null;
      }

      final member = TeamMember.fromJson({...doc.data()!, 'id': doc.id}, doc.id);
      debugPrint('🔍 [TeamRepository] fetchMember: parsed member=${member}');
      return member;
    } catch (e, stack) {
      debugPrint('🔍 [TeamRepository] fetchMember ERROR: $e');
      debugPrint('🔍 [TeamRepository] Stack: $stack');
      return null;
    }
  }

  Future<TeamMember> addMember({
    required String teamId,
    required TeamMember member,
  }) async {
    if (Firebase.apps.isEmpty) {
      throw StateError('Firebase is not initialized for this platform.');
    }

    final validated = member.copyWith(
      teamId: teamId,
      joinedAt: DateTime.now().toUtc(),
      updatedAt: DateTime.now().toUtc(),
    );

    final docRef = _membersRef(teamId).doc(member.userId);
    await docRef.set(validated.toJson());

    return validated.copyWith(id: docRef.id);
  }

  Future<TeamMember> updateMember({
    required String teamId,
    required TeamMember member,
  }) async {
    if (Firebase.apps.isEmpty) {
      throw StateError('Firebase is not initialized for this platform.');
    }

    final validated = member.copyWith(updatedAt: DateTime.now().toUtc());
    await _membersRef(teamId).doc(member.id).update(validated.toJson());

    return validated;
  }

  Future<void> removeMember({
    required String teamId,
    required String memberId,
  }) async {
    if (Firebase.apps.isEmpty) {
      throw StateError('Firebase is not initialized for this platform.');
    }

    await _membersRef(teamId).doc(memberId).delete();
  }

  // Team Messages
  Stream<List<TeamMessage>> watchMessages(String teamId, {int limit = 50}) {
    if (Firebase.apps.isEmpty || teamId.trim().isEmpty) {
      return const Stream<List<TeamMessage>>.empty();
    }

    return _messagesRef(teamId)
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) =>
              TeamMessage.fromJson({...doc.data(), 'id': doc.id}, doc.id))
          .toList()
        ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    });
  }

  Future<List<TeamMessage>> fetchMessages(String teamId, {int limit = 50}) async {
    if (Firebase.apps.isEmpty || teamId.trim().isEmpty) {
      return const <TeamMessage>[];
    }

    final snapshot = await _messagesRef(teamId)
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .get();

    final messages = snapshot.docs
        .map((doc) =>
            TeamMessage.fromJson({...doc.data(), 'id': doc.id}, doc.id))
        .toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));

    return messages;
  }

  Future<TeamMessage> sendMessage({
    required String teamId,
    required TeamMessage message,
  }) async {
    if (Firebase.apps.isEmpty) {
      throw StateError('Firebase is not initialized for this platform.');
    }

    final validated = message.copyWith(
      teamId: teamId,
      createdAt: DateTime.now().toUtc(),
      updatedAt: DateTime.now().toUtc(),
    );

    final docRef = _messagesRef(teamId).doc();
    await docRef.set(validated.toJson());

    return validated.copyWith(id: docRef.id);
  }

  Future<TeamMessage> updateMessage({
    required String teamId,
    required TeamMessage message,
  }) async {
    if (Firebase.apps.isEmpty) {
      throw StateError('Firebase is not initialized for this platform.');
    }

    final validated = message.copyWith(
      updatedAt: DateTime.now().toUtc(),
      isEdited: true,
    );
    await _messagesRef(teamId).doc(message.id).update(validated.toJson());

    return validated;
  }

  Future<void> deleteMessage({
    required String teamId,
    required String messageId,
  }) async {
    if (Firebase.apps.isEmpty) {
      throw StateError('Firebase is not initialized for this platform.');
    }

    await _messagesRef(teamId).doc(messageId).delete();
  }
}

final teamRepositoryProvider = Provider<TeamRepository>((ref) {
  return TeamRepository();
});
