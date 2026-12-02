import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/specialist.dart';
import '../providers/config_provider.dart';
import 'add_specialist_view.dart';

class ProfessionalConsultationView extends ConsumerStatefulWidget {
  const ProfessionalConsultationView({super.key});

  @override
  ConsumerState<ProfessionalConsultationView> createState() => _ProfessionalConsultationViewState();
}

class _ProfessionalConsultationViewState extends ConsumerState<ProfessionalConsultationView> {
  String? _selectedCategory;

  Future<void> _makePhoneCall(String phoneNumber) async {
    final Uri launchUri = Uri(
      scheme: 'tel',
      path: phoneNumber,
    );
    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri);
    }
  }

  Future<void> _launchWhatsApp(String phoneNumber) async {
    final cleanPhone = phoneNumber.replaceAll(RegExp(r'[^0-9]'), '');
    final Uri whatsappUri = Uri.parse("https://wa.me/$cleanPhone?text=Hello, I'm reaching out from the Mental Health Tracker app.");
    if (await canLaunchUrl(whatsappUri)) {
      await launchUrl(whatsappUri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _launchWebsite(String url) async {
    final Uri uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    const tealColor = Color(0xFF4DB2A2);
    final specialistsAsync = ref.watch(specialistsProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF9F9F9),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.chevron_left, color: Colors.black, size: 30),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Professional Support',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddSpecialistView()),
          );
        },
        backgroundColor: tealColor,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: specialistsAsync.when(
        data: (specialists) {
          final filtered = _selectedCategory == null
              ? specialists
              : specialists.where((s) => s.title.toLowerCase().contains(_selectedCategory!.toLowerCase())).toList();

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Expert Specialists',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const Text(
                  'Connect with certified professionals for guidance',
                  style: TextStyle(fontSize: 14, color: Colors.grey),
                ),
                const SizedBox(height: 20),

                // Support Categories Filter
                const Text(
                  'Filter by Specialty',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.black87),
                ),
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildFilterChip('All', _selectedCategory == null, () {
                        setState(() => _selectedCategory = null);
                      }),
                      const SizedBox(width: 8),
                      _buildFilterChip('Counseling', _selectedCategory == 'Counseling', () {
                        setState(() => _selectedCategory = _selectedCategory == 'Counseling' ? null : 'Counseling');
                      }),
                      const SizedBox(width: 8),
                      _buildFilterChip('Psychiatry', _selectedCategory == 'Psychiatry', () {
                        setState(() => _selectedCategory = _selectedCategory == 'Psychiatry' ? null : 'Psychiatry');
                      }),
                      const SizedBox(width: 8),
                      _buildFilterChip('Therapy', _selectedCategory == 'Therapy', () {
                        setState(() => _selectedCategory = _selectedCategory == 'Therapy' ? null : 'Therapy');
                      }),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                if (filtered.isEmpty)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32.0),
                      child: Column(
                        children: [
                          Icon(Icons.search_off, size: 48, color: Colors.grey.shade400),
                          const SizedBox(height: 12),
                          Text(
                            _selectedCategory != null 
                                ? 'No $_selectedCategory specialists found.' 
                                : 'No specialists available at the moment.',
                            style: const TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  ...filtered.map((specialist) => _buildSpecialistCard(
                    context: context,
                    specialist: specialist,
                  )),

                const SizedBox(height: 32),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }

  Widget _buildFilterChip(String label, bool isSelected, VoidCallback onTap) {
    const tealColor = Color(0xFF4DB2A2);
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? tealColor : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? tealColor : Colors.grey.shade300),
          boxShadow: [
            if (isSelected)
              BoxShadow(
                color: tealColor.withValues(alpha: 0.3),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
          ],
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.black87,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  Widget _buildSpecialistCard({
    required BuildContext context,
    required Specialist specialist,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(16),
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
            children: [
              Container(
                height: 70,
                width: 70,
                decoration: BoxDecoration(color: specialist.imageColor, borderRadius: BorderRadius.circular(15)),
                child: const Icon(Icons.person, color: Colors.white, size: 40),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(specialist.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    Text(specialist.title, style: const TextStyle(color: Colors.grey, fontSize: 13)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.star, color: Colors.amber, size: 14),
                        const SizedBox(width: 4),
                        Text(specialist.rating, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                        const SizedBox(width: 12),
                        Text(specialist.experience, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Divider(height: 1),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildActionButton(
                icon: Icons.phone_in_talk, 
                label: 'Call', 
                color: const Color(0xFF4DB2A2),
                onTap: () => _makePhoneCall(specialist.phoneNumber),
              ),
              if (specialist.whatsappNumber != null && specialist.whatsappNumber!.isNotEmpty)
                _buildActionButton(
                  icon: Icons.message_outlined, 
                  label: 'WhatsApp', 
                  color: const Color(0xFF25D366),
                  onTap: () => _launchWhatsApp(specialist.whatsappNumber!),
                ),
              _buildActionButton(
                icon: Icons.calendar_today, 
                label: 'Book', 
                color: Colors.blue,
                onTap: () => _launchWebsite(specialist.websiteUrl),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({required IconData icon, required String label, required Color color, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 4),
            Text(label, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}
