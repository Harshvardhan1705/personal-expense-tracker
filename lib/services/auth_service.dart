import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'firebase_service.dart';

/// User-facing exception thrown by [AuthService] with clean error messages.
class AppAuthException implements Exception {
  const AppAuthException(this.message, {this.code});

  final String message;
  final String? code;

  @override
  String toString() => message;
}

/// Handles real Firebase Authentication (Email & Password) and user profile
/// persistence in Cloud Firestore (`users/{uid}`).
class AuthService {
  AuthService({FirebaseAuth? auth, FirebaseFirestore? firestore})
    : _authOverride = auth,
      _firestoreOverride = firestore;

  final FirebaseAuth? _authOverride;
  final FirebaseFirestore? _firestoreOverride;

  FirebaseAuth get _auth => _authOverride ?? FirebaseService.instance.auth;
  FirebaseFirestore get _firestore =>
      _firestoreOverride ?? FirebaseService.instance.firestore;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  Future<User> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw const AppAuthException(
          'Sign-in succeeded but no user profile was returned.',
        );
      }
      return user;
    } on FirebaseAuthException catch (e) {
      throw AppAuthException(_mapAuthError(e), code: e.code);
    } on AppAuthException {
      rethrow;
    } catch (_) {
      throw const AppAuthException(
        'Unable to sign in right now. Please check your connection and try again.',
      );
    }
  }

  Future<User> registerWithEmailAndPassword({
    required String name,
    required String email,
    required String password,
  }) async {
    final trimmedName = name.trim();
    final trimmedEmail = email.trim();

    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: trimmedEmail,
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw const AppAuthException(
          'Account creation succeeded but no user profile was returned.',
        );
      }

      await user.updateDisplayName(trimmedName);

      // Persist basic profile document matching firestore.rules (`users/{uid}`).
      await _firestore.collection('users').doc(user.uid).set(<String, dynamic>{
        'uid': user.uid,
        'displayName': trimmedName,
        'email': trimmedEmail,
        'createdAt': FieldValue.serverTimestamp(),
      });

      await user.reload();
      return _auth.currentUser ?? user;
    } on FirebaseAuthException catch (e) {
      throw AppAuthException(_mapAuthError(e), code: e.code);
    } on FirebaseException catch (e) {
      throw AppAuthException(
        e.code == 'permission-denied'
            ? 'Account created, but saving your profile was denied by Firestore rules.'
            : 'Account created, but we could not save your profile right now.',
        code: e.code,
      );
    } on AppAuthException {
      rethrow;
    } catch (_) {
      throw const AppAuthException(
        'Unable to create your account right now. Please try again.',
      );
    }
  }

  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } on FirebaseAuthException catch (e) {
      throw AppAuthException(_mapAuthError(e), code: e.code);
    } catch (_) {
      throw const AppAuthException('Unable to sign out right now.');
    }
  }

  static String _mapAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'The email address format is invalid.';
      case 'user-disabled':
        return 'This account has been disabled. Please contact support.';
      case 'user-not-found':
        return 'No account was found with this email address.';
      case 'wrong-password':
      case 'invalid-credential':
        return 'Incorrect email or password. Please try again.';
      case 'email-already-in-use':
        return 'An account already exists with this email address.';
      case 'weak-password':
        return 'Password is too weak. Use at least 6 characters.';
      case 'operation-not-allowed':
        return 'Email/Password sign-in is not enabled in Firebase Authentication.';
      case 'too-many-requests':
        return 'Too many attempts. Please wait a moment and try again.';
      case 'network-request-failed':
        return 'Network error. Please check your internet connection.';
      default:
        return e.message ?? 'Authentication failed (${e.code}).';
    }
  }
}
