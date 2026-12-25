import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

class FirebaseService {
  FirebaseAuth? _auth;
  FirebaseFirestore? _firestore;

  FirebaseService() {
    if (Firebase.apps.isNotEmpty) {
      _auth = FirebaseAuth.instance;
      _firestore = FirebaseFirestore.instance;
    }
  }

  FirebaseAuth? get authInstance => _auth;
  bool get isAvailable => _auth != null;
  String? get uid => _auth?.currentUser?.uid;
  String? get email => _auth?.currentUser?.email;
  bool get isAnonymous => _auth?.currentUser?.isAnonymous ?? true;
  FirebaseFirestore? get firestoreOrNull => _firestore;
  Stream<User?>? get authStateChanges => _auth?.authStateChanges();

  Future<String?> getIdToken({bool forceRefresh = false}) async {
    final auth = _auth;
    if (auth == null) return null;
    final user = auth.currentUser;
    if (user == null) return null;
    try {
      return await user.getIdToken(forceRefresh);
    } catch (e) {
      debugPrint('Failed to get ID token: $e');
      return null;
    }
  }

  Future<String?> ensureSignedIn() async {
    final auth = _auth;
    if (auth == null) return null;
    try {
      final existing = auth.currentUser;
      if (existing != null) return existing.uid;
      final cred = await auth.signInAnonymously();
      return cred.user?.uid;
    } catch (e) {
      debugPrint('Firebase sign-in unavailable: $e');
      return null;
    }
  }

  Future<User?> signUp(String email, String password) async {
    final auth = _auth;
    if (auth == null) {
      throw StateError('Firebase is not available on this device yet.');
    }
    final current = auth.currentUser;
    if (current != null && current.isAnonymous) {
      final credential =
      EmailAuthProvider.credential(email: email, password: password);
      final result = await current.linkWithCredential(credential);
      return result.user;
    }
    final result = await auth.createUserWithEmailAndPassword(
        email: email, password: password);
    return result.user;
  }

  Future<User?> signIn(String email, String password) async {
    final auth = _auth;
    if (auth == null) {
      throw StateError('Firebase is not available on this device yet.');
    }
    final result =
    await auth.signInWithEmailAndPassword(email: email, password: password);
    return result.user;
  }

  Future<void> signOut() async {
    final auth = _auth;
    if (auth == null) return;
    await auth.signOut();
    await ensureSignedIn();
  }

  CollectionReference<Map<String, dynamic>> moviesRef() {
    final id = uid;
    final fs = _firestore;
    if (id == null || fs == null) {
      throw StateError('FirebaseService.moviesRef() called before sign-in');
    }
    return fs.collection('users').doc(id).collection('movies');
  }
}

String authErrorMessage(FirebaseAuthException e) {
  switch (e.code) {
    case 'invalid-email':
      return 'That email address doesn\'t look right.';
    case 'user-disabled':
      return 'This account has been disabled.';
    case 'user-not-found':
    case 'wrong-password':
    case 'invalid-credential':
      return 'Email or password is incorrect.';
    case 'email-already-in-use':
    case 'credential-already-in-use':
      return 'An account with this email already exists — try signing in instead.';
    case 'weak-password':
      return 'Password should be at least 6 characters.';
    case 'network-request-failed':
      return 'No connection — check your internet and try again.';
    case 'too-many-requests':
      return 'Too many attempts. Please wait a moment and try again.';
    default:
      return e.message ?? 'Something went wrong. Please try again.';
  }
}