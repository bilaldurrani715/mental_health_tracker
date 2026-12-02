import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/tracking_service.dart';
import '../models/log_entry.dart';

final trackingServiceProvider = Provider<TrackingService>((ref) {
  return TrackingService();
});

// Stream for the logs list
final logsStreamProvider = StreamProvider.autoDispose.family<List<LogEntry>, String>((ref, userId) {
  return ref.watch(trackingServiceProvider).getLogs(userId);
});

final lastMoodLogProvider = Provider.autoDispose.family<LogEntry?, String>((ref, userId) {
  final logs = ref.watch(logsStreamProvider(userId)).value ?? [];
  return logs.where((e) => e.type == 'mood').firstOrNull;
});

final lastStressLogProvider = Provider.autoDispose.family<LogEntry?, String>((ref, userId) {
  final logs = ref.watch(logsStreamProvider(userId)).value ?? [];
  return logs.where((e) => e.type == 'stress').firstOrNull;
});

final lastSleepLogProvider = Provider.autoDispose.family<LogEntry?, String>((ref, userId) {
  final logs = ref.watch(logsStreamProvider(userId)).value ?? [];
  return logs.where((e) => e.type == 'sleep').firstOrNull;
});

// State for tracking actions (loading, error)
class TrackingActionState {
  final bool isLoading;
  final String? error;
  TrackingActionState({this.isLoading = false, this.error});
}

class TrackingActionNotifier extends StateNotifier<TrackingActionState> {
  final TrackingService _service;

  TrackingActionNotifier(this._service) : super(TrackingActionState());

  Future<void> addLog(LogEntry entry) async {
    state = TrackingActionState(isLoading: true);
    try {
      await _service.addLog(entry);
      state = TrackingActionState(isLoading: false);
    } catch (e) {
      state = TrackingActionState(isLoading: false, error: e.toString());
    }
  }
}

final trackingActionProvider = StateNotifierProvider.autoDispose<TrackingActionNotifier, TrackingActionState>((ref) {
  return TrackingActionNotifier(ref.watch(trackingServiceProvider));
});
