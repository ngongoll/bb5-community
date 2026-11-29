import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/team.dart';
import '../domain/team_member.dart';
import '../domain/team_message.dart';
import '../domain/training_time.dart';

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

  bool get _firebaseReady => Firebase.apps.isNotEmpty;

  Team _teamFromDoc(DocumentSnapshot<Map<String, dynamic>> doc) =>
      Team.fromJson(doc.data() ?? const {}, doc.id);

  static int _byName(Team a, Team b) =>
      a.name.toLowerCase().compareTo(b.name.toLowerCase());

  // ---------------------------------------------------------------------------
  // Teams
  // ---------------------------------------------------------------------------

  Stream<List<Team>> watchMyTeams(String ownerUid) {
    if (!_firebaseReady || ownerUid.trim().isEmpty) {
      return const Stream<List<Team>>.empty();
    }

    return _teamsRef
        .where('createdBy', isEqualTo: ownerUid)
        .snapshots()
        .map((snapshot) => snapshot.docs.map(_teamFromDoc).toList()..sort(_byName));
  }

  Future<List<Team>> fetchMyTeams(String ownerUid) async {
    if (!_firebaseReady || ownerUid.trim().isEmpty) return const <Team>[];

    final snapshot = await _teamsRef.where('createdBy', isEqualTo: ownerUid).get();
    return snapshot.docs.map(_teamFromDoc).toList()..sort(_byName);
  }

  Query<Map<String, dynamic>> _publicQuery({String? city, String? countryCode}) {
    Query<Map<String, dynamic>> query = _teamsRef
        .where('visibility', isEqualTo: 'public')
        .where('status', isEqualTo: 'active');

    if (city != null && city.trim().isNotEmpty) {
      query = query.where('city', isEqualTo: city.trim());
    }
    if (countryCode != null && countryCode.trim().isNotEmpty) {
      query = query.where(
        'countryCode',
        isEqualTo: countryCode.trim().toUpperCase(),
      );
    }
    return query;
  }

  List<Team> _filterPublic(
    QuerySnapshot<Map<String, dynamic>> snapshot,
    String query,
  ) {
    final needle = query.trim().toLowerCase();
    return snapshot.docs
        .map(_teamFromDoc)
        .where((team) => team.isPublicAndActive)
        .where((team) {
          if (needle.isEmpty) return true;
          return '${team.name} ${team.city} ${team.countryCode}'
              .toLowerCase()
              .contains(needle);
        })
        .toList()
      ..sort(_byName);
  }

  Stream<List<Team>> watchPublicTeams({
    String? city,
    String? countryCode,
    String query = '',
  }) {
    if (!_firebaseReady) return const Stream<List<Team>>.empty();

    return _publicQuery(city: city, countryCode: countryCode)
        .snapshots()
        .map((snapshot) => _filterPublic(snapshot, query));
  }

  Future<List<Team>> fetchPublicTeams({
    String? city,
    String? countryCode,
    String query = '',
  }) async {
    if (!_firebaseReady) return const <Team>[];

    final snapshot = await _publicQuery(
      city: city,
      countryCode: countryCode,
    ).get();
    return _filterPublic(snapshot, query);
  }

  /// Legt Team UND Admin-Mitglied atomar in einem Batch an.
  /// Vorher: zwei getrennte Writes -> schlug der zweite fehl, blieb ein Team
  /// ohne Admin-Mitglied zurueck.
  Future<Team> createTeam({
    required String ownerUid,
    required Team team,
    String? ownerDisplayName,
    String? ownerEmail,
  }) async {
    if (!_firebaseReady) {
      throw StateError('Firebase is not initialized for this platform.');
    }

    final uid = ownerUid.trim();
    final now = DateTime.now().toUtc();

    final validatedTeam = team.copyWith(
      createdBy: uid,
      status: 'active',
      visibility: team.visibility.trim().toLowerCase(),
      organizationType: team.organizationType.trim().toLowerCase(),
      countryCode: team.countryCode.trim().toUpperCase(),
      city: team.city.trim(),
      description: team.description.trim(),
      name: team.name.trim(),
      createdAt: now,
      updatedAt: now,
    );
    validatedTeam.validate();

    final teamRef = _teamsRef.doc();
    final memberRef = _membersRef(teamRef.id).doc(uid);

    final member = TeamMember(
      id: uid,
      teamId: teamRef.id,
      userId: uid,
      displayName: ownerDisplayName?.trim() ?? '',
      email: ownerEmail?.trim() ?? '',
      role: TeamMemberRole.admin,
      avatarPhotoUrl: '',
      joinedAt: now,
      updatedAt: now,
    );

    final batch = _firestore.batch();
    batch.set(teamRef, <String, dynamic>{
      'name': validatedTeam.name,
      'description': validatedTeam.description,
      'city': validatedTeam.city,
      'countryCode': validatedTeam.countryCode,
      'organizationType': validatedTeam.organizationType,
      'visibility': validatedTeam.visibility,
      'recruitingEnabled': validatedTeam.recruitingEnabled,
      'status': validatedTeam.status,
      'createdBy': uid,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    batch.set(memberRef, member.toJson());

    try {
      await batch.commit();
    } on FirebaseException catch (error) {
      debugPrint('Team creation failed: ${error.code} ${error.message}');
      rethrow;
    }

    return validatedTeam.copyWith(id: teamRef.id);
  }

  Future<Team?> fetchOwnedTeam({
    required String teamId,
    required String ownerUid,
  }) async {
    if (!_firebaseReady || ownerUid.trim().isEmpty) return null;

    final snapshot = await _teamsRef.doc(teamId).get();
    if (!snapshot.exists) return null;

    final team = _teamFromDoc(snapshot);
    return team.createdBy == ownerUid.trim() ? team : null;
  }

  Future<Team> updateTeam({
    required String ownerUid,
    required String teamId,
    required Team team,
  }) async {
    if (!_firebaseReady) {
      throw StateError('Firebase is not initialized for this platform.');
    }

    final currentTeam = await fetchOwnedTeam(teamId: teamId, ownerUid: ownerUid);
    if (currentTeam == null) {
      throw StateError('You can only edit your own teams.');
    }

    final validatedTeam = team.copyWith(
      id: teamId,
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

    // createdBy / createdAt werden bewusst NICHT mitgeschickt: update() laesst
    // sie unveraendert, und kein Timestamp-Rundtrip kann die Rules-Pruefung
    // `createdAt == resource.data.createdAt` brechen.
    await _teamsRef.doc(teamId).update(<String, dynamic>{
      'name': validatedTeam.name,
      'description': validatedTeam.description,
      'city': validatedTeam.city,
      'countryCode': validatedTeam.countryCode,
      'organizationType': validatedTeam.organizationType,
      'visibility': validatedTeam.visibility,
      'recruitingEnabled': validatedTeam.recruitingEnabled,
      'status': validatedTeam.status,
      'logoUrl': validatedTeam.logoUrl,
      'updatedAt': FieldValue.serverTimestamp(),
    });

    return validatedTeam;
  }

  /// Laedt das (bereits verkleinerte) Logo hoch und liefert die Download-URL.
  /// Eindeutiger Dateiname pro Upload -> kein veralteter Cache nach Austausch.
  Future<String> uploadTeamLogo({
    required String ownerUid,
    required String teamId,
    required Uint8List bytes,
    required String contentType,
    required String extension,
  }) async {
    final ref = FirebaseStorage.instance.ref(
      'teamLogos/$ownerUid/$teamId/logo_${DateTime.now().millisecondsSinceEpoch}.$extension',
    );
    await ref.putData(bytes, SettableMetadata(contentType: contentType));
    return ref.getDownloadURL();
  }

  /// Best effort: ein verwaistes Logo ist ein kleines Problem, kein Fehler.
  Future<void> deleteLogoByUrl(String url) async {
    if (url.trim().isEmpty) return;
    try {
      await FirebaseStorage.instance.refFromURL(url).delete();
    } catch (e) {
      debugPrint('deleteLogoByUrl failed: $e');
    }
  }

  /// Loescht Subcollections mit, Firestore loescht sie nicht automatisch.
  Future<void> deleteTeam({
    required String ownerUid,
    required String teamId,
  }) async {
    if (!_firebaseReady) {
      throw StateError('Firebase is not initialized for this platform.');
    }

    final team = await fetchOwnedTeam(teamId: teamId, ownerUid: ownerUid);
    if (team == null) {
      throw StateError('You can only delete your own teams.');
    }

    await deleteLogoByUrl(team.logoUrl);
    await _deleteCollection(_trainingTimesRef(teamId));
    await _deleteCollection(_messagesRef(teamId));
    await _deleteCollection(_membersRef(teamId));
    await _teamsRef.doc(teamId).delete();
  }

  Future<void> _deleteCollection(
    CollectionReference<Map<String, dynamic>> ref,
  ) async {
    while (true) {
      final snapshot = await ref.limit(400).get();
      if (snapshot.docs.isEmpty) return;

      final batch = _firestore.batch();
      for (final doc in snapshot.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
    }
  }

  Future<Team?> fetchTeam(String teamId) async {
    if (!_firebaseReady) return null;

    final snapshot = await _teamsRef.doc(teamId).get();
    if (!snapshot.exists) return null;

    final team = _teamFromDoc(snapshot);
    return team.isPublicAndActive ? team : null;
  }

  Future<Team?> fetchTeamById(String teamId) async {
    if (!_firebaseReady) return null;

    final snapshot = await _teamsRef.doc(teamId).get();
    if (!snapshot.exists) return null;
    return _teamFromDoc(snapshot);
  }

  // ---------------------------------------------------------------------------
  // Training times
  // Sortierung clientseitig: orderBy(dayOfWeek).orderBy(startTime) braucht
  // einen Composite-Index und der Stream lief sonst in failed-precondition.
  // ---------------------------------------------------------------------------

  static int _minutes(TrainingTime t) => t.startTime.hour * 60 + t.startTime.minute;

  static int _byDayAndStart(TrainingTime a, TrainingTime b) {
    final day = a.dayOfWeek.compareTo(b.dayOfWeek);
    return day != 0 ? day : _minutes(a).compareTo(_minutes(b));
  }

  Stream<List<TrainingTime>> watchTrainingTimes(String teamId) {
    if (!_firebaseReady || teamId.trim().isEmpty) {
      return const Stream<List<TrainingTime>>.empty();
    }

    return _trainingTimesRef(teamId).snapshots().map(
      (snapshot) => snapshot.docs
          .map((doc) => TrainingTime.fromJson(doc.data(), doc.id))
          .toList()
        ..sort(_byDayAndStart),
    );
  }

  Future<List<TrainingTime>> fetchTrainingTimes(String teamId) async {
    if (!_firebaseReady || teamId.trim().isEmpty) return const <TrainingTime>[];

    final snapshot = await _trainingTimesRef(teamId).get();
    return snapshot.docs
        .map((doc) => TrainingTime.fromJson(doc.data(), doc.id))
        .toList()
      ..sort(_byDayAndStart);
  }

  Future<TrainingTime> createTrainingTime({
    required String teamId,
    required TrainingTime trainingTime,
  }) async {
    if (!_firebaseReady) {
      throw StateError('Firebase is not initialized for this platform.');
    }

    final now = DateTime.now().toUtc();
    final validated = trainingTime.copyWith(
      teamId: teamId,
      createdAt: now,
      updatedAt: now,
    );
    if (!validated.isValid) {
      throw ArgumentError('Training time is invalid.');
    }

    final docRef = _trainingTimesRef(teamId).doc();
    await docRef.set(validated.toJson());
    return validated.copyWith(id: docRef.id);
  }

  Future<TrainingTime> updateTrainingTime({
    required String teamId,
    required TrainingTime trainingTime,
  }) async {
    if (!_firebaseReady) {
      throw StateError('Firebase is not initialized for this platform.');
    }

    final validated = trainingTime.copyWith(
      teamId: teamId,
      updatedAt: DateTime.now().toUtc(),
    );
    if (!validated.isValid) {
      throw ArgumentError('Training time is invalid.');
    }

    // Nur veraenderbare Felder schreiben (createdAt bleibt unberuehrt).
    await _trainingTimesRef(teamId).doc(trainingTime.id).update(<String, dynamic>{
      'dayOfWeek': validated.dayOfWeek,
      'startTime': validated.startTimeString,
      'endTime': validated.endTimeString,
      'location': validated.location,
      'notes': validated.notes,
      'updatedAt': Timestamp.fromDate(validated.updatedAt),
    });
    return validated;
  }

  Future<void> deleteTrainingTime({
    required String teamId,
    required String trainingTimeId,
  }) async {
    if (!_firebaseReady) {
      throw StateError('Firebase is not initialized for this platform.');
    }
    await _trainingTimesRef(teamId).doc(trainingTimeId).delete();
  }

  // ---------------------------------------------------------------------------
  // Members
  // orderBy('role').orderBy('displayName') brauchte ebenfalls einen
  // Composite-Index und sortierte Rollen alphabetisch (admin, coach, pending,
  // player). Jetzt clientseitig: admin > coach > player > pending.
  // ---------------------------------------------------------------------------

  static int _byRoleAndName(TeamMember a, TeamMember b) {
    final role = a.role.index.compareTo(b.role.index);
    return role != 0
        ? role
        : a.displayName.toLowerCase().compareTo(b.displayName.toLowerCase());
  }

  Stream<List<TeamMember>> watchMembers(String teamId) {
    if (!_firebaseReady || teamId.trim().isEmpty) {
      return const Stream<List<TeamMember>>.empty();
    }

    return _membersRef(teamId).snapshots().map(
      (snapshot) => snapshot.docs
          .map((doc) => TeamMember.fromJson(doc.data(), doc.id))
          .toList()
        ..sort(_byRoleAndName),
    );
  }

  Future<List<TeamMember>> fetchMembers(String teamId) async {
    if (!_firebaseReady || teamId.trim().isEmpty) return const <TeamMember>[];

    final snapshot = await _membersRef(teamId).get();
    return snapshot.docs
        .map((doc) => TeamMember.fromJson(doc.data(), doc.id))
        .toList()
      ..sort(_byRoleAndName);
  }

  Future<TeamMember?> fetchMember(String teamId, String userId) async {
    if (!_firebaseReady || teamId.trim().isEmpty || userId.trim().isEmpty) {
      return null;
    }

    try {
      final doc = await _membersRef(teamId).doc(userId).get();
      if (!doc.exists) return null;
      return TeamMember.fromJson(doc.data()!, doc.id);
    } on FirebaseException catch (e) {
      debugPrint('fetchMember failed: ${e.code}');
      return null;
    }
  }

  /// Repariert Teams, deren Admin-Mitglied fehlt (z.B. weil das alte
  /// createTeam() an den Rules gescheitert ist). Nur fuer den Ersteller.
  Future<TeamMember> ensureOwnerMember({
    required Team team,
    required String displayName,
    required String email,
    String avatarPhotoUrl = '',
  }) async {
    final uid = team.createdBy;
    final existing = await fetchMember(team.id, uid);
    if (existing != null) return existing;

    final now = DateTime.now().toUtc();
    final member = TeamMember(
      id: uid,
      teamId: team.id,
      userId: uid,
      displayName: displayName.trim(),
      email: email.trim(),
      role: TeamMemberRole.admin,
      avatarPhotoUrl: avatarPhotoUrl,
      joinedAt: now,
      updatedAt: now,
    );
    await _membersRef(team.id).doc(uid).set(member.toJson());
    return member;
  }

  /// Sucht einen Nutzer anhand der E-Mail in `users` und liefert ihn als
  /// (noch nicht gespeichertes) TeamMember.
  Future<TeamMember?> buildMemberFromEmail({
    required String teamId,
    required String email,
    required TeamMemberRole role,
  }) async {
    final trimmed = email.trim();
    if (trimmed.isEmpty) return null;

    var snapshot = await _firestore
        .collection('users')
        .where('email', isEqualTo: trimmed)
        .limit(1)
        .get();
    if (snapshot.docs.isEmpty && trimmed != trimmed.toLowerCase()) {
      snapshot = await _firestore
          .collection('users')
          .where('email', isEqualTo: trimmed.toLowerCase())
          .limit(1)
          .get();
    }
    if (snapshot.docs.isEmpty) return null;

    final doc = snapshot.docs.first;
    final data = doc.data();
    final now = DateTime.now().toUtc();

    return TeamMember(
      id: doc.id,
      teamId: teamId,
      userId: doc.id,
      displayName: (data['displayName'] as String?)?.trim() ?? '',
      email: (data['email'] as String?)?.trim() ?? trimmed,
      role: role,
      avatarPhotoUrl: (data['avatarPhotoUrl'] as String?)?.trim() ?? '',
      joinedAt: now,
      updatedAt: now,
    );
  }

  Future<TeamMember> addMember({
    required String teamId,
    required TeamMember member,
  }) async {
    if (!_firebaseReady) {
      throw StateError('Firebase is not initialized for this platform.');
    }

    final now = DateTime.now().toUtc();
    final validated = member.copyWith(
      id: member.userId,
      teamId: teamId,
      joinedAt: now,
      updatedAt: now,
    );

    await _membersRef(teamId).doc(member.userId).set(validated.toJson());
    return validated;
  }

  Future<TeamMember> updateMember({
    required String teamId,
    required TeamMember member,
  }) async {
    if (!_firebaseReady) {
      throw StateError('Firebase is not initialized for this platform.');
    }

    final updatedAt = DateTime.now().toUtc();
    await _membersRef(teamId).doc(member.id).update(<String, dynamic>{
      'role': member.role.name,
      'updatedAt': Timestamp.fromDate(updatedAt),
    });
    return member.copyWith(updatedAt: updatedAt);
  }

  Future<void> removeMember({
    required String teamId,
    required String memberId,
  }) async {
    if (!_firebaseReady) {
      throw StateError('Firebase is not initialized for this platform.');
    }
    await _membersRef(teamId).doc(memberId).delete();
  }

  // ---------------------------------------------------------------------------
  // Messages
  // ---------------------------------------------------------------------------

  Stream<List<TeamMessage>> watchMessages(String teamId, {int limit = 50}) {
    if (!_firebaseReady || teamId.trim().isEmpty) {
      return const Stream<List<TeamMessage>>.empty();
    }

    return _messagesRef(teamId)
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => TeamMessage.fromJson(doc.data(), doc.id))
              .toList()
            ..sort((a, b) => a.createdAt.compareTo(b.createdAt)),
        );
  }

  Future<List<TeamMessage>> fetchMessages(String teamId, {int limit = 50}) async {
    if (!_firebaseReady || teamId.trim().isEmpty) return const <TeamMessage>[];

    final snapshot = await _messagesRef(teamId)
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .get();

    return snapshot.docs
        .map((doc) => TeamMessage.fromJson(doc.data(), doc.id))
        .toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  }

  Future<TeamMessage> sendMessage({
    required String teamId,
    required TeamMessage message,
  }) async {
    if (!_firebaseReady) {
      throw StateError('Firebase is not initialized for this platform.');
    }

    final now = DateTime.now().toUtc();
    final validated = message.copyWith(
      teamId: teamId,
      content: message.content.trim(),
      createdAt: now,
      updatedAt: now,
    );
    if (!validated.isValid) {
      throw ArgumentError('Message is invalid.');
    }

    final docRef = _messagesRef(teamId).doc();
    await docRef.set(validated.toJson());
    return validated.copyWith(id: docRef.id);
  }

  Future<TeamMessage> updateMessage({
    required String teamId,
    required TeamMessage message,
  }) async {
    if (!_firebaseReady) {
      throw StateError('Firebase is not initialized for this platform.');
    }

    final validated = message.copyWith(
      content: message.content.trim(),
      updatedAt: DateTime.now().toUtc(),
      isEdited: true,
    );
    if (!validated.isValid) {
      throw ArgumentError('Message is invalid.');
    }

    // Nur diese drei Felder; die Rules erlauben nichts anderes.
    await _messagesRef(teamId).doc(message.id).update(<String, dynamic>{
      'content': validated.content,
      'isEdited': true,
      'updatedAt': Timestamp.fromDate(validated.updatedAt),
    });
    return validated;
  }

  Future<void> deleteMessage({
    required String teamId,
    required String messageId,
  }) async {
    if (!_firebaseReady) {
      throw StateError('Firebase is not initialized for this platform.');
    }
    await _messagesRef(teamId).doc(messageId).delete();
  }
}

final teamRepositoryProvider = Provider<TeamRepository>((ref) {
  return TeamRepository();
});
