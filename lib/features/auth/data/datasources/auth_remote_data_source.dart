import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../../core/constants/firestore_paths.dart';
import '../../../../core/errors/app_exception.dart';
import '../models/user_model.dart';

/// Remote data source for all Firebase Auth and user-profile Firestore operations.
class AuthRemoteDataSource {
  const AuthRemoteDataSource({
    required FirebaseAuth auth,
    required FirebaseFirestore firestore,
  })  : _auth = auth,
        _firestore = firestore;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  // ── Stream of the current Firebase user ──────────────────────────────────
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // ── Sign Up ───────────────────────────────────────────────────────────────
  Future<UserModel> signUp({
    required String email,
    required String password,
    required String displayName,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Update Firebase Auth display name.
      await credential.user!.updateDisplayName(displayName);

      // Create Firestore user document.
      final model = UserModel(
        userId: credential.user!.uid,
        email: email,
        displayName: displayName,
      );
      await _firestore
          .doc(FirestorePaths.userDoc(credential.user!.uid))
          .set({...model.toFirestore(), 'createdAt': FieldValue.serverTimestamp()});

      return model;
    } on FirebaseAuthException catch (e) {
      throw AuthException(_mapFirebaseAuthError(e.code));
    }
  }

  // ── Sign In ───────────────────────────────────────────────────────────────
  Future<UserModel> signIn({
    required String email,
    required String password,
  }) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return await fetchUserProfile(_auth.currentUser!.uid);
    } on FirebaseAuthException catch (e) {
      throw AuthException(_mapFirebaseAuthError(e.code));
    }
  }

  // ── Sign Out ──────────────────────────────────────────────────────────────
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } on FirebaseAuthException catch (e) {
      throw AuthException(e.message ?? 'Sign out failed.');
    }
  }

  // ── Fetch user profile from Firestore ─────────────────────────────────────
  Future<UserModel> fetchUserProfile(String uid) async {
    try {
      final doc = await _firestore.doc(FirestorePaths.userDoc(uid)).get();
      if (!doc.exists) throw const DataException('User profile not found.');
      return UserModel.fromFirestore(doc);
    } on FirebaseException catch (e) {
      throw DataException(e.message ?? 'Failed to fetch user profile.');
    }
  }

  // ── Update user profile ───────────────────────────────────────────────────
  Future<void> updateProfile(UserModel model) async {
    try {
      await _firestore
          .doc(FirestorePaths.userDoc(model.userId))
          .update(model.toFirestore());
    } on FirebaseException catch (e) {
      throw DataException(e.message ?? 'Failed to update profile.');
    }
  }

  // ── Specific Updates ──────────────────────────────────────────────────────
  Future<void> updateDisplayName(String displayName) async {
    try {
      final user = _auth.currentUser;
      if (user == null) throw const AuthException('No user logged in.');
      await user.updateDisplayName(displayName);
      await _firestore.doc(FirestorePaths.userDoc(user.uid)).update({'displayName': displayName});
    } on FirebaseException catch (e) {
      throw DataException(e.message ?? 'Failed to update name.');
    }
  }

  Future<void> toggleSavedDestination(String destinationId, bool isSaved) async {
    try {
      final user = _auth.currentUser;
      if (user == null) throw const AuthException('No user logged in.');
      await _firestore.doc(FirestorePaths.userDoc(user.uid)).update({
        'savedDestinationIds': isSaved
            ? FieldValue.arrayUnion([destinationId])
            : FieldValue.arrayRemove([destinationId])
      });
    } on FirebaseException catch (e) {
      throw DataException(e.message ?? 'Failed to save destination.');
    }
  }

  // ── Map Firebase Auth error codes → user-friendly messages ───────────────
  String _mapFirebaseAuthError(String code) {
    return switch (code) {
      'email-already-in-use' => 'This email is already registered.',
      'invalid-email' => 'Please enter a valid email address.',
      'weak-password' => 'Password must be at least 6 characters.',
      'user-not-found' => 'No account found with this email.',
      'wrong-password' => 'Incorrect password. Please try again.',
      'user-disabled' => 'This account has been disabled.',
      'too-many-requests' => 'Too many attempts. Please try again later.',
      _ => 'Authentication failed. Please try again.',
    };
  }
}
