import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../models/log_entry.dart';

class TrackingService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  // collection reference
  CollectionReference get _logsCollection => _firestore.collection('logs');

  // Add a new log entry to Firestore
  Future<void> addLog(LogEntry entry) async {
    try {
      await _logsCollection.add(entry.toMap());
    } catch (e) {
      debugPrint('Error adding log to Firestore: $e');
      rethrow;
    }
  }

  // Get logs for the current user using current real-time stream
  Stream<List<LogEntry>> getLogs(String userId) {
    return _logsCollection
        .where('userId', isEqualTo: userId)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return LogEntry.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }).toList();
    });
  }

  // Update an existing log in Firestore
  Future<void> updateLog(LogEntry entry) async {
    if (entry.id == null) return;
    try {
      await _logsCollection.doc(entry.id).update(entry.toMap());
    } catch (e) {
      debugPrint('Error updating log in Firestore: $e');
      rethrow;
    }
  }

  // Delete a log entry
  Future<void> deleteLog(String logId) async {
    try {
      await _logsCollection.doc(logId).delete();
    } catch (e) {
      debugPrint('Error deleting log from Firestore: $e');
      rethrow;
    }
  }
}
