import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/specialist.dart';

// Stream for Global Configuration (Emergency Numbers)
final configProvider = StreamProvider<Map<String, dynamic>>((ref) {
  return FirebaseFirestore.instance
      .collection('app_config')
      .doc('global')
      .snapshots()
      .map((snapshot) => snapshot.data() ?? {});
});

// Stream for Specialists List
final specialistsProvider = StreamProvider<List<Specialist>>((ref) {
  return FirebaseFirestore.instance
      .collection('specialists')
      .snapshots()
      .map((snapshot) {
        return snapshot.docs.map((doc) {
          return Specialist.fromMap(doc.id, doc.data());
        }).toList();
      });
});
