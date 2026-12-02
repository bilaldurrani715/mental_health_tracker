import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' hide TextDirection;
import '../l10n/app_localizations.dart';
import '../providers/auth_provider.dart';
import '../providers/tracking_provider.dart';
import '../models/log_entry.dart';

class StressLogView extends ConsumerStatefulWidget {
  const StressLogView({super.key});

  @override
  ConsumerState<StressLogView> createState() => _StressLogViewState();
}

class _StressLogViewState extends ConsumerState<StressLogView> {
  double _stressLevel = 5;
  final List<String> _selectedCauses = [];
  final _notesController = TextEditingController();

  final List<String> _causeKeys = [
    'work',
    'relationships',
    'finance',
    'health',
    'family',
    'schoolEducation',
    'socialSituations',
    'other',
    'its Me',
    'cheak',

  ];

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  void _toggleCause(String causeKey) {
    setState(() {
      if (_selectedCauses.contains(causeKey)) {
        _selectedCauses.remove(causeKey);
      } else {
        _selectedCauses.add(causeKey);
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
                        icon: const Icon(Icons.arrow_back_rounded, size: 20),
                        onPressed: () => Navigator.pop(context),
                      ),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.logStress,
                            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF333333)),
                          ),
                          Text(
                            l10n.logStressSubtitle,
                            style: const TextStyle(fontSize: 14, color: Color(0xFF666666)),
                          ),
                          Consumer(
                            builder: (context, ref, child) {
                              final lastLog = ref.watch(lastStressLogProvider(user.uid));
                              if (lastLog == null) return const SizedBox.shrink();
                              return Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Text(
                                  '${l10n.lastEntry}: ${DateFormat('MMM dd, hh:mm a').format(lastLog.timestamp)}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF5AB4A1),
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
                          // Stress Level Section
                          _buildSectionCard(
                            child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      l10n.stressLevel,
                                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Color(0xFF495057)),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFFFC107),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        '${_stressLevel.toInt()}/10 ${_getStressStatus(l10n, _stressLevel)}',
                                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 20),
                                _CustomStressSlider(
                                  value: _stressLevel,
                                  onChanged: (val) => setState(() => _stressLevel = val),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(l10n.low, style: const TextStyle(fontSize: 12, color: Color(0xFFADB5BD))),
                                    Text(l10n.high, style: const TextStyle(fontSize: 12, color: Color(0xFFADB5BD))),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 15),
                          // Causes Section
                          _buildSectionCard(
                            title: l10n.whatsCausingStress,
                            child: Column(
                              children: _causeKeys.map((key) {
                                final isSelected = _selectedCauses.contains(key);
                                return CheckboxListTile(
                                  value: isSelected,
                                  onChanged: (_) => _toggleCause(key),
                                  title: Text(_getCauseLabel(l10n, key)),
                                  controlAffinity: ListTileControlAffinity.leading,
                                  contentPadding: EdgeInsets.zero,
                                  dense: true,
                                  activeColor: const Color(0xFF007BFF),
                                );
                              }).toList(),
                            ),
                          ),
                          const SizedBox(height: 15),
                          // Notes Section
                          _buildSectionCard(
                            title: l10n.additionalNotesOptional,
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
                          const SizedBox(height: 100),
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
                      type: 'stress',
                      mood: 'Neutral', // Default mood for stress entry
                      sleepHours: 0,
                      stressLevel: _stressLevel.toInt(),
                      energyLevel: 5,
                      notes: _notesController.text,
                      stressCauses: _selectedCauses,
                    );
                    await trackingNotifier.addLog(entry);
                    if (!context.mounted) return;

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(l10n.moodLogged)), // Use appropriate message if available
                    );
                    Navigator.pop(context);
                  },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF5AB4A1),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
            ),
            child: trackingAction.isLoading
                ? const CircularProgressIndicator(color: Colors.white)
                : Text(l10n.saveStressLog, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionCard({String? title, required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null) ...[
            Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFF495057))),
            const SizedBox(height: 12),
          ],
          child,
        ],
      ),
    );
  }

  String _getStressStatus(AppLocalizations l10n, double level) {
    if (level <= 3) return 'Low Stress'; // Localize these if keys exist
    if (level <= 7) return 'Moderate Stress';
    return 'High Stress';
  }

  String _getCauseLabel(AppLocalizations l10n, String key) {
    switch (key) {
      case 'work': return l10n.work;
      case 'relationships': return l10n.relationships;
      case 'finance': return l10n.finance;
      case 'health': return l10n.health;
      case 'family': return l10n.family;
      case 'schoolEducation': return l10n.schoolEducation;
      case 'socialSituations': return l10n.socialSituations;
      case 'other': return l10n.other;
      default: return key;
    }
  }
}

