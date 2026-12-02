import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../widgets/custom_widgets.dart';
import '../providers/auth_provider.dart';
import '../providers/tracking_provider.dart';
import '../models/log_entry.dart';

class DailyCheckInView extends ConsumerStatefulWidget {
  const DailyCheckInView({super.key});

  @override
  ConsumerState<DailyCheckInView> createState() => _DailyCheckInViewState();
}

class _DailyCheckInViewState extends ConsumerState<DailyCheckInView> {
  String _selectedMood = 'Happy';
  double _stressLevel = 5.0;
  double _energyLevel = 5.0;
  double _sleepHours = 8.0;

  final Map<String, String> _moods = {
    'Very Happy': '😂',
    'Happy': '😊',
    'Neutral': '😐',
    'Low': '😔',
  };

  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(authStateProvider);
    final trackingAction = ref.watch(trackingActionProvider);
    final trackingNotifier = ref.read(trackingActionProvider.notifier);

    return Scaffold(
      backgroundColor: Colors.white,
      body: userAsync.when(
        data: (user) {
          if (user == null) return const Center(child: Text('Please log in'));
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Your Mood',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 15),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: _moods.entries.map((entry) {
                    final isSelected = _selectedMood == entry.key;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedMood = entry.key),
                      child: Container(
                        width: 80,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        decoration: BoxDecoration(
                          color: isSelected ? const Color(0xFF4DB2A2).withValues(alpha: 0.1) : Colors.white,
                          border: Border.all(
                            color: isSelected ? const Color(0xFF4DB2A2) : Colors.grey.shade200,
                          ),
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Column(
                          children: [
                            Text(entry.value, style: const TextStyle(fontSize: 30)),
                            const SizedBox(height: 5),
                            Text(
                              entry.key,
                              style: TextStyle(
                                fontSize: 10,
                                color: isSelected ? const Color(0xFF4DB2A2) : Colors.grey,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 30),
                _buildSliderSection(
                  title: 'Stress Level',
                  value: _stressLevel,
                  onChanged: (val) => setState(() => _stressLevel = val),
                  icons: const ['😔', '😳', '🙄', '😫'],
                ),
                _buildSliderSection(
                  title: 'Energy Level',
                  value: _energyLevel,
                  onChanged: (val) => setState(() => _energyLevel = val),
                  icons: const ['🔋', '⚡', '✨'],
                  isEnergy: true,
                ),
                const SizedBox(height: 30),
                _buildSliderSection(
                  title: 'Sleep Duration',
                  value: _sleepHours,
                  min: 0,
                  max: 12,
                  onChanged: (val) => setState(() => _sleepHours = val),
                  icons: const ['🌑', '🌙', '🌅', '☀️'],
                ),
                const SizedBox(height: 40),
                PrimaryPillButton(
                  title: 'Save',
                  isLoading: trackingAction.isLoading,
                  onPressed: () async {
                    final entry = LogEntry(
                      userId: user.uid,
                      timestamp: DateTime.now(),
                      type: 'mood',
                      mood: _selectedMood,
                      sleepHours: _sleepHours,
                      stressLevel: _stressLevel.toInt(),
                      energyLevel: _energyLevel.toInt(),
                      notes: '',
                    );
                    await trackingNotifier.addLog(entry);
                    if (!context.mounted) return;
                    Navigator.pop(context);
                  },
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }

  Widget _buildSliderSection({
    required String title,
    required double value,
    required ValueChanged<double> onChanged,
    required List<String> icons,
    double min = 0,
    double max = 10,
    bool isEnergy = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          SliderTheme(
            data: SliderThemeData(
              activeTrackColor: const Color(0xFF4DB2A2),
              inactiveTrackColor: const Color(0xFF4DB2A2).withValues(alpha: 0.1),
              thumbColor: const Color(0xFF4DB2A2),
              overlayColor: const Color(0xFF4DB2A2).withValues(alpha: 0.2),
              trackHeight: 8,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 12),
            ),
            child: Slider(
              value: value,
              min: min,
              max: max,
              onChanged: onChanged,
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: icons.map((icon) => Text(icon, style: const TextStyle(fontSize: 24))).toList(),
          ),
          const SizedBox(height: 10),
          const Center(
            child: Text(
              "There's no right or wrong answer",
              style: TextStyle(color: Colors.grey, fontSize: 10),
            ),
          ),
        ],
      ),
    );
  }
}
