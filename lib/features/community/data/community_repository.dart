import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import '../domain/community.dart';

class CommunityRepository {
  CommunityRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _communitiesRef =>
      _firestore.collection('communities');

  CollectionReference<Map<String, dynamic>> _membersRef(String communityId) =>
      _communitiesRef.doc(communityId).collection('members');

  /// Wraps a stream to catch transient errors and re-emit the last good value
  Stream<T> _resilientStream<T>(Stream<T> stream, {T? initialValue}) {
    T? lastGoodValue = initialValue;
    return stream.transform(StreamTransformer<T, T>.fromHandlers(
      handleData: (data, sink) {
        lastGoodValue = data;
        sink.add(data);
      },
      handleError: (error, stackTrace, sink) {
        print('  Stream error caught (will retry): $error');
        // Re-emit last good value if available
        if (lastGoodValue != null) {
          sink.add(lastGoodValue as T);
        }
      },
    ));
  }

  Stream<Community?> watchCommunity(String communityId) {
    if (Firebase.apps.isEmpty) {
      return const Stream<Community?>.empty();
    }

    return _communitiesRef.doc(communityId).snapshots().map((snapshot) {
      if (!snapshot.exists) return null;
      return Community.fromJson({...snapshot.data()!, 'id': snapshot.id});
    });
  }

  Future<Community?> fetchCommunity(String communityId) async {
    if (Firebase.apps.isEmpty) return null;

    final snapshot = await _communitiesRef.doc(communityId).get();
    if (!snapshot.exists) return null;

    return Community.fromJson({...snapshot.data()!, 'id': snapshot.id});
  }

  Stream<List<Community>> watchCommunities({
    CommunityType? type,
    String? sport,
    String? countryCode,
    String? regionCode,
    String? city,
    String? parentId,
    bool? isPublic,
    int limit = 50,
  }) {
    if (Firebase.apps.isEmpty) {
      return const Stream<List<Community>>.empty();
    }

    Query<Map<String, dynamic>> query = _communitiesRef
        .orderBy('name')
        .limit(limit);

    if (type != null) {
      query = query.where('type', isEqualTo: type.name);
    }
    if (sport != null) {
      query = query.where('sport', isEqualTo: sport);
    }
    if (countryCode != null) {
      query = query.where('countryCode', isEqualTo: countryCode.toUpperCase());
    }
    if (regionCode != null) {
      query = query.where('regionCode', isEqualTo: regionCode);
    }
    if (city != null) {
      query = query.where('city', isEqualTo: city);
    }
    if (parentId != null) {
      query = query.where('parentId', isEqualTo: parentId);
    }
    if (isPublic != null) {
      query = query.where('isPublic', isEqualTo: isPublic);
    }

    return _resilientStream(query.snapshots().map((snapshot) =>
        snapshot.docs
            .map((doc) => Community.fromJson({...doc.data(), 'id': doc.id}))
            .toList()), initialValue: <Community>[]);
  }

  Future<List<Community>> fetchCommunities({
    CommunityType? type,
    String? sport,
    String? countryCode,
    String? regionCode,
    String? city,
    String? parentId,
    bool? isPublic,
    int limit = 50,
  }) async {
    if (Firebase.apps.isEmpty) return [];

    Query<Map<String, dynamic>> query = _communitiesRef
        .orderBy('name')
        .limit(limit);

    if (type != null) {
      query = query.where('type', isEqualTo: type.name);
    }
    if (sport != null) {
      query = query.where('sport', isEqualTo: sport);
    }
    if (countryCode != null) {
      query = query.where('countryCode', isEqualTo: countryCode.toUpperCase());
    }
    if (regionCode != null) {
      query = query.where('regionCode', isEqualTo: regionCode);
    }
    if (city != null) {
      query = query.where('city', isEqualTo: city);
    }
    if (parentId != null) {
      query = query.where('parentId', isEqualTo: parentId);
    }
    if (isPublic != null) {
      query = query.where('isPublic', isEqualTo: isPublic);
    }

    final snapshot = await query.get();
    return snapshot.docs
        .map((doc) => Community.fromJson({...doc.data(), 'id': doc.id}))
        .toList();
  }

