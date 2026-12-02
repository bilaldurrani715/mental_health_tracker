import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/auth_provider.dart';
import '../providers/locale_provider.dart';
import '../providers/notification_provider.dart';
import '../l10n/app_localizations.dart';
import '../services/notification_service.dart';

class SettingsView extends ConsumerWidget {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {

    return Scaffold(
      backgroundColor: const Color(0xFFF9F9F9),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.chevron_left, color: Colors.black, size: 30),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          AppLocalizations.of(context)!.settings,
          style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24.0),
        children: [
          _buildSettingsSection(AppLocalizations.of(context)!.profile),
          _buildSettingsItem(AppLocalizations.of(context)!.editProfile, Icons.person_outline, () => Navigator.pushNamed(context, '/edit-profile')),
          _buildSettingsItem(AppLocalizations.of(context)!.changePassword, Icons.lock_outline, () async {
            final user = ref.read(authStateProvider).value;
            if (user?.email != null) {
              await ref.read(authActionProvider.notifier).resetPassword(user!.email!);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Password reset link sent to ${user.email}'),
                    backgroundColor: const Color(0xFF4DB2A2),
                  ),
                );
              }
            }
          }),
          _buildSettingsItem(AppLocalizations.of(context)!.notifications, Icons.notifications_none, () {
            Navigator.pushNamed(context, '/notifications');
          }),
          
          _buildSettingsSection(AppLocalizations.of(context)!.settings),
          _buildSettingsItem(AppLocalizations.of(context)!.language, Icons.language_outlined, () => _showLanguageDialog(context, ref)),
          _buildSwitchSettingsItem(
            AppLocalizations.of(context)!.dailyReminders, 
            Icons.notifications_active_outlined, 
            ref.watch(notificationProvider), 
            (val) => ref.read(notificationProvider.notifier).toggleReminder(context)
          ),
          
          const SizedBox(height: 16),
          Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              leading: const Icon(Icons.build_circle_outlined, color: Colors.grey),
              title: const Text('Diagnostics & Tools', style: TextStyle(fontSize: 14, color: Colors.grey, fontWeight: FontWeight.w600)),
              children: [
                _buildSettingsItem(
                  'Test Notification', 
                  Icons.notification_important_outlined, 
                  () async {
                    await NotificationService().showImmediateNotification(
                      id: 999,
                      title: 'Test Notification 🔔',
                      body: 'The notification system is working perfectly!',
                    );
                  }
                ),
                _buildSettingsItem(
                  'Test Scheduled Reminder (5s)', 
                  Icons.timer_outlined, 
                  () async {
                    await NotificationService().scheduleTestNotification(
                      id: 888,
                      title: 'Scheduled Reminder ⏰',
                      body: 'The 5-second scheduled reminder is working!',
                    );
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Scheduled for 5 seconds from now...')),
                      );
                    }
                  }
                ),
                _buildSettingsItem(
                  'Fix Alarm Reliability', 
                  Icons.settings_suggest_outlined, 
                  () async {
                    await NotificationService().openAppSettings();
                    if (context.mounted) {
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('2 Steps to Fix Reminders'),
                          content: const Text(
                            '1. Tap "Alarms & Reminders" and turn it ON.\n\n'
                            '2. Tap "Battery" and select "Unrestricted" (or "No restriction").'
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('OK'),
                            ),
                          ],
                        ),
                      );
                    }
                  }
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 16),
          _buildSettingsSection(AppLocalizations.of(context)!.helpSupport),
          _buildSettingsItem(AppLocalizations.of(context)!.privacyPolicy, Icons.privacy_tip_outlined, () => Navigator.pushNamed(context, '/privacy')),
          _buildSettingsItem(AppLocalizations.of(context)!.termsOfService, Icons.description_outlined, () {}),
          _buildSettingsItem(AppLocalizations.of(context)!.feedbackTitle, Icons.rate_review_outlined, () => Navigator.pushNamed(context, '/feedback')),
          _buildSettingsItem('Specialist Directory', Icons.medical_services_outlined, () => Navigator.pushNamed(context, '/pro-consultation')),
          
          const SizedBox(height: 48),
          Center(
            child: TextButton(
              onPressed: () {
                ref.read(authActionProvider.notifier).signOut();
                Navigator.of(context, rootNavigator: true).pushNamedAndRemoveUntil('/login', (route) => false);
              },
              child: Text(
                AppLocalizations.of(context)!.logout,
                style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),
          ),
          const SizedBox(height: 10),
          const Center(
            child: Text(
              'Version 1.0.0',
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  void _showLanguageDialog(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Select Language',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            _buildLanguageOption(context, ref, 'English', const Locale('en')),
            _buildLanguageOption(context, ref, 'اردو (Urdu)', const Locale('ur')),
            _buildLanguageOption(context, ref, 'پښتو (Pashto)', const Locale('ps')),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildLanguageOption(BuildContext context, WidgetRef ref, String title, Locale locale) {
    final currentLocale = ref.watch(localeProvider);
    final isSelected = currentLocale.languageCode == locale.languageCode;

    return ListTile(
      onTap: () {
        ref.read(localeProvider.notifier).setLocale(locale);
        Navigator.pop(context);
      },
      title: Text(title),
      trailing: isSelected ? const Icon(Icons.check_circle, color: Color(0xFF4DB2A2)) : null,
    );
  }

  Widget _buildSettingsSection(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16, left: 4),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.bold, letterSpacing: 1.2),
      ),
    );
  }

  Widget _buildSettingsItem(String title, IconData icon, VoidCallback onTap) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: ListTile(
        onTap: onTap,
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: const Color(0xFFF0F7F6), borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, color: const Color(0xFF4DB2A2), size: 20),
        ),
        title: Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
        trailing: const Icon(Icons.chevron_right, size: 20, color: Colors.grey),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      ),
    );
  }

  Widget _buildSwitchSettingsItem(String title, IconData icon, bool value, ValueChanged<bool> onChanged) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: const Color(0xFFF0F7F6), borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, color: const Color(0xFF4DB2A2), size: 20),
        ),
        title: Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
        trailing: Switch(
          value: value,
          onChanged: onChanged,
          activeThumbColor: const Color(0xFF4DB2A2),
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      ),
    );
  }
}
