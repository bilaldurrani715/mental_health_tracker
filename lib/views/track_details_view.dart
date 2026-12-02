import 'dart:async';
import 'package:flutter/material.dart';

enum BreathingPhase { idle, inhale, hold, exhale }

class TrackDetailsView extends StatefulWidget {
  const TrackDetailsView({super.key});

  @override
  State<TrackDetailsView> createState() => _TrackDetailsViewState();
}

class _TrackDetailsViewState extends State<TrackDetailsView> with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _scaleAnimation;

  BreathingPhase _currentPhase = BreathingPhase.idle;
  int _secondsRemaining = 4;
  int _completedCycles = 0;
  final int _targetCycles = 4;
  Timer? _timer;
  bool _isRunning = false;

  static const Color tealColor = Color(0xFF4DB2A2);
  static const Color purpleColor = Color(0xFF9B51E0);
  static const Color blueColor = Color(0xFF4A90E2);

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );

    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.25).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _animController.dispose();
    super.dispose();
  }

  void _startBreathing() {
    setState(() {
      _isRunning = true;
      _completedCycles = 0;
    });
    _beginInhale();
  }

  void _stopBreathing() {
    _timer?.cancel();
    _animController.stop();
    setState(() {
      _isRunning = false;
      _currentPhase = BreathingPhase.idle;
      _secondsRemaining = 4;
    });
  }

  void _beginInhale() {
    if (!mounted || !_isRunning) return;
    setState(() {
      _currentPhase = BreathingPhase.inhale;
      _secondsRemaining = 4;
    });

    _animController.duration = const Duration(seconds: 4);
    _animController.forward(from: 0.0);

    _startCountdown(4, onDone: _beginHold);
  }

  void _beginHold() {
    if (!mounted || !_isRunning) return;
    setState(() {
      _currentPhase = BreathingPhase.hold;
      _secondsRemaining = 7;
    });

    _startCountdown(7, onDone: _beginExhale);
  }

  void _beginExhale() {
    if (!mounted || !_isRunning) return;
    setState(() {
      _currentPhase = BreathingPhase.exhale;
      _secondsRemaining = 8;
    });

    _animController.duration = const Duration(seconds: 8);
    _animController.reverse(from: 1.0);

    _startCountdown(8, onDone: () {
      setState(() {
        _completedCycles++;
      });

      if (_completedCycles >= _targetCycles) {
        _onCompleted();
      } else {
        _beginInhale();
      }
    });
  }

  void _startCountdown(int seconds, {required VoidCallback onDone}) {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted || !_isRunning) {
        timer.cancel();
        return;
      }
      setState(() {
        if (_secondsRemaining > 1) {
          _secondsRemaining--;
        } else {
          timer.cancel();
          onDone();
        }
      });
    });
  }

  void _onCompleted() {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
      _currentPhase = BreathingPhase.idle;
    });

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.check_circle, color: tealColor),
            SizedBox(width: 8),
            Text('Session Complete'),
          ],
        ),
        content: const Text(
          'Great job! Taking intentional breaths calms your nervous system and reduces cortisol.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Color _getPhaseColor() {
    switch (_currentPhase) {
      case BreathingPhase.inhale:
        return tealColor;
      case BreathingPhase.hold:
        return purpleColor;
      case BreathingPhase.exhale:
        return blueColor;
      case BreathingPhase.idle:
        return tealColor;
    }
  }

  String _getPhaseTitle() {
    switch (_currentPhase) {
      case BreathingPhase.inhale:
        return 'Inhale deeply...';
      case BreathingPhase.hold:
        return 'Hold breath...';
      case BreathingPhase.exhale:
        return 'Exhale slowly...';
      case BreathingPhase.idle:
        return '4-7-8 Breathing';
    }
  }

  String _getPhaseDescription() {
    switch (_currentPhase) {
      case BreathingPhase.inhale:
        return 'Breathe in quietly through your nose';
      case BreathingPhase.hold:
        return 'Keep your breath held gently';
      case BreathingPhase.exhale:
        return 'Release air steadily through your mouth';
      case BreathingPhase.idle:
        return 'Simple, clinically-proven technique to rapidly reduce stress and restore calm.';
    }
  }

  @override
  Widget build(BuildContext context) {
    final activeColor = _getPhaseColor();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.chevron_left, color: Colors.black, size: 30),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Deep Breathing Exercise',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: Column(
            children: [
              // Badge and tags
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: activeColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      _isRunning ? 'CYCLE ${_completedCycles + 1} OF $_targetCycles' : 'STRESS RELIEF',
                      style: TextStyle(color: activeColor, fontWeight: FontWeight.bold, fontSize: 12),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Icon(Icons.timer_outlined, size: 16, color: Colors.grey),
                  const SizedBox(width: 4),
                  const Text('4-7-8 Technique', style: TextStyle(color: Colors.grey, fontSize: 13)),
                ],
              ),
              const SizedBox(height: 24),

              // Title and instructions
              Text(
                _getPhaseTitle(),
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: activeColor),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                _getPhaseDescription(),
                style: const TextStyle(fontSize: 14, color: Colors.grey, height: 1.4),
                textAlign: TextAlign.center,
              ),

              const Spacer(),

              // Animated Breathing Circle
              AnimatedBuilder(
                animation: _scaleAnimation,
                builder: (context, child) {
                  final scale = _isRunning ? _scaleAnimation.value : 1.0;
                  return Transform.scale(
                    scale: scale,
                    child: Container(
                      width: 200,
                      height: 200,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            activeColor.withValues(alpha: 0.25),
                            activeColor.withValues(alpha: 0.08),
                            Colors.transparent,
                          ],
                          stops: const [0.4, 0.7, 1.0],
                        ),
                      ),
                      child: Center(
                        child: Container(
                          width: 130,
                          height: 130,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: activeColor,
                            boxShadow: [
                              BoxShadow(
                                color: activeColor.withValues(alpha: 0.35),
                                blurRadius: 20,
                                spreadRadius: 5,
                              ),
                            ],
                          ),
                          child: Center(
                            child: _isRunning
                                ? Text(
                                    '$_secondsRemaining',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 48,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  )
                                : const Icon(Icons.air, color: Colors.white, size: 55),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),

              const Spacer(),

              // Bottom Control Button
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton.icon(
                  onPressed: _isRunning ? _stopBreathing : _startBreathing,
                  icon: Icon(_isRunning ? Icons.stop : Icons.play_arrow),
                  label: Text(
                    _isRunning ? 'End Session' : 'Start Breathing Exercise',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _isRunning ? Colors.redAccent : tealColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                    elevation: 2,
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
