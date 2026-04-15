import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'dto/user_directory_entry_dto.dart';
import 'dto/user_profile_dto.dart';
import '../domain/app_user.dart';
import '../domain/auth_repository.dart';

class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository({
    required FirebaseAuth firebaseAuth,
    required GoogleSignIn googleSignIn,
    required FirebaseFirestore firestore,
  }) : _firebaseAuth = firebaseAuth,
       _googleSignIn = googleSignIn,
       _firestore = firestore;

  final FirebaseAuth _firebaseAuth;
  final GoogleSignIn _googleSignIn;
  final FirebaseFirestore _firestore;

  bool _googleInitialized = false;

  @override
  AppUser? get currentUser {
    final user = _firebaseAuth.currentUser;
    if (user == null) {
      return null;
    }
    return _toAppUser(user);
  }

  @override
  Stream<AppUser?> authStateChanges() {
    return _firebaseAuth.authStateChanges().asyncMap((user) async {
      if (user == null) {
        return null;
      }

      final appUser = _toAppUser(user);
      await _syncUserProfile(user, appUser);
      return appUser;
    });
  }

  @override
  Future<AppUser> signInWithGoogle() async {
    await _ensureGoogleInitialized();

    final googleUser = await _googleSignIn.authenticate();
    final googleAuth = googleUser.authentication;

    final credential = GoogleAuthProvider.credential(
      idToken: googleAuth.idToken,
    );

    final userCredential = await _firebaseAuth.signInWithCredential(credential);
    final firebaseUser = userCredential.user;
    if (firebaseUser == null) {
      throw StateError('Google sign-in completed without a Firebase user.');
    }

    final appUser = _toAppUser(firebaseUser);
    await _syncUserProfile(firebaseUser, appUser);
    return appUser;
  }

  @override
  Future<void> signOut() async {
    await _firebaseAuth.signOut();
    await _googleSignIn.signOut();
  }

  Future<void> _ensureGoogleInitialized() async {
    if (_googleInitialized) {
      return;
    }

    await _googleSignIn.initialize();
    _googleInitialized = true;
  }

  AppUser _toAppUser(User user) {
    return AppUser(
      uid: user.uid,
      email: user.email ?? '',
      displayName: user.displayName ?? 'Traveler',
      photoUrl: user.photoURL,
    );
  }

  Future<void> _syncUserProfile(User firebaseUser, AppUser user) async {
    try {
      await _upsertUserProfile(user);
    } on FirebaseException catch (error) {
      if (error.code != 'permission-denied') {
        rethrow;
      }

      await firebaseUser.getIdToken(true);

      try {
        await _upsertUserProfile(user);
      } on FirebaseException catch (retryError) {
        if (retryError.code != 'permission-denied') {
          rethrow;
        }

        debugPrint(
          'Skipping profile sync for ${user.uid} because Firestore denied access. '
          'Check deployed rules for /users/{uid} and /user_directory/{uid}.',
        );
      }
    }
  }

  Future<void> _upsertUserProfile(AppUser user) {
    final userRef = _firestore.collection('users').doc(user.uid);
    final directoryRef = _firestore.collection('user_directory').doc(user.uid);
    final profileDto = UserProfileDto.fromDomain(user);
    final directoryDto = UserDirectoryEntryDto(
      uid: user.uid,
      email: user.email,
      emailLower: user.emailLower,
      displayName: user.displayName,
      photoUrl: user.photoUrl,
    );
    return _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(userRef);
      final payload = {
        ...profileDto.toDocument(),
        'updatedAt': FieldValue.serverTimestamp(),
      };
      final directoryPayload = {
        ...directoryDto.toDocument(),
        'updatedAt': FieldValue.serverTimestamp(),
      };

      if (!snapshot.exists) {
        payload['createdAt'] = FieldValue.serverTimestamp();
        directoryPayload['createdAt'] = FieldValue.serverTimestamp();
      }

      transaction.set(userRef, payload, SetOptions(merge: true));
      transaction.set(directoryRef, directoryPayload, SetOptions(merge: true));
    });
  }
}