  Future<List<Community>> fetchCommunitiesForUser(String userId) async {
    if (Firebase.apps.isEmpty) return [];

    // Get communities where user is a member
    final memberQuery = await _firestore
        .collectionGroup('members')
        .where('userId', isEqualTo: userId)
        .get();

    final communityIds = memberQuery.docs
        .map((doc) => doc.data()['communityId'] as String)
        .toSet();

    if (communityIds.isEmpty) return [];

    // Fetch community details (Firestore 'in' query limited to 10)
    final communities = <Community>[];
    final batches = communityIds
        .toList()
        .sublist(0, communityIds.length > 10 ? 10 : communityIds.length);

    for (final batch in [batches]) {
      final snapshot = await _communitiesRef
          .where(FieldPath.documentId, whereIn: batch)
          .get();
      communities.addAll(snapshot.docs.map(
          (doc) => Community.fromJson({...doc.data(), 'id': doc.id})));
    }

    return communities;
  }

  Stream<List<Community>> watchCommunitiesForUser(String userId) {
    if (Firebase.apps.isEmpty) {
      return const Stream<List<Community>>.empty();
    }

    print('=== watchCommunitiesForUser DEBUG ===');
    print('  userId: $userId');

    final baseStream = _firestore
        .collectionGroup('members')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .asyncMap((memberSnapshot) async {
      print('  Member snapshot docs: ${memberSnapshot.docs.length}');
      for (final doc in memberSnapshot.docs) {
        print('    Member doc: ${doc.id} data: ${doc.data()}');
      }

      final communityIds = memberSnapshot.docs
          .map((doc) => doc.data()['communityId'] as String)
          .toSet();

      print('  Community IDs: $communityIds');

      if (communityIds.isEmpty) return <Community>[];

      final communities = <Community>[];
      final batches = communityIds
          .toList()
          .sublist(0, communityIds.length > 10 ? 10 : communityIds.length);

      for (final batch in [batches]) {
        print('  Fetching communities batch: $batch');
        try {
          final snapshot = await _communitiesRef
              .where(FieldPath.documentId, whereIn: batch)
              .get();
          print('  Community docs fetched: ${snapshot.docs.length}');
          for (final doc in snapshot.docs) {
            print('    Community doc: ${doc.id} data: ${doc.data()}');
          }
          communities.addAll(snapshot.docs.map(
              (doc) => Community.fromJson({...doc.data(), 'id': doc.id})));
        } catch (e, stackTrace) {
          print('  ERROR fetching communities batch: $e');
          print('  Stack: $stackTrace');
          rethrow;
        }
      }

      return communities;
    });

    return _resilientStream(baseStream, initialValue: <Community>[]);
  }

  Future<Community> createCommunity(Community community) async {
    if (Firebase.apps.isEmpty) {
      throw StateError('Firebase is not initialized for this platform.');
    }

    final currentUser = FirebaseAuth.instance.currentUser;
    print('=== createCommunity DEBUG ===');
    print('  currentUser: ${currentUser?.uid}');
    print('  community.createdBy: ${community.createdBy}');
    print('  community.toJson(): ${community.toJson()}');

    final docRef = _communitiesRef.doc();
    final newCommunity = community.copyWith(
      id: docRef.id,
      createdAt: DateTime.now().toUtc(),
      updatedAt: DateTime.now().toUtc(),
    );

    print('  newCommunity.toJson(): ${newCommunity.toJson()}');

    await docRef.set(newCommunity.toJson());
    print('  Community document created');

    // Add creator as admin member
    if (newCommunity.createdBy != null) {
      final memberData = CommunityMember(
        communityId: docRef.id,
        userId: newCommunity.createdBy!,
        role: CommunityMemberRole.admin,
        joinedAt: DateTime.now().toUtc(),
      ).toJson();
      print('  Adding member: $memberData');
      try {
        await _membersRef(docRef.id).doc(newCommunity.createdBy).set(memberData);
        print('  Member added successfully');
      } catch (e, stackTrace) {
        print('  ERROR adding member: $e');
        print('  Stack: $stackTrace');
        rethrow;
      }
    }

    return newCommunity;
  }

