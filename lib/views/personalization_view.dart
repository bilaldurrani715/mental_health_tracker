import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../providers/auth_provider.dart';
import '../widgets/custom_widgets.dart';

class PersonalizationView extends ConsumerStatefulWidget {
  const PersonalizationView({super.key});

  @override
  ConsumerState<PersonalizationView> createState() => _PersonalizationViewState();
}

class _PersonalizationViewState extends ConsumerState<PersonalizationView> {
  String? _selectedAge;
  String _selectedGender = 'Male';
  double _stressLevel = 5.0;
  double _sleepHours = 7.5;
  final Set<String> _selectedFocus = {'Reduce Stress'};
  bool _isLoading = false;


  final List<String> _genders = ['Male', 'Female', 'Other', 'Prefer not to say'];
  final List<String> _focusAreas = [
    'Reduce Stress',
    'Better Sleep',
    'Mindfulness',
    'Boost Energy',
    'Emotional Balance',
    'Self Care'
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F9F9),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: const Color(0xFF4DB2A2).withValues(alpha: 0.1),
                    child: IconButton(
                      icon: const Icon(Icons.chevron_left, color: Color(0xFF4DB2A2)),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              const Text(
                "Let's personalize your experience",
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF4DB2A2),
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                "This helps us tailor insights just for you. You can skip anything.",
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Icon(Icons.lock_outline, size: 16, color: Color(0xFF4DB2A2)),
                  const SizedBox(width: 8),
                  const Text(
                    "Your data is private & secure",
                    style: TextStyle(fontSize: 12, color: Color(0xFF4DB2A2)),
                  ),
                ],
              ),

              const SizedBox(height: 32),

              // Personal Information Section
              _buildSectionCard(
                title: "Personal Information",
                children: [
                  const Text("Age (Optional)", style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        isExpanded: true,
                        hint: const Text("Select age (optional)", style: TextStyle(color: Colors.grey)),
                        value: _selectedAge,
                        items: List.generate(80, (i) => (i + 15).toString()).map((age) {
                          return DropdownMenuItem(value: age, child: Text(age));
                        }).toList(),
                        onChanged: (val) => setState(() => _selectedAge = val),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text("Used only for insights", style: TextStyle(fontSize: 10, color: Colors.grey)),
                  const SizedBox(height: 20),
                  const Text("Gender (Optional)", style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: _genders.map((gender) => _buildChoiceChip(gender, _selectedGender == gender, (val) {
                      if (val) setState(() => _selectedGender = gender);
                    })).toList(),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Mental Health Baseline Section
              _buildSectionCard(
                title: "Mental Health Baseline",
                children: [
                  const Text("Stress Level Baseline", style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 20),
                  SliderTheme(
                    data: SliderThemeData(
                      activeTrackColor: const Color(0xFF4DB2A2),
                      inactiveTrackColor: const Color(0xFF9B51E0).withValues(alpha: 0.2),
                      thumbColor: const Color(0xFF4DB2A2),
                      overlayColor: const Color(0xFF4DB2A2).withValues(alpha: 0.2),
                      trackHeight: 8,
                      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 12),
                    ),
                    child: Slider(
                      value: _stressLevel,
                      min: 0,
                      max: 10,
                      onChanged: (val) => setState(() => _stressLevel = val),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildIndicator("Calm", "😊"),
                      _buildIndicator("Mild", "😐"),
                      _buildIndicator("Stressed", "😟"),
                      _buildIndicator("V.Stressed", "😰"),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const Center(
                    child: Text(
                      "There's no right or wrong answer",
                      style: TextStyle(color: Colors.grey, fontSize: 10),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text("Sleep Hours Baseline", style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildCounterButton(Icons.remove, () => setState(() => _sleepHours = _sleepHours > 0 ? _sleepHours - 0.5 : 0)),
                      const SizedBox(width: 32),
                      Column(
                        children: [
                          Text(
                            _sleepHours.toStringAsFixed(1),
                            style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                          ),
                          const Text("hours", style: TextStyle(color: Colors.grey)),
                        ],
                      ),
                      const SizedBox(width: 32),
                      _buildCounterButton(Icons.add, () => setState(() => _sleepHours = _sleepHours < 24 ? _sleepHours + 0.5 : 24)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Center(child: Text("Average sleep per night", style: TextStyle(fontSize: 10, color: Colors.grey))),
                ],
              ),

              const SizedBox(height: 24),

              // Focus Section
              _buildSectionCard(
                title: "What would you like to focus on?",
                children: [
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: _focusAreas.map((focus) {
                      final isSelected = _selectedFocus.contains(focus);
                      return _buildChoiceChip(focus, isSelected, (val) {
                        setState(() {
                          if (val) {
                            _selectedFocus.add(focus);
                          } else {
                            _selectedFocus.remove(focus);
                          }
                        });
                      });
                    }).toList(),
                  ),
                ],
              ),

              const SizedBox(height: 40),

              // Action Bar
              PrimaryPillButton(
                title: 'Continue',
                isLoading: _isLoading,
                onPressed: _savePersonalization,
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _savePersonalization() async {
    setState(() => _isLoading = true);
    try {
      final user = ref.read(authStateProvider).value;
      final prefs = await SharedPreferences.getInstance();

      // Save locally
      if (_selectedAge != null) {
        await prefs.setString('user_age', _selectedAge!);
      }
      await prefs.setString('user_gender', _selectedGender);
      await prefs.setDouble('user_baseline_stress', _stressLevel);
      await prefs.setDouble('user_baseline_sleep', _sleepHours);
      await prefs.setStringList('user_focus_areas', _selectedFocus.toList());
      await prefs.setBool('has_personalized', true);

      // Save to Firestore if user is authenticated
      if (user != null) {
        await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
          'age': _selectedAge,
          'gender': _selectedGender,
          'baselineStress': _stressLevel,
          'baselineSleep': _sleepHours,
          'focusAreas': _selectedFocus.toList(),
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      }

      if (mounted) {
        Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false);
      }
    } catch (e) {
      debugPrint('Error saving personalization: $e');
      if (mounted) {
        Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false);
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Widget _buildSectionCard({required String title, required List<Widget> children}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
          ),
          const SizedBox(height: 20),
          ...children,
        ],
      ),
    );
  }

  Widget _buildChoiceChip(String label, bool selected, ValueChanged<bool> onSelected) {
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: onSelected,
      backgroundColor: Colors.white,
      selectedColor: const Color(0xFF4DB2A2).withValues(alpha: 0.1),
      checkmarkColor: const Color(0xFF4DB2A2),
      labelStyle: TextStyle(
        color: selected ? const Color(0xFF4DB2A2) : Colors.black54,
        fontWeight: selected ? FontWeight.bold : FontWeight.normal,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: selected ? const Color(0xFF4DB2A2) : Colors.grey.shade200,
        ),
      ),
    );
  }

  Widget _buildCounterButton(IconData icon, VoidCallback onPressed) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(15),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFF4DB2A2).withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Icon(icon, color: const Color(0xFF4DB2A2)),
      ),
    );
  }

  Widget _buildIndicator(String label, String emoji) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey)),
        const SizedBox(height: 4),
        Text(emoji, style: const TextStyle(fontSize: 16)),
      ],
    );
  }
}
