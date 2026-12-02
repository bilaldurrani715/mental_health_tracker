import 'package:cloud_firestore/cloud_firestore.dart';

class ChatMessage {
  final String? id;
  final String text;
  final bool isBot;
  final DateTime timestamp;
  final String userId;

  ChatMessage({
    this.id,
    required this.text,
    required this.isBot,
    required this.timestamp,
    required this.userId,
  });

  Map<String, dynamic> toMap() {
    return {
      'text': text,
      'isBot': isBot,
      'timestamp': Timestamp.fromDate(timestamp),
      'userId': userId,
    };
  }

  factory ChatMessage.fromMap(Map<String, dynamic> map, String documentId) {
    return ChatMessage(
      id: documentId,
      text: map['text'] ?? '',
      isBot: map['isBot'] ?? false,
      timestamp: (map['timestamp'] as Timestamp).toDate(),
      userId: map['userId'] ?? '',
    );
  }
}
