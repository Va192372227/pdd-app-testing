import 'dart:async';
import 'package:secure_voting_system/models/app_user.dart';
import 'package:secure_voting_system/models/candidate.dart';
import 'package:secure_voting_system/models/election.dart';
import 'package:secure_voting_system/models/vote.dart';
import 'package:secure_voting_system/models/notification.dart';

class MockDatabase {
  MockDatabase._();
  static final MockDatabase instance = MockDatabase._();

  // In-memory data collections
  final Map<String, AppUser> _users = {};
  List<AppUser> get allVotersList => _users.values.toList();
  final Map<String, String> _userCredentials = {}; // email -> password map
  final Map<String, String> _emailToUid = {};      // email -> uid map
  final List<Candidate> _candidates = [];
  final List<Election> _elections = [];
  final List<Vote> _votes = [];
  final List<Map<String, dynamic>> _auditLogs = [];
  final List<AppNotification> _notifications = [];

  // StreamControllers to simulate real-time updates
  final Map<String, StreamController<AppUser?>> _userStreamControllers = {};
  final StreamController<List<Candidate>> _candidatesController = StreamController<List<Candidate>>.broadcast();
  final StreamController<List<Election>> _electionsController = StreamController<List<Election>>.broadcast();
  final StreamController<List<Vote>> _votesController = StreamController<List<Vote>>.broadcast();
  final StreamController<List<AppNotification>> _notificationsController = StreamController<List<AppNotification>>.broadcast();

  bool _initialized = false;

  void ensureInitialized() {
    if (_initialized) return;
    _initialized = true;

    // 1. Seed Mock Accounts with Full Role Spectrum
    _seedUser(
      uid: 'admin_uid',
      email: 'admin@voting.com',
      password: 'password123',
      fullName: 'Chief Election Admin',
      voterId: 'ADMIN100',
      mobile: '+1 (555) 019-9283',
      role: 'super_admin',
    );

    _seedUser(
      uid: 'officer_uid',
      email: 'officer@voting.com',
      password: 'password123',
      fullName: 'Election Returning Officer',
      voterId: 'OFFICER100',
      mobile: '+1 (555) 019-8800',
      role: 'election_officer',
    );

    _seedUser(
      uid: 'candidate_uid',
      email: 'candidate@voting.com',
      password: 'password123',
      fullName: 'Rahul Kumar (Candidate)',
      voterId: 'CANDIDATE100',
      mobile: '+1 (555) 019-7700',
      role: 'candidate',
    );

    _seedUser(
      uid: 'voter_uid',
      email: 'voter@voting.com',
      password: 'password123',
      fullName: 'Priya Sharma',
      voterId: 'VOTER777',
      mobile: '+91 98765 43210',
      role: 'voter',
    );

    // 2. Seed Candidates
    _candidates.addAll([
      const Candidate(
        id: 'cand_1',
        name: 'Rahul Kumar',
        party: 'Progressive Alliance (PA)',
        position: 'President',
        imageUrl: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=150&h=150&fit=crop',
      ),
      const Candidate(
        id: 'cand_2',
        name: 'Jane Doe',
        party: 'Green Future Party (GFP)',
        position: 'President',
        imageUrl: 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=150&h=150&fit=crop',
      ),
      const Candidate(
        id: 'cand_3',
        name: 'Amit Patel',
        party: 'Liberty & Liberty (L&L)',
        position: 'President',
        imageUrl: 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=150&h=150&fit=crop',
      ),
    ]);

    // 3. Seed Elections
    _elections.addAll([
      Election(
        id: 'elec_2026',
        title: 'National Presidential Election 2026',
        startDate: DateTime.now().subtract(const Duration(days: 1)),
        endDate: DateTime.now().add(const Duration(days: 4)),
        status: 'ongoing',
      ),
      Election(
        id: 'elec_local',
        title: 'Municipal Council Elections',
        startDate: DateTime.now().add(const Duration(days: 10)),
        endDate: DateTime.now().add(const Duration(days: 12)),
        status: 'upcoming',
      ),
    ]);

    // 4. Seed Initial Mock Votes
    _votes.addAll([
      Vote(
        id: 'v_seed_1',
        voterId: 'hashed_seed_voter_1',
        candidateId: 'cand_1',
        timestamp: DateTime.now().subtract(const Duration(hours: 5)),
        encryptedPayload: 'encrypted_payload_seed_1',
      ),
      Vote(
        id: 'v_seed_2',
        voterId: 'hashed_seed_voter_2',
        candidateId: 'cand_1',
        timestamp: DateTime.now().subtract(const Duration(hours: 4)),
        encryptedPayload: 'encrypted_payload_seed_2',
      ),
      Vote(
        id: 'v_seed_3',
        voterId: 'hashed_seed_voter_3',
        candidateId: 'cand_2',
        timestamp: DateTime.now().subtract(const Duration(hours: 3)),
        encryptedPayload: 'encrypted_payload_seed_3',
      ),
      Vote(
        id: 'v_seed_4',
        voterId: 'hashed_seed_voter_4',
        candidateId: 'cand_3',
        timestamp: DateTime.now().subtract(const Duration(hours: 2)),
        encryptedPayload: 'encrypted_payload_seed_4',
      ),
    ]);

    // 5. Seed Initial Audit Logs
    _auditLogs.addAll([
      {
        'type': 'system_init',
        'details': {'status': 'Mock Database initialized successfully'},
        'timestamp': DateTime.now().subtract(const Duration(hours: 6)),
      },
      {
        'type': 'candidate_registration',
        'details': {'candidateId': 'cand_1', 'name': 'Rahul Kumar'},
        'timestamp': DateTime.now().subtract(const Duration(hours: 6)),
      },
      {
        'type': 'candidate_registration',
        'details': {'candidateId': 'cand_2', 'name': 'Jane Doe'},
        'timestamp': DateTime.now().subtract(const Duration(hours: 5)),
      },
    ]);

    // 6. Seed Notifications
    _notifications.addAll([
      AppNotification(
        id: 'notif_1',
        title: 'Election Active',
        message: 'National Presidential Election 2026 is currently open for voting.',
        type: 'election',
        timestamp: DateTime.now().subtract(const Duration(hours: 2)),
      ),
      AppNotification(
        id: 'notif_2',
        title: 'Security Alert',
        message: 'Cryptographic ledger integrity verified. All votes encrypted via AES-256.',
        type: 'security',
        timestamp: DateTime.now().subtract(const Duration(hours: 1)),
      ),
    ]);
  }

