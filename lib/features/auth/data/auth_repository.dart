import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../domain/user_profile.dart';

class AuthRepository {
  AuthRepository({FirebaseAuth? firebaseAuth, GoogleSignIn? googleSignIn})
    : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance,
      _googleSignIn = googleSignIn ?? GoogleSignIn.instance;

  final FirebaseAuth _firebaseAuth;
  final GoogleSignIn _googleSignIn;

  Stream<User?> authStateChanges() {
    if (Firebase.apps.isEmpty) {
      return const Stream<User?>.empty();
    }

    return _firebaseAuth.authStateChanges();
  }

  User? get currentUser =>
      Firebase.apps.isEmpty ? null : _firebaseAuth.currentUser;

  Future<User?> signInWithEmailAndPassword(
    String email,
    String password,
  ) async {
    if (Firebase.apps.isEmpty) {
      throw StateError('Firebase is not initialized for this platform.');
    }

    final credential = await _firebaseAuth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    return credential.user;
  }

  Future<User?> registerWithEmailAndPassword(
    String email,
    String password,
  ) async {
    if (Firebase.apps.isEmpty) {
      throw StateError('Firebase is not initialized for this platform.');
    }

    final credential = await _firebaseAuth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    return credential.user;
  }

  Future<User?> signInWithGoogle() async {
    if (Firebase.apps.isEmpty) {
      throw StateError('Firebase is not initialized for this platform.');
    }

    // Initialize Google Sign-In (safe to call multiple times)
    await _googleSignIn.initialize(
      serverClientId: _getServerClientId(),
    );

    // Trigger the authentication flow
    GoogleSignInAccount googleUser;
    try {
      googleUser = await _googleSignIn.authenticate();
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        throw StateError('Google Sign-In was cancelled.');
      }
      rethrow;
    }

    // Get the authentication tokens
    final idToken = googleUser.authentication.idToken;

    if (idToken == null) {
      throw StateError('Failed to get ID token from Google Sign-In.');
    }

    // Create a credential from the Google ID token
    final credential = GoogleAuthProvider.credential(
      idToken: idToken,
    );

    // Sign in to Firebase with the credential
    final userCredential = await _firebaseAuth.signInWithCredential(credential);
    return userCredential.user;
  }

  String _getServerClientId() {
    // The server client ID is needed for iOS and web
    // It can be found in the Google Cloud Console under OAuth 2.0 Client IDs
    // For now, we return an empty string and let Google Sign-In use the default
    // You should replace this with your actual server client ID
    return '';
  }

  Future<void> signOut() async {
    if (Firebase.apps.isEmpty) {
      return;
    }

    await _firebaseAuth.signOut();
    await _googleSignIn.signOut();
  }

  Future<UserProfile?> createProfileFromAuth(
    User user,
    String preferredLanguage,
  ) async {
    if (Firebase.apps.isEmpty) {
      throw StateError('Firebase is not initialized for this platform.');
    }

    final profile = UserProfile(
      uid: user.uid,
      displayName: user.displayName ?? user.email?.split('@').first ?? 'Player',
      email: user.email ?? '',
      countryCode: null,
      city: null,
      preferredLanguage: preferredLanguage,
      experienceLevel: 'beginner',
      bio: null,
      createdAt: DateTime.now().toUtc(),
      updatedAt: DateTime.now().toUtc(),
    );

    final firestore = FirebaseFirestore.instance;
    final profileData = profile.toJson();
    await firestore.collection('users').doc(user.uid).set(profileData);

    return profile;
  }
}
