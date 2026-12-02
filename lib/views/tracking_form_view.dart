import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../l10n/app_localizations.dart';
import '../providers/auth_provider.dart';
import '../providers/tracking_provider.dart';
import '../models/log_entry.dart';

class TrackingFormView extends ConsumerStatefulWidget {
  const TrackingFormView({super.key});

  @override
  ConsumerState<TrackingFormView> createState() => _TrackingFormViewState();
}

class _TrackingFormViewState extends ConsumerState<TrackingFormView> {
  double _sleepHours = 8.0;
  int _stressLevel = 5;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final userAsync = ref.watch(authStateProvider);
    final trackingAction = ref.watch(trackingActionProvider);
    final trackingNotifier = ref.read(trackingActionProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: Text('${l10n.sleep} & ${l10n.stress}')),
      body: userAsync.when(
        data: (user) {
          if (user == null) return const Center(child: Text('Please log in'));
          return Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${l10n.sleep} (${l10n.hours})', style: Theme.of(context).textTheme.titleLarge),
                Slider(
                  value: _sleepHours,
                  min: 0,
                  max: 16,
                  divisions: 32,
                  label: _sleepHours.toStringAsFixed(1),
                  onChanged: (value) => setState(() => _sleepHours = value),
                ),
                const SizedBox(height: 30),
                Text(l10n.stress, style: Theme.of(context).textTheme.titleLarge),
                Slider(
                  value: _stressLevel.toDouble(),
                  min: 1,
                  max: 10,
                  divisions: 9,
                  label: _stressLevel.toString(),
                  onChanged: (value) => setState(() => _stressLevel = value.toInt()),
                ),
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: trackingAction.isLoading
                        ? null
                        : () async {
                            final entry = LogEntry(
                              userId: user.uid,
                              timestamp: DateTime.now(),
                              type: 'mood', // Default for legacy view
                              mood: 'N/A',
                              sleepHours: _sleepHours,
                              stressLevel: _stressLevel,
                              energyLevel: 5, // Default for this simplified entry
                              notes: '',
                            );
                            await trackingNotifier.addLog(entry);
                            if (!context.mounted) return;
                            
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Tracking data saved!')),
                            );
                            Navigator.pop(context);
                          },
                    child: trackingAction.isLoading
                        ? const CircularProgressIndicator()
                        : Text(l10n.save),
                  ),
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
}
