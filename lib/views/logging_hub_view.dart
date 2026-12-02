import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/navigation_provider.dart';

class LoggingHubView extends ConsumerWidget {
  const LoggingHubView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F9F9),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.black),
                    onPressed: () => ref.read(navigationProvider.notifier).state = 0,
                  ),
                  TextButton.icon(
                    onPressed: () => ref.read(navigationProvider.notifier).state = 0,
                    icon: const Icon(Icons.check, size: 18),
                    label: const Text('Back to Home'),
                    style: TextButton.styleFrom(foregroundColor: const Color(0xFF4DB2A2)),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              const Text(
                'Track & Log',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2D3142),
                ),
              ),
              const Text(
                'Central logging hub for your mental wellness',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 32),
              _buildLogOption(
                context,
                title: 'Log Mood',
                subtitle: 'Track your emotional state',
                icon: Icons.favorite_border,
                color: const Color(0xFFFF4081),
                route: '/mood-log',
              ),
              _buildLogOption(
                context,
                title: 'Log Stress',
                subtitle: 'Monitor stress levels',
                icon: Icons.psychology_outlined,
                color: const Color(0xFF9B51E0),
                route: '/stress-log',
              ),
              _buildLogOption(
                context,
                title: 'Log Sleep',
                subtitle: 'Record sleep patterns',
                icon: Icons.bedtime_outlined,
                color: const Color(0xFF2D9CDB),
                route: '/sleep-log',
              ),
              _buildLogOption(
                context,
                title: 'Add Notes / Journal',
                subtitle: 'Write your thoughts',
                icon: Icons.book_outlined,
                color: const Color(0xFF27AE60),
                route: '/journal-list',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLogOption(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required String route,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => Navigator.pushNamed(context, route),
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Icon(icon, color: color, size: 28),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF2D3142),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: Colors.grey),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
