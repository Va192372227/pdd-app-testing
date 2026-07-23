import 'dart:async';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:secure_voting_system/services/mock_database.dart';

// MockUser implements firebase_auth User and redirects missing members using noSuchMethod.
// This allows MockUser to be used anywhere User is required in AppState and UI.
class MockUser implements User {
  @override
  final String uid;
  @override
  final String? email;

  MockUser(this.uid, this.email);

  @override
  dynamic noSuchMethod(Invocation invocation) {
    return null;
  }
}

class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  bool get isFirebaseAvailable => Firebase.apps.isNotEmpty;

  FirebaseAuth get _auth => FirebaseAuth.instance;

  final StreamController<User?> _mockAuthStream = StreamController<User?>.broadcast();
  User? _currentMockUser;

  // Stream of auth-state changes – used by AppState
  Stream<User?> authStateChanges() {
    if (isFirebaseAvailable) {
      return _auth.authStateChanges();
    } else {
      // Send current state on subscribe
      scheduleMicrotask(() => _mockAuthStream.add(_currentMockUser));
      return _mockAuthStream.stream;
    }
  }

  // Current user
  User? get currentUser {
    if (isFirebaseAvailable) {
      return _auth.currentUser;
    } else {
      return _currentMockUser;
    }
  }

  // Sign in (core method)
  Future<User?> signIn({required String voterId, required String password}) async {
    if (isFirebaseAvailable) {
      final cleanVoterId = voterId.trim().toUpperCase();
      final usersQuery = await FirebaseFirestore.instance
          .collection('users')
          .where('voterId', isEqualTo: cleanVoterId)
          .limit(1)
          .get();
      if (usersQuery.docs.isEmpty) {
        throw Exception('Voter ID not registered');
      }
      final email = usersQuery.docs.first.get('email') as String;
      final cred = await _auth.signInWithEmailAndPassword(
          email: email, password: password);
      return cred.user;
    } else {
      final appUser = await MockDatabase.instance.signInMock(voterId, password);
      if (appUser != null) {
        _currentMockUser = MockUser(appUser.uid, appUser.email);
        _mockAuthStream.add(_currentMockUser);
        return _currentMockUser;
      }
      return null;
    }
  }

  // Public alias used by AppState / UI
  Future<User?> login({required String voterId, required String password}) =>
      signIn(voterId: voterId, password: password);

  // Register and save profile to Firestore
  Future<User?> register({
    required String email,
    required String password,
    required String fullName,
    String voterId = '',
    String mobile = '',
  }) async {
    if (isFirebaseAvailable) {
      final cred = await _auth.createUserWithEmailAndPassword(
          email: email, password: password);
      final uid = cred.user?.uid;
      if (uid != null) {
        await FirebaseFirestore.instance.collection('users').doc(uid).set({
          'voterId': voterId,
          'fullName': fullName,
          'email': email,
          'mobile': mobile,
          'role': 'voter',
          'hasVoted': false,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
      return cred.user;
    } else {
      final appUser = await MockDatabase.instance.registerMock(
        email: email,
        password: password,
        fullName: fullName,
        voterId: voterId,
        mobile: mobile,
      );
      if (appUser != null) {
        _currentMockUser = MockUser(appUser.uid, appUser.email);
        _mockAuthStream.add(_currentMockUser);
        return _currentMockUser;
      }
      return null;
    }
  }

  // Sign out (core)
  Future<void> signOut() async {
    if (isFirebaseAvailable) {
      await _auth.signOut();
    } else {
      _currentMockUser = null;
      _mockAuthStream.add(null);
    }
  }

  // Public alias used by AppState / UI
  Future<void> logout() => signOut();

  // Password reset
  Future<void> sendPasswordResetEmail({required String email}) async {
    if (isFirebaseAvailable) {
      await _auth.sendPasswordResetEmail(email: email);
    } else {
      MockDatabase.instance.addAuditLog('password_reset_request', {'email': email});
    }
  }

  // Email verification
  Future<void> sendEmailVerification() async {
    if (isFirebaseAvailable) {
      await _auth.currentUser?.sendEmailVerification();
    } else {
      MockDatabase.instance.addAuditLog('email_verification_request', {'uid': _currentMockUser?.uid});
    }
  }

  // Reload user to check verification status
  Future<void> reloadUser() async {
    if (isFirebaseAvailable) {
      await _auth.currentUser?.reload();
    }
  }

  // Check if email is verified
  bool get isEmailVerified {
    if (isFirebaseAvailable) {
      return _auth.currentUser?.emailVerified ?? false;
    } else {
      return true; // Mock users are automatically verified
    }
  }
}
