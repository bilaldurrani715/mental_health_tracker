import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../l10n/app_localizations.dart';
import '../providers/auth_provider.dart';
import '../providers/tracking_provider.dart';
import '../models/log_entry.dart';

class MoodLoggingView extends ConsumerStatefulWidget {
  const MoodLoggingView({super.key});

  @override
  ConsumerState<MoodLoggingView> createState() => _MoodLoggingViewState();
}

class _MoodLoggingViewState extends ConsumerState<MoodLoggingView> {
  String _selectedMood = 'Neutral';
  final List<String> _selectedTags = [];
  final _notesController = TextEditingController();

  final List<Map<String, String>> _moodData = [
    {'label': 'vSad', 'emoji': '😢'},
    {'label': 'sad', 'emoji': '🙁'},
    {'label': 'neutral', 'emoji': '😐'},
    {'label': 'happy', 'emoji': '🙂'},
    {'label': 'vHappy', 'emoji': '😁'},
    {'label': 'vHappy', 'emoji': '😁'},
  ];

  final List<String> _tags = [
    'tagAnxious',
    'tagCalm',
    'tagAngry',
    'tagEnergetic',
    'tagFocused',
    'tagConfused',
    'tagContent',
    'tagTired',
    'tagNormel'
  ];

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  void _toggleTag(String tag) {
    setState(() {
      if (_selectedTags.contains(tag)) {
        _selectedTags.remove(tag);
      } else {
        _selectedTags.add(tag);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final userAsync = ref.watch(authStateProvider);
    final trackingAction = ref.watch(trackingActionProvider);
    final trackingNotifier = ref.read(trackingActionProvider.notifier);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: SafeArea(
        child: userAsync.when(
          data: (user) {
            if (user == null) return const Center(child: Text('Please log in'));
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Column(
                children: [
                  const SizedBox(height: 10),
                  // Header
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back_ios, size: 20),
                        onPressed: () => Navigator.pop(context),
                      ),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.logMood,
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF333333),
                            ),
                          ),
                          Text(
                            l10n.logMoodSubtitle,
                            style: const TextStyle(
                              fontSize: 14,
                              color: Color(0xFF666666),
                            ),
                          ),
                          Consumer(
                            builder: (context, ref, child) {
                              final lastLog = ref.watch(lastMoodLogProvider(user.uid));
                              if (lastLog == null) return const SizedBox.shrink();
                              return Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Text(
                                  '${l10n.lastEntry}: ${DateFormat('MMM dd, hh:mm a').format(lastLog.timestamp)}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF4DB2A2), // Replaced themeTeal with direct color
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Select Mood Card
                          _buildSectionCard(
                            title: l10n.selectYourMood,
                            child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: _moodData.map((data) {
                                  final isSelected = _selectedMood == data['label'];
                                  return _MoodCard(
                                    emoji: data['emoji']!,
                                    label: _getMoodLabel(l10n, data['label']!),
                                    isSelected: isSelected,
                                    onTap: () => setState(() => _selectedMood = data['label']!),
                                  );
                                }).toList(),
                              ),
                            ),
                          ),
                          const SizedBox(height: 15),
                          // Tags Card
                          _buildSectionCard(
                            title: l10n.moodTagsOptional,
                            child: Wrap(
                              spacing: 10,
                              runSpacing: 10,
                              children: _tags.map((tagKey) {
                                final isSelected = _selectedTags.contains(tagKey);
                                return _TagChip(
                                  label: _getTagLabel(l10n, tagKey),
                                  isSelected: isSelected,
                                  onTap: () => _toggleTag(tagKey),
                                );
                              }).toList(),
                            ),
                          ),
                          const SizedBox(height: 15),
                          // Notes Card
                          _buildSectionCard(
                            title: l10n.notesOptional,
                            child: TextField(
                              controller: _notesController,
                              maxLines: 4,
                              decoration: InputDecoration(
                                hintText: l10n.addNotes,
                                hintStyle: const TextStyle(color: Color(0xFFADB5BD)),
                                filled: false,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(15),
                                  borderSide: const BorderSide(color: Color(0xFFE9ECEF)),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(15),
                                  borderSide: const BorderSide(color: Color(0xFFE9ECEF)),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 100), // Space for button
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Error: $e')),
        ),
      ),
      bottomSheet: Container(
        padding: const EdgeInsets.all(20),
        color: Colors.transparent,
        child: SizedBox(
          width: double.infinity,
          height: 55,
          child: ElevatedButton(
            onPressed: trackingAction.isLoading
                ? null
                : () async {
                    final user = userAsync.value;
                    if (user == null) return;
                    
                    final entry = LogEntry(
                      userId: user.uid,
                      timestamp: DateTime.now(),
                      type: 'mood',
                      mood: _selectedMood,
                      sleepHours: 0,
                      stressLevel: 0,
                      energyLevel: 5,
                      notes: _notesController.text,
                      tags: _selectedTags,
                    );
                    await trackingNotifier.addLog(entry);
                    if (!context.mounted) return;
                    
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(l10n.moodLogged)),
                    );
                    Navigator.pop(context);
                  },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF5AB4A1),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(25),
              ),
            ),
            child: trackingAction.isLoading
                ? const CircularProgressIndicator(color: Colors.white)
                : Text(
                    l10n.saveMoodLog,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionCard({required String title, required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Color(0xFF495057),
            ),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  String _getMoodLabel(AppLocalizations l10n, String key) {
    switch (key) {
      case 'vSad': return l10n.vSad;
      case 'sad': return l10n.sad;
      case 'neutral': return l10n.neutral;
      case 'happy': return l10n.happy;
      case 'vHappy': return l10n.vHappy;
      default: return key;
    }
  }

  String _getTagLabel(AppLocalizations l10n, String key) {
    switch (key) {
      case 'tagAnxious': return l10n.tagAnxious;
      case 'tagCalm': return l10n.tagCalm;
      case 'tagAngry': return l10n.tagAngry;
      case 'tagEnergetic': return l10n.tagEnergetic;
      case 'tagFocused': return l10n.tagFocused;
      case 'tagConfused': return l10n.tagConfused;
      case 'tagContent': return l10n.tagContent;
      case 'tagTired': return l10n.tagTired;
      case 'tagNormel': return l10n.tagNormal;
      default: return key;
    }
  }
}

class _MoodCard extends StatelessWidget {
  final String emoji;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _MoodCard({
    required this.emoji,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 80,
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFE8F3F1) : Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: isSelected ? const Color(0xFF5AB4A1) : const Color(0xFFE9ECEF),
            width: 1.5,
          ),
        ),
        child: Column(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 32)),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected ? const Color(0xFF5AB4A1) : const Color(0xFF666666),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TagChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _TagChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF5AB4A1) : const Color(0xFFF1F3F5),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            color: isSelected ? Colors.white : const Color(0xFF495057),
          ),
        ),
      ),
    );
  }
}
