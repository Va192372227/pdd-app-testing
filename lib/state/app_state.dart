import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:secure_voting_system/models/app_user.dart';
import 'package:secure_voting_system/models/candidate.dart';
import 'package:secure_voting_system/models/election.dart';
import 'package:secure_voting_system/models/vote.dart';
import 'package:secure_voting_system/services/auth_service.dart';
import 'package:secure_voting_system/services/firestore_service.dart';
import 'package:secure_voting_system/services/encryption_service.dart';
import 'package:secure_voting_system/services/mock_database.dart';

class AppState extends ChangeNotifier {
  // Services
  final AuthService _authService = AuthService.instance;
  final FirestoreService _firestore = FirestoreService.instance;
  final EncryptionService _encryption = EncryptionService.instance;

  // User state
  AppUser? _user;
  AppUser? get user => _user;
  bool get isAuthenticated => _user != null;
  String? get voterId => _user?.voterId;
  bool get hasVoted => _user?.hasVoted ?? false;
  String? get userRole => _user?.role;
  bool get isAdmin => _user?.role == 'admin' || _user?.role == 'super_admin' || _user?.role == 'election_officer';
  bool get isSuperAdmin => _user?.role == 'super_admin';
  bool get isElectionOfficer => _user?.role == 'election_officer';
  bool get isCandidateRole => _user?.role == 'candidate';
  bool get isVoterRole => _user?.role == 'voter';

  // Collections
  List<Candidate> _candidates = [];
  List<Candidate> get candidates => List.unmodifiable(_candidates);

  Election? _currentElection;
  Election? get currentElection => _currentElection;

  List<Election> _allElections = [];
  List<Election> get allElections => List.unmodifiable(_allElections);

  List<AppUser> _allVoters = [];

  // Vote analytics
  final Map<String, int> _voteCounts = {};
  Map<String, int> get voteCounts => Map.unmodifiable(_voteCounts);

  int get totalVotes => _voteCounts.values.fold(0, (a, b) => a + b);

  String get winnerId {
    if (_voteCounts.isEmpty) return '';
    return _voteCounts.entries.reduce((a, b) => a.value > b.value ? a : b).key;
  }

  Candidate? get winnerCandidate {
    if (_candidates.isEmpty || winnerId.isEmpty) return null;
    try {
      return _candidates.firstWhere((c) => c.id == winnerId);
    } catch (_) {
      return null;
    }
  }

  // Admin audit logs & voter list
  List<Map<String, dynamic>> get auditLogs {
    if (_authService.isFirebaseAvailable) {
      // Return a basic mock or fetch from Firestore (mocked for visual presentation)
      return MockDatabase.instance.getAuditLogs();
    } else {
      return MockDatabase.instance.getAuditLogs();
    }
  }

  List<AppUser> get allVoters {
    if (_authService.isFirebaseAvailable) {
      return List.unmodifiable(_allVoters);
    } else {
      return MockDatabase.instance.allVotersList;
    }
  }

  // Subscriptions
  StreamSubscription<AppUser?>? _userSub;
  StreamSubscription<List<Candidate>>? _candidatesSub;
  StreamSubscription<List<Election>>? _electionsSub;
  StreamSubscription<List<Vote>>? _votesSub;
  StreamSubscription<List<AppUser>>? _allVotersSub;

  AppState() {
    // Listen to Firebase/Mock auth changes.
    _authService.authStateChanges().listen(_onAuthStateChanged);
  }