  void _seedUser({
    required String uid,
    required String email,
    required String password,
    required String fullName,
    required String voterId,
    required String mobile,
    required String role,
  }) {
    final user = AppUser(
      uid: uid,
      email: email,
      fullName: fullName,
      voterId: voterId,
      mobile: mobile,
      role: role,
      hasVoted: false,
    );
    _users[uid] = user;
    _userCredentials[email.toLowerCase()] = password;
    _emailToUid[email.toLowerCase()] = uid;
  }

  // ---------- STREAMS ----------
  Stream<AppUser?> getUserStream(String uid) {
    ensureInitialized();
    final controller = _userStreamControllers.putIfAbsent(uid, () {
      final sc = StreamController<AppUser?>.broadcast();
      scheduleMicrotask(() => sc.add(_users[uid]));
      return sc;
    });
    return controller.stream;
  }

  Stream<List<Candidate>> getCandidatesStream() {
    ensureInitialized();
    scheduleMicrotask(() => _candidatesController.add(List.from(_candidates)));
    return _candidatesController.stream;
  }

  Stream<List<Election>> getElectionsStream() {
    ensureInitialized();
    scheduleMicrotask(() => _electionsController.add(List.from(_elections)));
    return _electionsController.stream;
  }

  Stream<List<Vote>> getVotesStream() {
    ensureInitialized();
    scheduleMicrotask(() => _votesController.add(List.from(_votes)));
    return _votesController.stream;
  }

  Stream<List<AppNotification>> getNotificationsStream() {
    ensureInitialized();
    scheduleMicrotask(() => _notificationsController.add(List.from(_notifications)));
    return _notificationsController.stream;
  }

  // ---------- AUDIT LOGS ----------
  List<Map<String, dynamic>> getAuditLogs() {
    return List.from(_auditLogs);
  }

