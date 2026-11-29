import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

import '../domain/user_profile.dart';

class UserProfileRepository {
  UserProfileRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _usersRef =>
      _firestore.collection('users');

  Stream<UserProfile?> watchProfile(String uid) {
    if (Firebase.apps.isEmpty) {
      return const Stream<UserProfile?>.empty();
    }

    return _usersRef.doc(uid).snapshots().map((snapshot) {
      if (!snapshot.exists) {
        return null;
      }
      return UserProfile.fromJson({
        ...snapshot.data() ?? {},
        'uid': snapshot.id,
      });
    });
  }

  Future<UserProfile?> fetchProfile(String uid) async {
    if (Firebase.apps.isEmpty) {
      return null;
    }

    final snapshot = await _usersRef.doc(uid).get();
    if (!snapshot.exists) {
      return null;
    }

    return UserProfile.fromJson({...snapshot.data() ?? {}, 'uid': snapshot.id});
  }

  Future<bool> isDisplayNameTaken(String displayName, {String? excludeUid}) async {
    if (Firebase.apps.isEmpty) {
      throw StateError('Firebase is not initialized for this platform.');
    }

    final query = await _usersRef
        .where('displayName', isEqualTo: displayName.trim())
        .limit(1)
        .get();

    if (query.docs.isEmpty) {
      return false;
    }

    // If excludeUid is provided, check if the found document belongs to a different user
    if (excludeUid != null) {
      return query.docs.first.id != excludeUid;
    }

    return true;
  }

  Future<void> saveProfile(UserProfile profile) async {
    if (Firebase.apps.isEmpty) {
      throw StateError('Firebase is not initialized for this platform.');
    }

    profile.validate();

    // Check if display name is unique (excluding current user)
    final isTaken = await isDisplayNameTaken(profile.displayName, excludeUid: profile.uid);
    if (isTaken) {
      throw ArgumentError('Display name is already taken.');
    }

    // ignore: avoid_print
    print('Saving profile for user: ${profile.uid}');
    // ignore: avoid_print
    print('Profile data: ${profile.toJson()}');

    try {
      await _usersRef
          .doc(profile.uid)
          .set(profile.toJson(), SetOptions(merge: true));
      // ignore: avoid_print
      print('Profile saved successfully');
    } catch (error, stackTrace) {
      // ignore: avoid_print
      print('Profile save error: $error');
      // ignore: avoid_print
      print('Stack trace: $stackTrace');
      rethrow;
    }
  }

  Future<void> updateProfile(UserProfile profile) async {
    if (Firebase.apps.isEmpty) {
      throw StateError('Firebase is not initialized for this platform.');
    }

    final nextProfile = profile.copyWith(updatedAt: DateTime.now().toUtc());
    nextProfile.validate();

    // Check if display name is unique (excluding current user)
    final isTaken = await isDisplayNameTaken(nextProfile.displayName, excludeUid: nextProfile.uid);
    if (isTaken) {
      throw ArgumentError('Display name is already taken.');
    }

    // ignore: avoid_print
    print('Updating profile for user: ${nextProfile.uid}');
    // ignore: avoid_print
    print('Profile data: ${nextProfile.toJson()}');

    // Interessen werden getrennt ueber updateInterests() gespeichert und hier
    // bewusst nicht mitgeschrieben (kein Ueberschreiben durch das Formular).
    final data = nextProfile.toJson()..remove('interestCategoryIds');

    try {
      await _usersRef
          .doc(nextProfile.uid)
          .set(data, SetOptions(merge: true));
      // ignore: avoid_print
      print('Profile updated successfully');
    } catch (error, stackTrace) {
      // ignore: avoid_print
      print('Profile update error: $error');
      // ignore: avoid_print
      print('Stack trace: $stackTrace');
      rethrow;
    }
  }

  /// Updates a user's role. Only callable by admins (enforced by Security Rules).
  Future<void> updateUserRole(String targetUid, UserRole role) async {
    if (Firebase.apps.isEmpty) {
      throw StateError('Firebase is not initialized for this platform.');
    }

    await _usersRef.doc(targetUid).update({
      'role': role.name,
      'updatedAt': DateTime.now().toUtc(),
    });
  }

  /// Updates only the user's interest categories (isolated from other profile fields).
  Future<void> updateInterests(String uid, List<String> interestCategoryIds) async {
    if (Firebase.apps.isEmpty) {
      throw StateError('Firebase is not initialized for this platform.');
    }

    final ids = interestCategoryIds.map((id) => id.trim()).toSet().toList();
    if (ids.length > UserProfile.maxInterests) {
      throw ArgumentError(
        'At most ${UserProfile.maxInterests} interests are allowed.',
      );
    }
    if (ids.any((id) => id.isEmpty)) {
      throw ArgumentError('Interest ids must not be empty.');
    }

    await _usersRef.doc(uid).update({
      'interestCategoryIds': ids,
      'updatedAt': DateTime.now().toUtc(),
    });
  }

  /// Fetches all users with a specific role. Admin only.
  Future<List<UserProfile>> fetchUsersByRole(UserRole role) async {
    if (Firebase.apps.isEmpty) {
      throw StateError('Firebase is not initialized for this platform.');
    }

    final query = await _usersRef.where('role', isEqualTo: role.name).get();
    return query.docs
        .map((doc) => UserProfile.fromJson({...doc.data(), 'uid': doc.id}))
        .toList();
  }
}
