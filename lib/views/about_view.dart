import 'package:flutter/material.dart';

class AboutView extends StatelessWidget {
  const AboutView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeTeal = const Color(0xFF4DB2A2);
    final bgColor = const Color(0xFFF8F9FA);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'About',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // App Info Card
            _buildAboutCard(
              title: 'Mental Health Tracker',
              subtitle: 'Version 1.0.0',
              content: 'Your companion for emotional well-being. We help you track your mood, manage stress, and stay connected with professional support anytime, anywhere.',
              icon: Icons.spa,
              iconColor: themeTeal,
            ),
            
            const SizedBox(height: 15),
            
            // Mission Card
            _buildAboutCard(
              title: 'Our Mission',
              content: 'Our mission is to make mental health support accessible, affordable, and actionable for everyone through innovative AI technology and data-driven insights.',
            ),
            
            const SizedBox(height: 15),
            
            // Features Card
            _buildAboutCard(
              title: 'Key Features',
              content: '• Daily Mood & Sleep Tracking\n• AI-Powered Wellness Chatbot\n• Personalized Health Reports\n• Direct professional consultations',
            ),
            
            const SizedBox(height: 15),
            
            // Support Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Contact Support', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 20),
                  _buildContactItem(Icons.email_outlined, 'support@mentalhealth.com'),
                  const SizedBox(height: 12),
                  _buildContactItem(Icons.phone_outlined, '+1 (555) 000-1234'),
                  const SizedBox(height: 12),
                  _buildContactItem(Icons.location_on_outlined, '123 Wellness Way, NY 10001'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAboutCard({required String title, String? subtitle, required String content, IconData? icon, Color? iconColor}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (icon != null) ...[
                Icon(icon, color: iconColor, size: 30),
                const SizedBox(width: 15),
              ],
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                  if (subtitle != null) Text(subtitle, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 15),
          Text(
            content,
            style: const TextStyle(fontSize: 14, height: 1.6, color: Colors.black87),
          ),
        ],
      ),
    );
  }

  Widget _buildContactItem(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.grey),
        const SizedBox(width: 15),
        Text(text, style: const TextStyle(fontSize: 14, color: Colors.black54)),
      ],
    );
  }
}