  // ---------- AUTHENTICATION MOCK ----------
  Future<AppUser?> signInMock(String voterId, String password) async {
    ensureInitialized();
    final cleanVoterId = voterId.trim().toUpperCase();
    for (final user in _users.values) {
      if (user.voterId.trim().toUpperCase() == cleanVoterId) {
        final lowerEmail = user.email.toLowerCase();
        if (_userCredentials[lowerEmail] == password) {
          return user;
        }
      }
    }
    throw Exception('Invalid Voter ID or password');
  }

  Future<AppUser?> registerMock({
    required String email,
    required String password,
    required String fullName,
    required String voterId,
    required String mobile,
    String role = 'voter',
  }) async {
    ensureInitialized();
    final lowerEmail = email.trim().toLowerCase();
    if (_emailToUid.containsKey(lowerEmail)) {
      throw Exception('Email already registered');
    }
    final uid = 'mock_uid_${DateTime.now().millisecondsSinceEpoch}';
    _seedUser(
      uid: uid,
      email: lowerEmail,
      password: password,
      fullName: fullName,
      voterId: voterId,
      mobile: mobile,
      role: role,
    );
    addAuditLog('voter_registration', {'voterId': voterId, 'email': lowerEmail, 'role': role});
    return _users[uid];
  }

  // ---------- WRITE / ACTION OPERATIONS ----------
  Future<void> setUser(AppUser user) async {
    ensureInitialized();
    _users[user.uid] = user;
    if (_userStreamControllers.containsKey(user.uid)) {
      _userStreamControllers[user.uid]!.add(user);
    }
  }

  Future<AppUser?> getUser(String uid) async {
    ensureInitialized();
    return _users[uid];
  }

  Future<void> updateUserRole(String uid, String newRole) async {
    ensureInitialized();
    if (_users.containsKey(uid)) {
      final user = _users[uid]!;
      _users[uid] = user.copyWith(role: newRole);
      if (_userStreamControllers.containsKey(uid)) {
        _userStreamControllers[uid]!.add(_users[uid]);
      }
      addAuditLog('user_role_update', {'uid': uid, 'newRole': newRole});
    }
  }

  Future<void> addCandidate(Candidate c) async {
    ensureInitialized();
    _candidates.add(c);
    _candidatesController.add(List.from(_candidates));
    addAuditLog('candidate_added', {'candidateId': c.id, 'name': c.name});
  }

  Future<void> updateCandidate(Candidate c) async {
    ensureInitialized();
    final index = _candidates.indexWhere((cand) => cand.id == c.id);
    if (index != -1) {
      _candidates[index] = c;
      _candidatesController.add(List.from(_candidates));
      addAuditLog('candidate_updated', {'candidateId': c.id, 'name': c.name});
    }
  }

  Future<void> deleteCandidate(String id) async {
    ensureInitialized();
    _candidates.removeWhere((c) => c.id == id);
    _candidatesController.add(List.from(_candidates));
    addAuditLog('candidate_deleted', {'candidateId': id});
  }

  Future<void> addElection(Election e) async {
    ensureInitialized();
    _elections.add(e);
    _electionsController.add(List.from(_elections));
    addAuditLog('election_added', {'electionId': e.id, 'title': e.title});
  }

  Future<void> updateElection(Election e) async {
    ensureInitialized();
    final index = _elections.indexWhere((elec) => elec.id == e.id);
    if (index != -1) {
      _elections[index] = e;
      _electionsController.add(List.from(_elections));
      addAuditLog('election_updated', {'electionId': e.id, 'title': e.title});
    }
  }

  Future<void> deleteElection(String id) async {
    ensureInitialized();
    _elections.removeWhere((e) => e.id == id);
    _electionsController.add(List.from(_elections));
    addAuditLog('election_deleted', {'electionId': id});
  }

  Future<void> addVote(Vote v) async {
    ensureInitialized();
    _votes.add(v);
    _votesController.add(List.from(_votes));
  }

  Future<void> sendNotification(AppNotification notif) async {
    ensureInitialized();
    _notifications.insert(0, notif);
    _notificationsController.add(List.from(_notifications));
  }

  void addAuditLog(String type, Map<String, dynamic> details) {
    ensureInitialized();
    _auditLogs.add({
      'type': type,
      'details': details,
      'timestamp': DateTime.now(),
    });
  }
}
