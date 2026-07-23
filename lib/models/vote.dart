import 'package:cloud_firestore/cloud_firestore.dart';

class Vote {
  final String id;
  final String voterId; // hashed voterId for privacy
  final String candidateId;
  final DateTime timestamp;
  final String encryptedPayload; // AES‑256 encrypted JSON string

  const Vote({
    required this.id,
    required this.voterId,
    required this.candidateId,
    required this.timestamp,
    required this.encryptedPayload,
  });

  factory Vote.fromMap(Map<String, dynamic> map, String docId) {
    return Vote(
      id: docId,
      voterId: map['voterId'] ?? '',
      candidateId: map['candidateId'] ?? '',
      timestamp: (map['timestamp'] as Timestamp).toDate(),
      encryptedPayload: map['encryptedPayload'] ?? '',
    );
  }

  Map<String, dynamic> toMap() => {
        'voterId': voterId,
        'candidateId': candidateId,
        'timestamp': Timestamp.fromDate(timestamp),
        'encryptedPayload': encryptedPayload,
      };
}
