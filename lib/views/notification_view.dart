import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/notification_provider.dart';

class NotificationView extends ConsumerWidget {
  const NotificationView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const tealColor = Color(0xFF4DB2A2);
    final remindersEnabled = ref.watch(notificationProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF9F9F9),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.chevron_left, color: Colors.black, size: 30),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Notifications & Reminders',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24.0),
        children: [
          // Quick Reminder Settings Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: tealColor.withValues(alpha: 0.3)),
              boxShadow: [
                BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 10, offset: const Offset(0, 4)),
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: tealColor.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.alarm, color: tealColor, size: 22),
                ),
                const SizedBox(width: 16),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Daily Check-in Reminder',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Scheduled for 9:00 PM every evening',
                        style: TextStyle(color: Colors.grey, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: remindersEnabled,
                  activeThumbColor: tealColor,
                  onChanged: (val) => ref.read(notificationProvider.notifier).toggleReminder(context),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),

          _buildNotificationSection('Recent Activity'),
          _buildNotificationItem(
            title: 'Time for your daily check-in!',
            time: 'Tap to log today\'s mood & stress',
            icon: Icons.notifications_active,
            color: tealColor,
            onTap: () => Navigator.pushNamed(context, '/mood-log'),
          ),
          _buildNotificationItem(
            title: 'Log last night\'s sleep',
            time: 'Keep your consistency streak going',
            icon: Icons.bedtime,
            color: Colors.blue,
            onTap: () => Navigator.pushNamed(context, '/sleep-log'),
          ),
          const SizedBox(height: 24),
          _buildNotificationSection('Wellness Recommendations'),
          _buildNotificationItem(
            title: '4-7-8 Breathing Exercise',
            time: 'New guided relaxation session ready',
            icon: Icons.air,
            color: const Color(0xFF9B51E0),
            onTap: () => Navigator.pushNamed(context, '/track-details'),
          ),
          _buildNotificationItem(
            title: 'Weekly wellness trends are updated',
            time: 'View your progress and stress insights',
            icon: Icons.bar_chart,
            color: Colors.orange,
            onTap: () => Navigator.pushNamed(context, '/tracks-insights'),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationSection(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Text(
        title,
        style: const TextStyle(fontSize: 14, color: Colors.grey, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildNotificationItem({
    required String title,
    required String time,
    required IconData icon,
    required Color color,
    VoidCallback? onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: color.withValues(alpha: 0.1), shape: BoxShape.circle),
                  child: Icon(icon, color: color, size: 20),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                      const SizedBox(height: 4),
                      Text(time, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                    ],
                  ),
                ),
                if (onTap != null)
                  const Icon(Icons.chevron_right, size: 18, color: Colors.grey),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
