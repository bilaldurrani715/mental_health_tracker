import 'package:flutter/material.dart';

class PrivacyPolicyView extends StatelessWidget {
  const PrivacyPolicyView({super.key});

  @override
  Widget build(BuildContext context) {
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
          'Privacy Policy',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _buildPolicySection(
              '1. Data Collection',
              'We collect information you provide directly to us, such as when you create an account, log your mood, or communicate with our AI chatbot. This data is used solely to improve your wellness insights.',
            ),
            const SizedBox(height: 15),
            _buildPolicySection(
              '2. Data Usage',
              'Your health data is private. We do not sell your personal information to third parties. We use anonymized data to improve our algorithms and provide better health recommendations.',
            ),
            const SizedBox(height: 15),
            _buildPolicySection(
              '3. Data Security',
              'We implement industry-standard security measures to protect your data. This includes encryption of sensitive health logs and secure authentication via Firebase.',
            ),
            const SizedBox(height: 15),
            _buildPolicySection(
              '4. Your Rights',
              'You have the right to access, update, or delete your account and associated data at any time through the profile settings.',
            ),
            const SizedBox(height: 30),
            const Text(
              'Last Updated: April 2024',
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildPolicySection(String title, String content) {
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
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 10),
          Text(
            content,
            style: const TextStyle(fontSize: 14, height: 1.5, color: Colors.black87),
          ),
        ],
      ),
    );
  }
}
