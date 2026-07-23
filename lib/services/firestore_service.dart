import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:secure_voting_system/models/app_user.dart';
import 'package:secure_voting_system/models/candidate.dart';
import 'package:secure_voting_system/models/election.dart';
import 'package:secure_voting_system/models/vote.dart';
import 'package:secure_voting_system/models/notification.dart';
import 'package:secure_voting_system/services/mock_database.dart';

class FirestoreService {
  FirestoreService._();
  static final FirestoreService instance = FirestoreService._();

  bool get isFirebaseAvailable => Firebase.apps.isNotEmpty;

  FirebaseFirestore get _db => FirebaseFirestore.instance;

  // ---------- Users ----------
  Future<void> setUser(AppUser user) async {
    if (isFirebaseAvailable) {
      await _db.collection('users').doc(user.uid).set(user.toMap());
    } else {
      await MockDatabase.instance.setUser(user);
    }
  }

  Future<AppUser?> getUser(String uid) async {
    if (isFirebaseAvailable) {
      final doc = await _db.collection('users').doc(uid).get();
      if (!doc.exists) return null;
      return AppUser.fromMap(uid, doc.data()!);
    } else {
      return await MockDatabase.instance.getUser(uid);
    }
  }

  Stream<AppUser?> userStream(String uid) {
    if (isFirebaseAvailable) {
      return _db.collection('users').doc(uid).snapshots().map((snap) {
        if (!snap.exists) return null;
        return AppUser.fromMap(uid, snap.data()!);
      });
    } else {
      return MockDatabase.instance.getUserStream(uid);
    }
  }

  // ---------- All Users (Voters) ----------
  Stream<List<AppUser>> allUsersStream() {
    if (isFirebaseAvailable) {
      return _db.collection('users').snapshots().map((qs) =>
          qs.docs.map((doc) => AppUser.fromMap(doc.id, doc.data())).toList());
    } else {
      return Stream.value(MockDatabase.instance.allVotersList);
    }
  }

  // ---------- Candidates ----------
  Stream<List<Candidate>> candidatesStream() {
    if (isFirebaseAvailable) {
      return _db.collection('candidates').snapshots().map((qs) =>
          qs.docs.map((doc) => Candidate.fromJson(doc.data(), doc.id)).toList());
    } else {
      return MockDatabase.instance.getCandidatesStream();
    }
  }

  Future<void> addCandidate(Candidate candidate) async {
    if (isFirebaseAvailable) {
      await _db.collection('candidates').doc(candidate.id).set(candidate.toJson());
    } else {
      await MockDatabase.instance.addCandidate(candidate);
    }
  }

  Future<void> updateCandidate(Candidate candidate) async {
    if (isFirebaseAvailable) {
      await _db.collection('candidates').doc(candidate.id).update(candidate.toJson());
    } else {
      await MockDatabase.instance.updateCandidate(candidate);
    }
  }

  Future<void> deleteCandidate(String candidateId) async {
    if (isFirebaseAvailable) {
      await _db.collection('candidates').doc(candidateId).delete();
    } else {
      await MockDatabase.instance.deleteCandidate(candidateId);
    }
  }

  // ---------- Elections ----------
  Stream<List<Election>> electionsStream() {
    if (isFirebaseAvailable) {
      return _db.collection('elections').snapshots().map((qs) =>
          qs.docs.map((doc) => Election.fromDocument(doc)).toList());
    } else {
      return MockDatabase.instance.getElectionsStream();
    }
  }

  Future<void> addElection(Election election) async {
    if (isFirebaseAvailable) {
      await _db.collection('elections').doc(election.id).set(election.toMap());
    } else {
      await MockDatabase.instance.addElection(election);
    }
  }

  Future<void> updateElection(Election election) async {
    if (isFirebaseAvailable) {
      await _db.collection('elections').doc(election.id).update(election.toMap());
    } else {
      await MockDatabase.instance.updateElection(election);
    }
  }

  Future<void> deleteElection(String electionId) async {
    if (isFirebaseAvailable) {
      await _db.collection('elections').doc(electionId).delete();
    } else {
      await MockDatabase.instance.deleteElection(electionId);
    }
  }

  // ---------- Votes ----------
  Stream<List<Vote>> votesStream() {
    if (isFirebaseAvailable) {
      return _db.collection('votes').snapshots().map((qs) => qs.docs
          .map((doc) => Vote.fromMap(doc.data(), doc.id))
          .toList());
    } else {
      return MockDatabase.instance.getVotesStream();
    }
  }

  Future<void> addVote(Vote vote) async {
    if (isFirebaseAvailable) {
      await _db.collection('votes').doc(vote.id).set(vote.toMap());
    } else {
      await MockDatabase.instance.addVote(vote);
    }
  }

  // ---------- Audit Logs ----------
  Future<void> addAuditLog(String type, Map<String, dynamic> details) async {
    if (isFirebaseAvailable) {
      await _db.collection('audit_logs').add({
        'type': type,
        'details': details,
        'timestamp': FieldValue.serverTimestamp(),
      });
    } else {
      MockDatabase.instance.addAuditLog(type, details);
    }
  }

  // ---------- Notifications ----------
  Stream<List<AppNotification>> notificationsStream() {
    if (isFirebaseAvailable) {
      return _db.collection('notifications')
          .orderBy('timestamp', descending: true)
          .snapshots()
          .map((qs) => qs.docs
              .map((doc) => AppNotification.fromMap(doc.data(), doc.id))
              .toList());
    } else {
      return MockDatabase.instance.getNotificationsStream();
    }
  }

  Future<void> addNotification(AppNotification notification) async {
    if (isFirebaseAvailable) {
      await _db.collection('notifications').doc(notification.id).set(notification.toMap());
    } else {
      await MockDatabase.instance.sendNotification(notification);
    }
  }
}