  Future<void> updateCommunity(Community community) async {
    if (Firebase.apps.isEmpty) {
      throw StateError('Firebase is not initialized for this platform.');
    }

    final updated = community.copyWith(updatedAt: DateTime.now().toUtc());
    await _communitiesRef.doc(community.id).set(updated.toJson());
  }

  Future<void> deleteCommunity(String communityId) async {
    if (Firebase.apps.isEmpty) {
      throw StateError('Firebase is not initialized for this platform.');
    }

    // Delete subcollections first (members)
    final membersSnapshot = await _membersRef(communityId).get();
    final batch = _firestore.batch();
    for (final doc in membersSnapshot.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();

    // Delete community document
    await _communitiesRef.doc(communityId).delete();
  }

  Future<void> joinCommunity(String communityId, String userId) async {
    if (Firebase.apps.isEmpty) {
      throw StateError('Firebase is not initialized for this platform.');
    }

    final currentUser = FirebaseAuth.instance.currentUser;
    print('=== joinCommunity DEBUG ===');
    print('  currentUser: ${currentUser?.uid}');
    print('  target userId: $userId');
    print('  communityId: $communityId');

    // Check user role in Firestore
    final userDoc = await _firestore.collection('users').doc(userId).get();
    print('  User doc exists: ${userDoc.exists}');
    if (userDoc.exists) {
      print('  User role: ${userDoc.data()?['role']}');
    }

    final memberRef = _membersRef(communityId).doc(userId);
    final memberSnapshot = await memberRef.get();

    print('  Member exists: ${memberSnapshot.exists}');

    if (memberSnapshot.exists) {
      throw StateError('User is already a member of this community.');
    }

    final memberData = CommunityMember(
      communityId: communityId,
      userId: userId,
      role: CommunityMemberRole.member,
      joinedAt: DateTime.now().toUtc(),
    ).toJson();
    print('  Adding member: $memberData');

    try {
      await memberRef.set(memberData);
      print('  Member added successfully');

      // Increment member count
      await _communitiesRef.doc(communityId).update({
        'memberCount': FieldValue.increment(1),
      });
      print('  Member count incremented');
    } catch (e, stackTrace) {
      print('  ERROR in joinCommunity: $e');
      print('  Stack: $stackTrace');
      rethrow;
    }
  }

  Future<void> leaveCommunity(String communityId, String userId) async {
    if (Firebase.apps.isEmpty) {
      throw StateError('Firebase is not initialized for this platform.');
    }

    final memberRef = _membersRef(communityId).doc(userId);
    final memberSnapshot = await memberRef.get();

    if (!memberSnapshot.exists) {
      throw StateError('User is not a member of this community.');
    }

    await memberRef.delete();

    // Decrement member count
    await _communitiesRef.doc(communityId).update({
      'memberCount': FieldValue.increment(-1),
    });
  }

  Future<bool> isMember(String communityId, String userId) async {
    if (Firebase.apps.isEmpty) return false;

    final snapshot = await _membersRef(communityId).doc(userId).get();
    return snapshot.exists;
  }

  Stream<CommunityMember?> watchMembership(String communityId, String userId) {
    if (Firebase.apps.isEmpty) {
      return const Stream<CommunityMember?>.empty();
    }

    return _membersRef(communityId).doc(userId).snapshots().map((snapshot) {
      if (!snapshot.exists) return null;
      return CommunityMember.fromJson(
          {...snapshot.data()!, 'communityId': communityId, 'userId': userId});
    });
  }

  Future<void> setMemberRole(
    String communityId,
    String userId,
    CommunityMemberRole role,
  ) async {
    if (Firebase.apps.isEmpty) {
      throw StateError('Firebase is not initialized for this platform.');
    }

    await _membersRef(communityId).doc(userId).update({'role': role.name});

    if (role == CommunityMemberRole.moderator ||
        role == CommunityMemberRole.admin) {
      await _communitiesRef.doc(communityId).update({
        'moderatorUids': FieldValue.arrayUnion([userId]),
      });
    }
  }
}