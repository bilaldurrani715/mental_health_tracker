import 'package:flutter/material.dart';

class Specialist {
  final String name;
  final String title;
  final String experience;
  final String rating;
  final Color imageColor;
  final String phoneNumber;
  final String? whatsappNumber; // Added WhatsApp
  final String websiteUrl;

  Specialist({
    required this.name,
    required this.title,
    required this.experience,
    required this.rating,
    required this.imageColor,
    required this.phoneNumber,
    this.whatsappNumber,
    required this.websiteUrl,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'title': title,
      'experience': experience,
      'rating': rating,
      'imageColorValue': imageColor.toARGB32(),
      'phoneNumber': phoneNumber,
      'whatsappNumber': whatsappNumber,
      'websiteUrl': websiteUrl,
    };
  }

  factory Specialist.fromMap(String id, Map<String, dynamic> map) {
    return Specialist(
      name: map['name'] ?? 'Unknown Specialist',
      title: map['title'] ?? 'Specialist',
      experience: map['experience'] ?? 'Varying exp.',
      rating: map['rating'] ?? '4.5',
      imageColor: Color(map['imageColorValue'] ?? Colors.teal.toARGB32()),
      phoneNumber: map['phoneNumber'] ?? '',
      whatsappNumber: map['whatsappNumber'],
      websiteUrl: map['websiteUrl'] ?? '',
    );
  }
}


// Dummy data removed. Specialists are now managed via Firebase Console.
