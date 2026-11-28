import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import '../data/community_repository.dart';
import '../domain/community.dart';

final communityRepositoryProvider = Provider<CommunityRepository>((ref) {
  if (Firebase.apps.isEmpty) {
    throw StateError('Firebase is not initialized.');
  }
  return CommunityRepository();
});

final communitiesStreamProvider = StreamProvider.autoDispose<List<Community>>((ref) {
  final user = FirebaseAuth.instance.currentUser;
  if (user == null) {
    return const Stream<List<Community>>.empty();
  }

  return ref.watch(communityRepositoryProvider).watchCommunitiesForUser(user.uid);
});

final sportCommunitiesStreamProvider =
    StreamProvider.autoDispose.family<List<Community>, String?>((ref, sport) {
  return ref
      .watch(communityRepositoryProvider)
      .watchCommunities(type: CommunityType.sport, sport: sport);
});

final regionCommunitiesStreamProvider =
    StreamProvider.autoDispose.family<List<Community>, ({String? countryCode, String? regionCode, String? city})>(
      (ref, params) {
        return ref.watch(communityRepositoryProvider).watchCommunities(
          type: CommunityType.region,
          countryCode: params.countryCode,
          regionCode: params.regionCode,
          city: params.city,
        );
      });

final publicCommunitiesStreamProvider =
    StreamProvider.autoDispose<List<Community>>((ref) {
  return ref
      .watch(communityRepositoryProvider)
      .watchCommunities(isPublic: true, limit: 100);
});

final communityStreamProvider =
    StreamProvider.autoDispose.family<Community?, String>((ref, communityId) {
  return ref.watch(communityRepositoryProvider).watchCommunity(communityId);
});

final communityMembershipStreamProvider =
    StreamProvider.autoDispose.family<CommunityMember?, ({String communityId, String userId})>((ref, params) {
  return ref
      .watch(communityRepositoryProvider)
      .watchMembership(params.communityId, params.userId);
});