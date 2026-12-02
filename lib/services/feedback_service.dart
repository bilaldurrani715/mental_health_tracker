import 'package:cloud_firestore/cloud_firestore.dart';

class UserFeedback {
  final String? id;
  final String userId;
  final double rating;
  final String comment;
  final DateTime timestamp;

  UserFeedback({
    this.id,
    required this.userId,
    required this.rating,
    required this.comment,
    required this.timestamp,
  });

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'rating': rating,
      'comment': comment,
      'timestamp': Timestamp.fromDate(timestamp),
    };
  }
}

class FeedbackService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> submitFeedback(UserFeedback feedback) async {
    await _firestore.collection('feedback').add(feedback.toMap());
  }
}
