import 'package:cloud_firestore/cloud_firestore.dart';

class LogEntry {
  final String? id;
  final String userId;
  final DateTime timestamp;
  final String mood;
  final double sleepHours;
  final int stressLevel;
  final int energyLevel;
  final String notes;
  final List<String> tags;
  final List<String> stressCauses;

  final String type; // 'mood', 'stress', or 'sleep'

  LogEntry({
    this.id,
    required this.userId,
    required this.timestamp,
    required this.type,
    required this.mood,
    required this.sleepHours,
    required this.stressLevel,
    required this.energyLevel,
    required this.notes,
    this.tags = const [],
    this.stressCauses = const [],
  });

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'timestamp': Timestamp.fromDate(timestamp),
      'type': type,
      'mood': mood,
      'sleepHours': sleepHours,
      'stressLevel': stressLevel,
      'energyLevel': energyLevel,
      'notes': notes,
      'tags': tags,
      'stressCauses': stressCauses,
    };
  }

  factory LogEntry.fromMap(Map<String, dynamic> map, String documentId) {
    return LogEntry(
      id: documentId,
      userId: map['userId'] ?? '',
      timestamp: (map['timestamp'] as Timestamp).toDate(),
      type: map['type'] ?? 'mood', // Default to mood for legacy data
      mood: map['mood'] ?? '',
      sleepHours: (map['sleepHours'] ?? 0).toDouble(),
      stressLevel: (map['stressLevel'] ?? 0).toInt(),
      energyLevel: (map['energyLevel'] ?? 0).toInt(),
      notes: map['notes'] ?? '',
      tags: List<String>.from(map['tags'] ?? []),
      stressCauses: List<String>.from(map['stressCauses'] ?? []),
    );
  }
}
