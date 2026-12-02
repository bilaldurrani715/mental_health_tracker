import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:mental_health_tracker/views/tracks_try_this_view.dart';
import 'package:intl/intl.dart';
import '../models/log_entry.dart';
import '../providers/auth_provider.dart';
import '../providers/tracking_provider.dart';

class TracksInsightsView extends ConsumerStatefulWidget {
  const TracksInsightsView({super.key});

  @override
  ConsumerState<TracksInsightsView> createState() => _TracksInsightsViewState();
}

class _TracksInsightsViewState extends ConsumerState<TracksInsightsView> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const tealColor = Color(0xFF4DB2A2);
    final userState = ref.watch(authStateProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF9F9F9),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Insights & Analytics',
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                  ),
                  const Text(
                    'Track your wellness journey with personalized insights',
                    style: TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                ],
              ),
            ),
            
            // Custom Tab Bar - Premium Segmented Look
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 24),
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: const Color(0xFFEFEFEF),
                borderRadius: BorderRadius.circular(15),
              ),
              child: TabBar(
                controller: _tabController,
                indicatorSize: TabBarIndicatorSize.tab,
                dividerColor: Colors.transparent,
                indicator: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                labelColor: tealColor,
                unselectedLabelColor: Colors.grey.shade600,
                labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13),
                tabs: const [
                  Tab(text: 'Dashboard'),
                  Tab(text: 'Insights'),
                  Tab(text: 'Try This'),
                ],
              ),
            ),
            
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  userState.when(
                    data: (user) => user != null 
                      ? _buildDashboardContent(context, user.uid)
                      : const Center(child: Text('Please log in')),
                    loading: () => const Center(child: CircularProgressIndicator()),
                    error: (e, _) => Center(child: Text('Error: $e')),
                  ),
                  userState.when(
                    data: (user) => user != null 
                      ? _buildDetailedInsightsContent(context, user.uid)
                      : const Center(child: Text('Please log in')),
                    loading: () => const Center(child: CircularProgressIndicator()),
                    error: (e, _) => Center(child: Text('Error: $e')),
                  ),
                  const TracksTryThisContent(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDashboardContent(BuildContext context, String userId) {
    final logsAsync = ref.watch(logsStreamProvider(userId));

    return logsAsync.when(
      data: (logs) {
        if (logs.isEmpty) {
          return const Center(child: Text('No data recorded yet. Start logging from the hub!'));
        }

        // Calculate averages for latest logs
        final avgStress = logs.map((l) => l.stressLevel).reduce((a, b) => a + b) / logs.length;
        
        double totalMoodScore = 0;
        for (var log in logs) {
          switch (log.mood) {
            case 'Very Happy': totalMoodScore += 9.5; break;
            case 'Happy': totalMoodScore += 7.5; break;
            case 'Neutral': totalMoodScore += 5.0; break;
            case 'Sad': totalMoodScore += 3.0; break;
            case 'Very Sad': totalMoodScore += 1.5; break;
            default: totalMoodScore += 5.0;
          }
        }
        final avgMood = totalMoodScore / logs.length;

        double moodTrend = 0;
        if (logs.length >= 2) {
          final half = (logs.length / 2).ceil();
          final recentLogs = logs.take(half);
          final olderLogs = logs.skip(half);
          if (olderLogs.isNotEmpty) {
            final recentAvg = recentLogs.map((l) => _moodToScore(l.mood)).reduce((a, b) => a + b) / recentLogs.length;
            final olderAvg = olderLogs.map((l) => _moodToScore(l.mood)).reduce((a, b) => a + b) / olderLogs.length;
            moodTrend = ((recentAvg - olderAvg) / (olderAvg > 0 ? olderAvg : 1)) * 100;
          }
        }

        final moodSpots = <FlSpot>[];
        final xLabels = <String>[];
        final recentLogs = logs.take(7).toList().reversed.toList();
        for (int i = 0; i < recentLogs.length; i++) {
          final score = _moodToScore(recentLogs[i].mood);
          moodSpots.add(FlSpot(i.toDouble(), score));
          xLabels.add(DateFormat('E').format(recentLogs[i].timestamp));
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: _buildStatCard(
                      'Average Mood',
                      '${avgMood.toStringAsFixed(1)}/10',
                      '${moodTrend >= 0 ? '+' : ''}${moodTrend.toStringAsFixed(0)}%',
                      moodTrend >= 0,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildStatCard(
                      'Stress Level',
                      '${avgStress.toStringAsFixed(1)}/10',
                      avgStress <= 4.0 ? 'Manageable' : 'Elevated',
                      avgStress <= 4.0,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              _buildChartCard('Mood Trends', 'Track your emotional well-being', moodSpots, xLabels),
              const SizedBox(height: 24),
              _buildMetricListCard('Top Stress Triggers', 'Reported causes from your stress logs', logs),
            ],
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
    );
  }

  double _moodToScore(String mood) {
    switch (mood) {
      case 'Very Happy': return 9.5;
      case 'Happy': return 7.5;
      case 'Neutral': return 5.0;
      case 'Sad': return 3.0;
      case 'Very Sad': return 1.5;
      default: return 5.0;
    }
  }

  Widget _buildDetailedInsightsContent(BuildContext context, String userId) {
    final logsAsync = ref.watch(logsStreamProvider(userId));
    const tealColor = Color(0xFF4DB2A2);

    return logsAsync.when(
      data: (logs) {
        if (logs.isEmpty) {
          return const Center(child: Text('Start logging to see detailed insights!'));
        }

        final recentLogs = logs.take(7).toList().reversed.toList();
        final sleepSpots = <FlSpot>[];
        final xLabels = <String>[];
        for (int i = 0; i < recentLogs.length; i++) {
          sleepSpots.add(FlSpot(i.toDouble(), recentLogs[i].sleepHours));
          xLabels.add(DateFormat('E').format(recentLogs[i].timestamp));
        }

        final avgSleep = logs.map((l) => l.sleepHours).reduce((a, b) => a + b) / logs.length;
        final avgEnergy = logs.map((l) => l.energyLevel).reduce((a, b) => a + b) / logs.length;
        final energyProgress = (avgEnergy / 10.0).clamp(0.1, 1.0);
        String energyLabel = avgEnergy >= 7.0 ? 'High' : (avgEnergy >= 4.0 ? 'Moderate' : 'Low');

        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Sleep Analysis', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              _buildStatCard('Average Sleep', '${avgSleep.toStringAsFixed(1)} hrs', 'Ideal: 7-9h', avgSleep >= 7.0),
              const SizedBox(height: 24),
              _buildChartCard('Sleep Patterns', 'Your sleep duration over recent logs', sleepSpots, xLabels),
              const SizedBox(height: 24),
              const Text('Energy Stability', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 10, offset: const Offset(0, 4)),
                  ],
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Average Energy Level', style: TextStyle(color: Colors.grey)),
                        Text('$energyLabel (${avgEnergy.toStringAsFixed(1)}/10)', style: const TextStyle(color: tealColor, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    LinearProgressIndicator(
                      value: energyProgress,
                      backgroundColor: const Color(0xFFF0F0F0),
                      color: tealColor,
                      minHeight: 8,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              // Specialist Recommendation
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0F7F6),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFF81E6D9), width: 1.5),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: const BoxDecoration(color: tealColor, shape: BoxShape.circle),
                      child: const Icon(Icons.support_agent, color: Colors.white, size: 24),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Professional Support', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          const SizedBox(height: 4),
                          const Text('Connect with certified mental health counselors.', style: TextStyle(fontSize: 12, color: Colors.black87)),
                        ],
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () => Navigator.pushNamed(context, '/pro-consultation'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: tealColor,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('View', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
    );
  }

  Widget _buildStatCard(String title, String value, String percent, bool isPositive) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 12, color: Colors.grey)),
          const SizedBox(height: 8),
          Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(isPositive ? Icons.trending_up : Icons.trending_down, size: 14, color: isPositive ? Colors.green : Colors.red),
              Expanded(
                child: Text(
                  ' $percent',
                  style: TextStyle(fontSize: 11, color: isPositive ? Colors.green : Colors.red, fontWeight: FontWeight.w600),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildChartCard(String title, String subtitle, List<FlSpot> spots, List<String> xLabels) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          Text(subtitle, style: const TextStyle(fontSize: 12, color: Colors.grey)),
          const SizedBox(height: 32),
          SizedBox(
            height: 200,
            child: LineChart(
              LineChartData(
                gridData: const FlGridData(show: true, drawVerticalLine: false),
                lineTouchData: LineTouchData(
                  touchTooltipData: LineTouchTooltipData(
                    getTooltipItems: (touchedSpots) {
                      return touchedSpots.map((spot) {
                        final idx = spot.x.toInt();
                        final label = (idx >= 0 && idx < xLabels.length) ? xLabels[idx] : '';
                        return LineTooltipItem(
                          '$label: ${spot.y.toStringAsFixed(1)}',
                          const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                        );
                      }).toList();
                    },
                  ),
                ),
                titlesData: FlTitlesData(
                  leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 30)),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      interval: 1,
                      getTitlesWidget: (val, meta) {
                        final idx = val.toInt();
                        if (idx < 0 || idx >= xLabels.length) return const SizedBox.shrink();
                        return Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            xLabels[idx],
                            style: const TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.w600),
                          ),
                        );
                      },
                    ),
                  ),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    color: const Color(0xFF9B51E0),
                    barWidth: 3,
                    dotData: const FlDotData(show: true),
                    belowBarData: BarAreaData(
                      show: true,
                      color: const Color(0xFF9B51E0).withValues(alpha: 0.1),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricListCard(String title, String subtitle, List<LogEntry> logs) {
    final causeCounts = <String, int>{};
    for (var log in logs) {
      for (var cause in log.stressCauses) {
        final clean = cause.trim();
        if (clean.isNotEmpty) {
          causeCounts[clean] = (causeCounts[clean] ?? 0) + 1;
        }
      }
    }

    final sortedCauses = causeCounts.entries.toList()..sort((a, b) => b.value.compareTo(a.value));

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          Text(subtitle, style: const TextStyle(fontSize: 12, color: Colors.grey)),
          const SizedBox(height: 20),
          if (sortedCauses.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8.0),
              child: Text(
                'No stress triggers tagged yet. Select causes when logging stress to see insights here.',
                style: TextStyle(color: Colors.grey, fontSize: 13),
              ),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: sortedCauses.map((entry) {
                return Chip(
                  backgroundColor: const Color(0xFFFAF5FF),
                  side: const BorderSide(color: Color(0xFFD1C4E9)),
                  avatar: CircleAvatar(
                    backgroundColor: const Color(0xFF9B51E0),
                    radius: 10,
                    child: Text(
                      '${entry.value}',
                      style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                    ),
                  ),
                  label: Text(
                    entry.key,
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF5B21B6)),
                  ),
                );
              }).toList(),
            ),
        ],
      ),
    );
  }
}
