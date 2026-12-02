import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import '../l10n/app_localizations.dart';
import '../providers/auth_provider.dart';
import '../providers/navigation_provider.dart';
import '../providers/tracking_provider.dart';
import '../models/log_entry.dart';
import 'chat_view.dart';
import 'logging_hub_view.dart';
import 'profile_view.dart';
import 'tracks_insights_view.dart';

class HomeView extends ConsumerStatefulWidget {
  const HomeView({super.key});

  @override
  ConsumerState<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends ConsumerState<HomeView> {
// Removed local _bottomNavIndex to use global navigationProvider

  final List<Widget> _pages = [
    const HomeDashboard(),         // Index 0: Home
    const TracksInsightsView(),    // Index 1: Insights (Trends/Try This)
    const LoggingHubView(),        // Index 2: Central Logging Hub (+)
    const ChatView(),              // Index 3: Chatbot
    const ProfileView(),           // Index 4: Profile
  ];

  @override
  Widget build(BuildContext context) {
    final bottomNavIndex = ref.watch(navigationProvider);
    
    return PopScope(
      canPop: bottomNavIndex == 0, // Only allow exit if on Home
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        // If not on Home, switch to Home
        ref.read(navigationProvider.notifier).state = 0;
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF9F9F9),
        body: IndexedStack(
          index: bottomNavIndex,
          children: _pages,
        ),
        bottomNavigationBar: bottomNavIndex == 3 
          ? null // Hide nav bar for Chatbot (Index 3)
          : Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildBottomNavItem(Icons.home_outlined, Icons.home, AppLocalizations.of(context)!.home, 0),
                _buildBottomNavItem(Icons.bar_chart_outlined, Icons.bar_chart, AppLocalizations.of(context)!.insights, 1),
                _buildCenterNavItem(2), // The Hub (+)
                _buildBottomNavItem(Icons.chat_bubble_outline, Icons.chat_bubble, AppLocalizations.of(context)!.chatbot, 3),
                _buildBottomNavItem(Icons.person_outline, Icons.person, AppLocalizations.of(context)!.profile, 4),
              ],
            ),
          ),
        ),
      ),
    ));
  }

  Widget _buildBottomNavItem(IconData icon, IconData activeIcon, String label, int index) {
    final bottomNavIndex = ref.read(navigationProvider);
    final isSelected = bottomNavIndex == index;
    final color = isSelected ? const Color(0xFF4DB2A2) : Colors.grey;

    return GestureDetector(
      onTap: () => ref.read(navigationProvider.notifier).state = index,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 65,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(isSelected ? activeIcon : icon, color: color, size: 24),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCenterNavItem(int index) {
    return GestureDetector(
      onTap: () => ref.read(navigationProvider.notifier).state = index,
      child: Container(
        height: 55,
        width: 55,
        decoration: BoxDecoration(
          color: const Color(0xFF768E8E), // Muted dark teal/grey from design
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF768E8E).withValues(alpha: 0.3),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: const Icon(Icons.add, color: Colors.white, size: 30),
      ),
    );
  }
}

class HomeDashboard extends ConsumerWidget {
  const HomeDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userState = ref.watch(authStateProvider);
    final themeTeal = const Color(0xFF4DB2A2);
    final themeBlue = const Color(0xFF4A90E2);

    return Scaffold(
      backgroundColor: const Color(0xFFF9F9F9),
      body: SafeArea(
        child: userState.when(
          data: (user) {
            if (user == null) return const Center(child: Text('Please Log In'));
            
            final logsAsync = ref.watch(logsStreamProvider(user.uid));
            
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),
                  // Header Section
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${AppLocalizations.of(context)!.goodAfternoon}, ${user.displayName?.split(' ').first ?? 'Friend'} 👋',
                              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              AppLocalizations.of(context)!.wellnessOverview,
                              style: const TextStyle(color: Colors.grey, fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                      InkWell(
                        onTap: () => Navigator.pushNamed(context, '/notifications'),
                        borderRadius: BorderRadius.circular(25),
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: themeTeal.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.notifications_none, color: themeTeal, size: 24),
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 30),
                  
                  // Wellness Metrics Grid
                  logsAsync.when(
                    data: (logs) {
                      double moodScore = 0.5;
                      String moodSubtitle = 'No logs yet';
                      double stressScore = 0.0;
                      String stressSubtitle = 'No logs yet';
                      double sleepHours = 0;
                      double sleepProgress = 0;
                      String sleepQuality = 'Not logged';
                      
                      if (logs.isNotEmpty) {
                        final latest = logs.first;
                        stressScore = (latest.stressLevel / 10.0).clamp(0.0, 1.0);
                        if (latest.stressLevel <= 3) {
                          stressSubtitle = 'Low 😊';
                        } else if (latest.stressLevel <= 6) {
                          stressSubtitle = 'Moderate 😐';
                        } else {
                          stressSubtitle = 'High 😟';
                        }

                        switch (latest.mood) {
                          case 'Very Happy':
                            moodScore = 1.0;
                            moodSubtitle = 'Great 😁';
                            break;
                          case 'Happy':
                            moodScore = 0.75;
                            moodSubtitle = 'Good 🙂';
                            break;
                          case 'Neutral':
                            moodScore = 0.5;
                            moodSubtitle = 'Okay 😐';
                            break;
                          case 'Sad':
                            moodScore = 0.35;
                            moodSubtitle = 'Down 🙁';
                            break;
                          case 'Very Sad':
                            moodScore = 0.2;
                            moodSubtitle = 'Rough 😢';
                            break;
                          default:
                            moodScore = 0.5;
                            moodSubtitle = latest.mood.isNotEmpty ? latest.mood : 'Logged';
                        }
                        
                        sleepHours = latest.sleepHours;
                        sleepProgress = (sleepHours / 8.0).clamp(0.0, 1.0);
                        if (sleepHours >= 7.0) {
                          sleepQuality = 'Good';
                        } else if (sleepHours >= 5.0) {
                          sleepQuality = 'Fair';
                        } else if (sleepHours > 0) {
                          sleepQuality = 'Short';
                        }
                      }

                      return Column(
                        children: [
                          Row(
                            children: [
                              _buildMetricCard(
                                'Today\'s Mood',
                                moodSubtitle,
                                Icons.favorite_border,
                                themeTeal,
                                moodScore,
                                logs.isEmpty ? '--' : '${(moodScore * 100).toInt()}%\npositive',
                              ),
                              const SizedBox(width: 15),
                              _buildMetricCard(
                                'Stress Level',
                                stressSubtitle,
                                Icons.psychology_outlined,
                                const Color(0xFFD1C4E9), // Light purple from design
                                stressScore,
                                logs.isEmpty ? '--' : '${(stressScore * 100).toInt()}%\nlevel',
                              ),
                            ],
                          ),
                          const SizedBox(height: 15),
                          _buildSleepCard(sleepHours, sleepProgress, themeBlue, sleepQuality),
                        ],
                      );
                    },
                    loading: () => const Center(child: CircularProgressIndicator()),
                    error: (e, _) => Text('Error: $e'),
                  ),
                  
                  // Feedback Section (New)
                  const SizedBox(height: 30),
                  _buildFeedbackBanner(context),
                  
                  const SizedBox(height: 30),
                  
                  // Quick Actions
                  Text(AppLocalizations.of(context)!.quickActions, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 15),
                  _buildQuickAction(context, AppLocalizations.of(context)!.logMood, Icons.favorite_border, themeTeal, () {
                    // Navigate to logging logically (index 2)
                    ref.read(navigationProvider.notifier).state = 2;
                  }),
                  _buildQuickAction(context, AppLocalizations.of(context)!.startChatbot, Icons.chat_bubble_outline, const Color(0xFFD1C4E9), () {
                    // Navigate to chatbot logically (index 3)
                    ref.read(navigationProvider.notifier).state = 3;
                  }),
                  _buildQuickAction(context, AppLocalizations.of(context)!.viewInsights, Icons.auto_graph_outlined, themeBlue, () {
                    // Navigate to insights logically (index 1)
                    ref.read(navigationProvider.notifier).state = 1;
                  }),
                  _buildQuickAction(context, 'Consult a Specialist', Icons.medical_services_outlined, const Color(0xFFE57373), () {
                    Navigator.pushNamed(context, '/pro-consultation');
                  }),

                  const SizedBox(height: 30),
                  
                  // Weekly Activity
                  Text(AppLocalizations.of(context)!.thisWeek, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 15),
                  logsAsync.when(
                    data: (logs) => _buildWeeklyBarChart(themeTeal, logs),
                    loading: () => const SizedBox(height: 180, child: Center(child: CircularProgressIndicator())),
                    error: (_, __) => _buildWeeklyBarChart(themeTeal, const []),
                  ),
                  
                  const SizedBox(height: 100), // Bottom padding for FAB
                ],
              ),
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Error: $e')),
        ),
      ),
    );
  }

  Widget _buildMetricCard(String title, String subtitle, IconData icon, Color color, double progress, String centerLabel) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
        height: 200, // Matching design aspect ratio
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFF1F1F1), width: 1.5),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 10, offset: const Offset(0, 4)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF333333)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 4),
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(color: color.withValues(alpha: 0.1), shape: BoxShape.circle),
                  child: Icon(icon, color: color, size: 16),
                ),
              ],
            ),
            const Spacer(),
            Center(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    height: 100,
                    width: 100,
                    child: CircularProgressIndicator(
                      value: progress,
                      strokeWidth: 10,
                      strokeCap: StrokeCap.round,
                      color: color,
                      backgroundColor: color.withValues(alpha: 0.1),
                    ),
                  ),
                  Text(
                    centerLabel,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: color.withValues(alpha: 0.8),
                      height: 1.2,
                    ),
                  ),
                ],
              ),
            ),
            const Spacer(),
          ],
        ),
      ),
    );
  }

  Widget _buildSleepCard(double hours, double progress, Color color, [String quality = 'Good']) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF1F1F1), width: 1.5),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Row(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                height: 85,
                width: 85,
                child: CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 8,
                  strokeCap: StrokeCap.round,
                  color: color,
                  backgroundColor: color.withValues(alpha: 0.1),
                ),
              ),
              Text(
                '${(progress * 100).toInt()}%',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: color.withValues(alpha: 0.8),
                ),
              ),
            ],
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Expanded(
                      child: Text(
                        'Last Night\'s Sleep',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.w500),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(Icons.bedtime_outlined, color: color, size: 18),
                  ],
                ),
                const SizedBox(height: 4),
                Text('${hours.toStringAsFixed(1)} hours 😴', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Quality', style: TextStyle(fontSize: 11, color: Colors.grey)),
                    Text(quality, style: const TextStyle(fontSize: 11, color: Color(0xFF333333), fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 6,
                    color: color,
                    backgroundColor: color.withValues(alpha: 0.1),
                  ),
                ),
                const SizedBox(height: 8),
                const Text('Recommended: 7-9 hours', style: TextStyle(fontSize: 10, color: Colors.grey)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickAction(BuildContext context, String title, IconData icon, Color color, VoidCallback onTap) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 10, offset: const Offset(0, 4)),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: color.withValues(alpha: 0.1), shape: BoxShape.circle),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const Icon(Icons.bolt_outlined, color: Colors.grey, size: 18, weight: 0.5),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWeeklyBarChart(Color color, List<LogEntry> logs) {
    final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final now = DateTime.now();
    final currentDayIndex = now.weekday - 1; // 0 for Mon, etc.

    final startOfWeek = DateTime(now.year, now.month, now.day).subtract(Duration(days: currentDayIndex));

    final dayCounts = List<double>.filled(7, 0.0);
    for (var log in logs) {
      final logDate = DateTime(log.timestamp.year, log.timestamp.month, log.timestamp.day);
      final diff = logDate.difference(startOfWeek).inDays;
      if (diff >= 0 && diff < 7) {
        dayCounts[diff] += 1.0;
      }
    }

    final maxVal = dayCounts.isEmpty ? 5.0 : dayCounts.reduce((a, b) => a > b ? a : b);
    final chartMaxY = (maxVal + 2.0).clamp(5.0, 10.0);

    return Container(
      height: 200,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: chartMaxY,
          barTouchData: BarTouchData(
            touchTooltipData: BarTouchTooltipData(
              getTooltipItem: (group, groupIndex, rod, rodIndex) {
                final day = days[groupIndex];
                final count = dayCounts[groupIndex].toInt();
                return BarTooltipItem(
                  '$day: $count log${count == 1 ? '' : 's'}',
                  const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                );
              },
            ),
          ),
          titlesData: FlTitlesData(
            show: true,
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  final idx = value.toInt();
                  if (idx < 0 || idx >= days.length) return const SizedBox.shrink();
                  final isCurrent = idx == currentDayIndex;
                  return Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Text(
                      days[idx],
                      style: TextStyle(
                        color: isCurrent ? color : Colors.grey,
                        fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                        fontSize: 10,
                      ),
                    ),
                  );
                },
              ),
            ),
            leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
          barGroups: List.generate(7, (i) {
            final count = dayCounts[i];
            final isCurrent = i == currentDayIndex;
            return BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: count > 0 ? count : (isCurrent ? 1.0 : 0.4),
                  color: count > 0 ? color : (isCurrent ? color.withValues(alpha: 0.3) : const Color(0xFFEFEFEF)),
                  width: 22,
                  borderRadius: BorderRadius.circular(6),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }

  Widget _buildFeedbackBanner(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF4DB2A2), Color(0xFF3A8D7F)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF4DB2A2).withValues(alpha: 0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Enjoying the App?',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
                ),
                const SizedBox(height: 4),
                Text(
                  'Your feedback helps us grow!',
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 13),
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pushNamed(context, '/feedback'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: const Color(0xFF4DB2A2),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            ),
            child: const Text('Rate Now', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