  void _onAuthStateChanged(User? firebaseUser) async {
    // Cancel any previous listeners.
    await _userSub?.cancel();
    await _candidatesSub?.cancel();
    await _electionsSub?.cancel();
    await _votesSub?.cancel();
    await _allVotersSub?.cancel();

    if (firebaseUser == null) {
      // Not signed in.
      _user = null;
      _candidates = [];
      _currentElection = null;
      _allElections = [];
      _allVoters = [];
      _voteCounts.clear();
      notifyListeners();
      return;
    }

    // Subscribe to user document.
    _userSub = _firestore.userStream(firebaseUser.uid).listen((user) {
      _user = user;
      
      if (user != null && (user.role == 'admin' || user.role == 'super_admin' || user.role == 'election_officer')) {
        _allVotersSub?.cancel();
        _allVotersSub = _firestore.allUsersStream().listen((votersList) {
          _allVoters = votersList;
          notifyListeners();
        });
      } else {
        _allVoters = [];
        _allVotersSub?.cancel();
      }
      
      notifyListeners();
    });

    // Subscribe to candidates collection.
    _candidatesSub = _firestore.candidatesStream().listen((list) {
      _candidates = list;
      notifyListeners();
    });

    // Subscribe to elections collection
    _electionsSub = _firestore.electionsStream().listen((list) {
      _allElections = list;
      if (list.isEmpty) {
        _currentElection = null;
      } else {
        try {
          _currentElection = list.firstWhere(
            (e) => e.status == 'ongoing',
          );
        } catch (_) {
          try {
            _currentElection = list.firstWhere(
              (e) => e.status == 'upcoming',
            );
          } catch (_) {
            _currentElection = list.isNotEmpty ? list.first : null;
          }
        }
      }
      notifyListeners();
    });

    // Subscribe to votes collection for real‑time analytics.
    _votesSub = _firestore.votesStream().listen((list) {
      _voteCounts.clear();
      for (var v in list) {
        _voteCounts.update(v.candidateId, (c) => c + 1, ifAbsent: () => 1);
      }
      notifyListeners();
    });
  }

  // ===================== Authentication =====================
  Future<void> login(String voterId, String password) async {
    await _authService.login(voterId: voterId, password: password);
  }

  Future<void> register(
    String email,
    String password,
    String fullName, {
    String voterId = '',
    String mobile = '',
  }) async {
    await _authService.register(
      email: email,
      password: password,
      fullName: fullName,
      voterId: voterId,
      mobile: mobile,
    );
  }

  Future<void> logout() async {
    await _authService.logout();
  }

  Future<void> sendPasswordReset(String email) async {
    await _authService.sendPasswordResetEmail(email: email);
  }

  Future<void> sendEmailVerification() async {
    await _authService.sendEmailVerification();
  }

  Future<void> reloadUser() async {
    await _authService.reloadUser();
    notifyListeners();
  }

  bool get isEmailVerified => _authService.isEmailVerified;

  // ===================== Voting =====================
  Future<void> castVote(String candidateId) async {
    if (hasVoted || _user == null) return;
    
    // Build payload and encrypt.
    final payload = '{"voterId":"${_user!.voterId}","candidateId":"$candidateId"}';
    final encrypted = await _encryption.encryptData(payload);
    
    final voteId = _authService.isFirebaseAvailable 
        ? FirebaseFirestore.instance.collection('votes').doc().id
        : 'vote_${DateTime.now().millisecondsSinceEpoch}';
        
    final vote = Vote(
      id: voteId,
      voterId: _encryption.sha256Hash(_user!.voterId),
      candidateId: candidateId,
      timestamp: DateTime.now(),
      encryptedPayload: encrypted,
    );
    
    await _firestore.addVote(vote);
    
    // Mark user as having voted.
    final updatedUser = AppUser(
      uid: _user!.uid,
      voterId: _user!.voterId,
      fullName: _user!.fullName,
      email: _user!.email,
      mobile: _user!.mobile,
      role: _user!.role,
      hasVoted: true,
    );
    await _firestore.setUser(updatedUser);
    
    // Audit log.
    await _firestore.addAuditLog('vote_submission', {
      'voterId': _user!.voterId,
      'candidateId': candidateId,
      'hash': vote.voterId,
    });
  }

  // ===================== Administrative Controls =====================
  Future<void> addCandidate(Candidate candidate) async {
    await _firestore.addCandidate(candidate);
    notifyListeners();
  }

  Future<void> updateCandidate(Candidate candidate) async {
    await _firestore.updateCandidate(candidate);
    notifyListeners();
  }

  Future<void> deleteCandidate(String candidateId) async {
    await _firestore.deleteCandidate(candidateId);
    notifyListeners();
  }

  Future<void> addElection(Election election) async {
    await _firestore.addElection(election);
    notifyListeners();
  }

  Future<void> updateElection(Election election) async {
    await _firestore.updateElection(election);
    notifyListeners();
  }

  Future<void> deleteElection(String electionId) async {
    await _firestore.deleteElection(electionId);
    notifyListeners();
  }

  // ===================== Analytics =====================
  void refreshAnalytics() {
    notifyListeners();
  }

  // ===================== Theme Management =====================
  ThemeMode _themeMode = ThemeMode.system;
  ThemeMode get themeMode => _themeMode;

  void toggleTheme() {
    _themeMode = _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
  }
}
