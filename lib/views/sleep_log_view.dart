import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../l10n/app_localizations.dart';
import '../models/log_entry.dart';
import '../providers/auth_provider.dart';
import '../providers/tracking_provider.dart';

class SleepLogView extends ConsumerStatefulWidget {
  const SleepLogView({super.key});

  @override
  ConsumerState<SleepLogView> createState() => _SleepLogViewState();
}

class _SleepLogViewState extends ConsumerState<SleepLogView> {
  final _durationController = TextEditingController();
  final _bedTimeController = TextEditingController();
  final _wakeTimeController = TextEditingController();
  String _selectedQuality = 'Good';
  TimeOfDay? _bedTime;
  TimeOfDay? _wakeTime;

  @override
  void dispose() {
    _durationController.dispose();
    _bedTimeController.dispose();
    _wakeTimeController.dispose();
    super.dispose();
  }

  void _updateDuration() {
    if (_bedTime != null && _wakeTime != null) {
      double duration;
      int bedMinutes = _bedTime!.hour * 60 + _bedTime!.minute;
      int wakeMinutes = _wakeTime!.hour * 60 + _wakeTime!.minute;

      if (wakeMinutes >= bedMinutes) {
        duration = (wakeMinutes - bedMinutes) / 60.0;
      } else {
        // Crosses midnight
        duration = ((24 * 60 - bedMinutes) + wakeMinutes) / 60.0;
      }
      
      setState(() {
        _durationController.text = duration.toStringAsFixed(1);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    const tealColor = Color(0xFF4DB2A2);

    return Scaffold(
      backgroundColor: const Color(0xFFF9F9F9),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.chevron_left, color: Colors.black, size: 30),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Log Sleep',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const Text(
              'Track your sleep patterns',
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
            Consumer(
              builder: (context, ref, child) {
                final user = ref.watch(authStateProvider).value;
                if (user == null) return const SizedBox.shrink();
                final lastLog = ref.watch(lastSleepLogProvider(user.uid));
                if (lastLog == null) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    '${AppLocalizations.of(context)!.lastEntry}: ${DateFormat('MMM dd, hh:mm a').format(lastLog.timestamp)}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF5AB4A1),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 32),

            // Sleep Duration
            _buildSectionContainer(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Sleep duration (hours)', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _durationController,
                          readOnly: true,
                          decoration: InputDecoration(
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                            hintText: '0.0',
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Text('hours', style: TextStyle(color: Colors.grey)),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Sleep Quality
            _buildSectionContainer(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Sleep quality', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 2.5,
                    children: [
                      _buildQualityButton('Poor'),
                      _buildQualityButton('Fair'),
                      _buildQualityButton('Good'),
                      _buildQualityButton('Excellent'),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Times
            _buildSectionContainer(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Bed time', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _bedTimeController,
                    readOnly: true,
                    onTap: () async {
                      final time = await _selectTime(context);
                      if (time != null) {
                        setState(() {
                          _bedTime = time;
                          _bedTimeController.text = time.format(context);
                        });
                        _updateDuration();
                      }
                    },
                    decoration: InputDecoration(
                      hintText: 'Select time',
                      prefixIcon: const Icon(Icons.access_time, size: 20),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text('Wake time', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _wakeTimeController,
                    readOnly: true,
                    onTap: () async {
                      final time = await _selectTime(context);
                      if (time != null) {
                        setState(() {
                          _wakeTime = time;
                          _wakeTimeController.text = time.format(context);
                        });
                        _updateDuration();
                      }
                    },
                    decoration: InputDecoration(
                      hintText: 'Select time',
                      prefixIcon: const Icon(Icons.wb_sunny_outlined, size: 20),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),

            // Save Button
            Consumer(
              builder: (context, ref, child) {
                final user = ref.watch(authStateProvider).value;
                final trackingAction = ref.watch(trackingActionProvider);
                final trackingNotifier = ref.read(trackingActionProvider.notifier);
                
                return SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: (user == null || trackingAction.isLoading) ? null : () async {
                      final duration = double.tryParse(_durationController.text) ?? 0;
                      if (duration <= 0) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Please enter a valid sleep duration')),
                        );
                        return;
                      }

                      final entry = LogEntry(
                        userId: user.uid,
                        timestamp: DateTime.now(),
                        type: 'sleep',
                        mood: 'Neutral', // Default for sleep-only log
                        sleepHours: duration,
                        stressLevel: 5, // Neutral
                        energyLevel: _selectedQuality == 'Excellent' ? 9 : (_selectedQuality == 'Good' ? 7 : 5),
                        notes: 'Quality: $_selectedQuality. Bed: ${_bedTimeController.text}, Wake: ${_wakeTimeController.text}',
                      );

                      await trackingNotifier.addLog(entry);
                      if (context.mounted) {
                        Navigator.pop(context);
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: tealColor,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                    ),
                    child: trackingAction.isLoading 
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('Save Sleep Log', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                );
              },
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionContainer({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: child,
    );
  }

  Widget _buildQualityButton(String label) {
    final isSelected = _selectedQuality == label;
    final tealColor = const Color(0xFF4DB2A2);
    
    return OutlinedButton(
      onPressed: () => setState(() => _selectedQuality = label),
      style: OutlinedButton.styleFrom(
        backgroundColor: isSelected ? tealColor.withValues(alpha: 0.05) : Colors.transparent,
        side: BorderSide(color: isSelected ? tealColor : Colors.grey.shade300),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: isSelected ? tealColor : Colors.black87,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
    );
  }

  Future<TimeOfDay?> _selectTime(BuildContext context) async {
    return await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
  }
}