class _CustomStressSlider extends StatelessWidget {
  final double value;
  final ValueChanged<double> onChanged;

  const _CustomStressSlider({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return SliderTheme(
      data: SliderTheme.of(context).copyWith(
        trackHeight: 10,
        activeTrackColor: Colors.transparent,
        inactiveTrackColor: Colors.transparent,
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 12),
        overlayShape: const RoundSliderOverlayShape(overlayRadius: 20),
        thumbColor: Colors.white,
        trackShape: const _GradientSliderTrackShape(),
      ),
      child: Slider(
        value: value,
        min: 1,
        max: 10,
        divisions: 9,
        onChanged: onChanged,
      ),
    );
  }
}

class _GradientSliderTrackShape extends SliderTrackShape {
  const _GradientSliderTrackShape();

  @override
  Rect getPreferredRect({
    required RenderBox parentBox,
    Offset offset = Offset.zero,
    required SliderThemeData sliderTheme,
    bool isEnabled = false,
    bool isDiscrete = false,
  }) {
    final double trackHeight = sliderTheme.trackHeight!;
    final double trackLeft = offset.dx;
    final double trackTop = offset.dy + (parentBox.size.height - trackHeight) / 2;
    final double trackWidth = parentBox.size.width;
    return Rect.fromLTWH(trackLeft, trackTop, trackWidth, trackHeight);
  }

  @override
  void paint(
    PaintingContext context,
    Offset offset, {
    required Animation<double> enableAnimation,
    bool isDiscrete = false,
    bool isEnabled = false,
    required RenderBox parentBox,
    Offset? secondaryOffset,
    required SliderThemeData sliderTheme,
    required TextDirection textDirection,
    required Offset thumbCenter,
  }) {
    final Rect trackRect = getPreferredRect(
      parentBox: parentBox,
      offset: offset,
      sliderTheme: sliderTheme,
      isEnabled: isEnabled,
      isDiscrete: isDiscrete,
    );

    final Paint paint = Paint()..style = PaintingStyle.fill;

    // Background track (grey)
    paint.color = const Color(0xFFE9ECEF);
    context.canvas.drawRRect(RRect.fromRectAndRadius(trackRect, const Radius.circular(5)), paint);

    // Colored track
    // We'll draw 4 segments: Green, Yellow, Orange, Red
    final double segmentWidth = trackRect.width / 4;
    final List<Color> colors = [const Color(0xFF28A745), const Color(0xFFFFC107), const Color(0xFFFD7E14), const Color(0xFFDC3545)];

    for (int i = 0; i < 4; i++) {
      final double left = trackRect.left + (i * segmentWidth);
      final double right = trackRect.left + ((i + 1) * segmentWidth);
      
      // Calculate how much of this segment is "active" based on thumb position
      if (thumbCenter.dx > left) {
        final double segmentActiveRight = thumbCenter.dx.clamp(left, right);
        paint.color = colors[i];
        
        final Radius leftRadius = i == 0 ? const Radius.circular(5) : Radius.zero;
        final Radius rightRadius = segmentActiveRight == right && i == 3 ? const Radius.circular(5) : Radius.zero;

        context.canvas.drawRRect(
          RRect.fromRectAndCorners(
            Rect.fromLTRB(left, trackRect.top, segmentActiveRight, trackRect.bottom),
            topLeft: leftRadius,
            bottomLeft: leftRadius,
            topRight: rightRadius,
            bottomRight: rightRadius,
          ),
          paint,
        );
      }
    }
    
    // Draw thumb shadow for better visibility
    final Paint thumbShadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.1)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
    context.canvas.drawCircle(thumbCenter, 13, thumbShadowPaint);
    
    // The actual thumb is drawn by the slider, but we colored it white in SliderTheme
  }
}
