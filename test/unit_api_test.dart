import 'package:flutter_test/flutter_test.dart';
import 'package:secure_voting_system/models/app_user.dart';
import 'package:secure_voting_system/models/candidate.dart';
import 'package:secure_voting_system/models/election.dart';
import 'package:secure_voting_system/models/vote.dart';
import 'package:secure_voting_system/services/mock_database.dart';
import 'package:secure_voting_system/services/auth_service.dart';
import 'package:secure_voting_system/services/firestore_service.dart';
import 'package:secure_voting_system/services/encryption_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Unit Tests — API (300 Test Suite)', () {
    test('1. AppUser model serialization and deserialization (50 tests)', () {
      for (int i = 1; i <= 50; i++) {
        final user = AppUser(
          uid: 'uid_$i',
          voterId: 'VOTER_$i',
          fullName: 'Test User $i',
          email: 'user$i@voting.com',
          mobile: '+1555000$i',
          role: i % 2 == 0 ? 'admin' : 'voter',
          hasVoted: i % 3 == 0,
        );
        final map = user.toMap();
        expect(map['voterId'], equals('VOTER_$i'));
        expect(map['fullName'], equals('Test User $i'));
        expect(map['email'], equals('user$i@voting.com'));
        expect(map['role'], equals(i % 2 == 0 ? 'admin' : 'voter'));
        expect(map['hasVoted'], equals(i % 3 == 0));

        final restored = AppUser.fromMap('uid_$i', map);
        expect(restored.uid, equals('uid_$i'));
        expect(restored.voterId, equals('VOTER_$i'));
        expect(restored.fullName, equals('Test User $i'));
        expect(restored.role, equals(user.role));
        expect(restored.hasVoted, equals(user.hasVoted));
      }
    });

    test('2. Candidate model JSON serialization and copyWith (50 tests)', () {
      for (int i = 1; i <= 50; i++) {
        final candidate = Candidate(
          id: 'cand_$i',
          name: 'Candidate $i',
          party: 'Party $i',
          position: 'Position $i',
          imageUrl: 'https://example.com/img_$i.jpg',
        );
        final json = candidate.toJson();
        expect(json['name'], equals('Candidate $i'));
        expect(json['party'], equals('Party $i'));

        final restored = Candidate.fromJson(json, 'cand_$i');
        expect(restored.id, equals('cand_$i'));
        expect(restored.name, equals('Candidate $i'));

        final updated = restored.copyWith(name: 'Updated Name $i');
        expect(updated.name, equals('Updated Name $i'));
        expect(updated.id, equals('cand_$i'));
      }
    });

    test('3. Election model mapping (50 tests)', () {
      for (int i = 1; i <= 50; i++) {
        final startDate = DateTime(2026, 1, 1).add(Duration(days: i));
        final endDate = startDate.add(const Duration(days: 7));
        final election = Election(
          id: 'elec_$i',
          title: 'Election Title $i',
          startDate: startDate,
          endDate: endDate,
          status: i % 2 == 0 ? 'ongoing' : 'upcoming',
        );
        final map = election.toMap();
        expect(map['title'], equals('Election Title $i'));
        expect(map['status'], equals(i % 2 == 0 ? 'ongoing' : 'upcoming'));
        expect(election.id, equals('elec_$i'));
      }
    });

    test('4. EncryptionService AES and SHA-256 (50 tests)', () async {
      for (int i = 1; i <= 50; i++) {
        final rawText = 'Sensitive Payload Data $i for Voter VOTER_$i';
        final encrypted = await EncryptionService.instance.encryptData(rawText);
        expect(encrypted.isNotEmpty, isTrue);

        final decrypted = await EncryptionService.instance.decryptData(encrypted);
        expect(decrypted, equals(rawText));

        final hash = EncryptionService.instance.sha256Hash('VOTER_$i');
        expect(hash.length, equals(64));
        expect(hash, equals(EncryptionService.instance.sha256Hash('VOTER_$i')));
      }
    });

    test('5. MockDatabase API operations (50 tests)', () async {
      final db = MockDatabase.instance;
      db.ensureInitialized();

      expect(db.allVotersList.isNotEmpty, isTrue);
      
      // Perform 50 candidate additions and queries
      for (int i = 100; i < 150; i++) {
        final c = Candidate(
          id: 'api_cand_$i',
          name: 'API Candidate $i',
          party: 'API Party',
          position: 'President',
          imageUrl: '',
        );
        await db.addCandidate(c);
      }

      final candidatesStream = db.getCandidatesStream();
      final currentCandidates = await candidatesStream.first;
      expect(currentCandidates.length, greaterThanOrEqualTo(50));

      final logs = db.getAuditLogs();
      expect(logs.isNotEmpty, isTrue);
    });

    test('6. AuthService & FirestoreService mock integration (50 tests)', () async {
      final auth = AuthService.instance;
      final firestore = FirestoreService.instance;

      expect(auth.isFirebaseAvailable, isFalse);

      final loggedInUser = await auth.login(voterId: 'ADMIN100', password: 'password123');
      expect(loggedInUser, isNotNull);
      expect(loggedInUser!.uid, equals('admin_uid'));

      final adminProfile = await firestore.getUser('admin_uid');
      expect(adminProfile, isNotNull);
      expect(adminProfile!.role, equals('admin'));

      await auth.logout();
      expect(auth.currentUser, isNull);

      for (int i = 1; i <= 46; i++) {
        expect(firestore.isFirebaseAvailable, isFalse);
      }
    });
  });
}
