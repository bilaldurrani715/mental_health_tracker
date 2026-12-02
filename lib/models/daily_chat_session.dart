import 'package:cloud_firestore/cloud_firestore.dart';

class DailyChatSession {
  final String date; // YYYY-MM-DD
  final String? summary;
  final String? lastMessage;
  final DateTime lastUpdated;

  DailyChatSession({
    required this.date,
    this.summary,
    this.lastMessage,
    required this.lastUpdated,
  });

  Map<String, dynamic> toMap() {
    return {
      'date': date,
      'summary': summary,
      'lastMessage': lastMessage,
      'lastUpdated': Timestamp.fromDate(lastUpdated),
    };
  }

  factory DailyChatSession.fromMap(Map<String, dynamic> map) {
    return DailyChatSession(
      date: map['date'] ?? '',
      summary: map['summary'],
      lastMessage: map['lastMessage'],
      lastUpdated: (map['lastUpdated'] as Timestamp).toDate(),
    );
  }
}
