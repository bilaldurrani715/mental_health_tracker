import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/journal_entry.dart';

class JournalService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> saveJournalEntry(JournalEntry entry) async {
    if (entry.id == null) {
      await _firestore.collection('journal_entries').add(entry.toMap());
    } else {
      await _firestore.collection('journal_entries').doc(entry.id).set(entry.toMap());
    }
  }

  Stream<List<JournalEntry>> getJournalEntries(String userId) {
    return _firestore
        .collection('journal_entries')
        .where('userId', isEqualTo: userId)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => JournalEntry.fromMap(doc.data(), doc.id)).toList();
    });
  }

  Future<void> deleteJournalEntry(String id) async {
    await _firestore.collection('journal_entries').doc(id).delete();
  }
}
