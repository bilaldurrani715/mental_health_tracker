import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/journal_entry.dart';
import '../services/journal_service.dart';
import 'auth_provider.dart';

final journalServiceProvider = Provider((ref) => JournalService());

final journalEntriesProvider = StreamProvider<List<JournalEntry>>((ref) {
  final user = ref.watch(authStateProvider).value;
  if (user == null) return Stream.value([]);
  
  return ref.watch(journalServiceProvider).getJournalEntries(user.uid);
});

final journalActionProvider = StateNotifierProvider<JournalActionNotifier, AsyncValue<void>>((ref) {
  return JournalActionNotifier(ref.watch(journalServiceProvider));
});

class JournalActionNotifier extends StateNotifier<AsyncValue<void>> {
  final JournalService _service;

  JournalActionNotifier(this._service) : super(const AsyncValue.data(null));

  Future<void> saveEntry(JournalEntry entry) async {
    state = const AsyncValue.loading();
    try {
      await _service.saveJournalEntry(entry);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> deleteEntry(String id) async {
    state = const AsyncValue.loading();
    try {
      await _service.deleteJournalEntry(id);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}
