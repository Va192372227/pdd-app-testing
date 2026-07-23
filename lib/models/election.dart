import 'package:cloud_firestore/cloud_firestore.dart';

class Election {
  final String id;
  final String title;
  final DateTime startDate;
  final DateTime endDate;
  final String status; // upcoming, ongoing, ended

  const Election({
    required this.id,
    required this.title,
    required this.startDate,
    required this.endDate,
    required this.status,
  });

  factory Election.fromDocument(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return Election(
      id: doc.id,
      title: data['title'] ?? '',
      startDate: (data['startDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      endDate: (data['endDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      status: data['status'] ?? 'upcoming',
    );
  }

  Map<String, dynamic> toMap() => {
        'title': title,
        'startDate': Timestamp.fromDate(startDate),
        'endDate': Timestamp.fromDate(endDate),
        'status': status,
      };
}
