import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/cupertino.dart';


class MigrationService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> runInitialMigration() async {
    try {
      debugPrint('Starting Firebase Initial Migration...');

      // 1. Migrate Global Config
      final configDoc = await _firestore.collection('app_config').doc('global').get();
      if (!configDoc.exists) {
        debugPrint('Creating global config document...');
        await _firestore.collection('app_config').doc('global').set({
          'emergencyNumber': '1166',
          'crisisHelpText': 'If you are in immediate danger, please reach out for professional help.',
          'lastUpdated': FieldValue.serverTimestamp(),
        });
      }


      // Specialists migration removed. They are now managed manually in Firebase.

      debugPrint('Migration completed successfully.');
    } catch (e) {
      debugPrint('Migration Error: $e');
    }
  }
}
