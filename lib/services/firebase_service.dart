import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../firebase_options.dart';

/// Manages Firebase initialization and exposes shared Firebase service instances.
class FirebaseService {
  FirebaseService._();

  static final FirebaseService instance = FirebaseService._();

  bool _initialized = false;
  String? _initializationError;

  bool get isInitialized => _initialized;
  String? get initializationError => _initializationError;

  /// Initializes Firebase using the generated [DefaultFirebaseOptions].
  ///
  /// Does not fall back to mock data or fabricated credentials if configuration
  /// is missing; instead captures the real error so the UI can explain what
  /// setup step is required.
  Future<bool> initialize() async {
    if (_initialized) return true;

    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      _initialized = true;
      _initializationError = null;
      return true;
    } on UnsupportedError catch (e) {
      _initialized = false;
      _initializationError = e.message ?? 'Firebase is not configured yet.';
      debugPrint('FirebaseService initialization skipped: $e');
      return false;
    } on FirebaseException catch (e) {
      _initialized = false;
      _initializationError =
          e.message ?? 'Firebase failed to initialize (${e.code}).';
      debugPrint('FirebaseService FirebaseException: $e');
      return false;
    } catch (e) {
      _initialized = false;
      _initializationError = 'Firebase initialization error: $e';
      debugPrint('FirebaseService unexpected error: $e');
      return false;
    }
  }

  FirebaseAuth get auth {
    _ensureInitialized();
    return FirebaseAuth.instance;
  }

  FirebaseFirestore get firestore {
    _ensureInitialized();
    return FirebaseFirestore.instance;
  }

  /// Reference to `users/{uid}`.
  DocumentReference<Map<String, dynamic>> userDocument(String uid) {
    return firestore.collection('users').doc(uid);
  }

  /// Reference to `users/{uid}/expenses`.
  CollectionReference<Map<String, dynamic>> expensesCollection(String uid) {
    return userDocument(uid).collection('expenses');
  }

  void _ensureInitialized() {
    if (!_initialized) {
      throw StateError(
        _initializationError ??
            'FirebaseService.initialize() has not succeeded.',
      );
    }
  }
}
