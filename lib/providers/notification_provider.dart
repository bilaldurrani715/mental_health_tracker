import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/notification_service.dart';
import '../l10n/app_localizations.dart';
import 'package:flutter/material.dart';

final notificationProvider = StateNotifierProvider<NotificationNotifier, bool>((ref) {
  return NotificationNotifier();
});

class NotificationNotifier extends StateNotifier<bool> {
  NotificationNotifier() : super(false) {
    _loadState();
  }

  static const String _key = 'daily_reminder_enabled';
  final _service = NotificationService();

  Future<void> _loadState() async {
    final prefs = await SharedPreferences.getInstance();
    state = prefs.getBool(_key) ?? false;
  }

  Future<void> toggleReminder(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    final newState = !state;
    
    if (newState) {
      // Request permissions
      final granted = await _service.requestPermissions();
      if (!granted) {
        return;
      }
      
      
      if (!context.mounted) return;
      
      // Schedule (using localized strings)
      final l10n = AppLocalizations.of(context)!;
      await _service.scheduleDailyReminder(
        id: 0,
        title: l10n.dailyReminderTitle,
        body: l10n.dailyReminderMessage,
        hour: 20, // 8:00 PM
        minute: 0,
      );
    } else {
      await _service.cancelAll();
    }

    await prefs.setBool(_key, newState);
    state = newState;
  }

  // Helper to re-schedule if language changes
  Future<void> refreshSchedule(BuildContext context) async {
    if (state && context.mounted) {
      final l10n = AppLocalizations.of(context)!;
      await _service.scheduleDailyReminder(
        id: 0,
        title: l10n.dailyReminderTitle,
        body: l10n.dailyReminderMessage,
        hour: 20,
        minute: 0,
      );
    }
  }
}
