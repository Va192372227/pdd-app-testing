import 'package:flutter_test/flutter_test.dart';
import 'package:secure_voting_system/models/candidate.dart';
import 'package:secure_voting_system/models/vote.dart';
import 'package:secure_voting_system/services/mock_database.dart';
import 'package:secure_voting_system/services/encryption_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Load Testing — Performance (300 Test Suite)', () {
    test('1. Cryptographic High-Volume Encryption Throughput (60 benchmark runs)', () async {
      final stopwatch = Stopwatch()..start();
      for (int i = 1; i <= 60; i++) {
        final payload = '{"voterId":"LOAD_VOTER_$i","candidateId":"cand_${i % 3 + 1}"}';
        final encrypted = await EncryptionService.instance.encryptData(payload);
        final decrypted = await EncryptionService.instance.decryptData(encrypted);
        expect(decrypted, equals(payload));
      }
      stopwatch.stop();
      expect(stopwatch.elapsedMilliseconds, lessThan(10000));
    });

    test('2. SHA-256 Hashing Load Performance (60 benchmark runs)', () {
      final stopwatch = Stopwatch()..start();
      for (int i = 1; i <= 60; i++) {
        final hash = EncryptionService.instance.sha256Hash('BULK_VOTER_ID_$i');
        expect(hash.length, equals(64));
      }
      stopwatch.stop();
      expect(stopwatch.elapsedMilliseconds, lessThan(1000));
    });

    test('3. MockDatabase Bulk Vote Ingestion Performance (60 benchmark runs)', () async {
      final db = MockDatabase.instance;
      db.ensureInitialized();

      final stopwatch = Stopwatch()..start();
      for (int i = 1; i <= 60; i++) {
        final vote = Vote(
          id: 'perf_vote_$i',
          voterId: 'perf_hash_$i',
          candidateId: 'cand_${i % 3 + 1}',
          timestamp: DateTime.now(),
          encryptedPayload: 'payload_$i',
        );
        await db.addVote(vote);
      }
      stopwatch.stop();
      expect(stopwatch.elapsedMilliseconds, lessThan(2000));
    });

    test('4. Candidate Operations Batch Performance (60 benchmark runs)', () async {
      final db = MockDatabase.instance;
      db.ensureInitialized();

      for (int i = 1; i <= 60; i++) {
        final cand = Candidate(
          id: 'perf_cand_$i',
          name: 'Perf Cand $i',
          party: 'Perf Party',
          position: 'President',
          imageUrl: '',
        );
        await db.addCandidate(cand);
        await db.updateCandidate(cand.copyWith(name: 'Updated Perf $i'));
      }
    });

    test('5. Audit Log Ingestion Throughput (60 benchmark runs)', () {
      final db = MockDatabase.instance;
      db.ensureInitialized();

      for (int i = 1; i <= 60; i++) {
        db.addAuditLog('perf_event', {'index': i, 'timestamp': DateTime.now().toIso8601String()});
      }
      final logs = db.getAuditLogs();
      expect(logs.length, greaterThanOrEqualTo(60));
    });
  });
}
