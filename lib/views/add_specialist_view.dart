import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/specialist.dart';

class AddSpecialistView extends StatefulWidget {
  const AddSpecialistView({super.key});

  @override
  State<AddSpecialistView> createState() => _AddSpecialistViewState();
}

class _AddSpecialistViewState extends State<AddSpecialistView> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _titleController = TextEditingController();
  final _experienceController = TextEditingController();
  final _ratingController = TextEditingController(text: '4.8');
  final _phoneController = TextEditingController();
  final _whatsappController = TextEditingController();
  final _websiteController = TextEditingController();
  
  Color _selectedColor = const Color(0xFF4DB2A2);
  bool _isLoading = false;

  final List<Color> _colorOptions = [
    const Color(0xFF4DB2A2), // Teal
    Colors.purple.shade200,
    Colors.orange.shade200,
    Colors.blue.shade200,
    Colors.pink.shade200,
  ];

  Future<void> _saveSpecialist() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final specialist = Specialist(
        name: _nameController.text.trim(),
        title: _titleController.text.trim(),
        experience: _experienceController.text.trim(),
        rating: _ratingController.text.trim(),
        imageColor: _selectedColor,
        phoneNumber: _phoneController.text.trim(),
        whatsappNumber: _whatsappController.text.trim().isNotEmpty 
            ? _whatsappController.text.trim() 
            : null,
        websiteUrl: _websiteController.text.trim(),
      );

      await FirebaseFirestore.instance
          .collection('specialists')
          .add(specialist.toMap());

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Specialist added successfully!')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error adding specialist: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F9F9),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Add New Specialist', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator())
        : SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionTitle('Basic Information'),
                  _buildTextField(_nameController, 'Full Name', 'e.g. Dr. Jane Smith', Icons.person),
                  _buildTextField(_titleController, 'Title/Specialty', 'e.g. Clinical Psychologist', Icons.work),
                  Row(
                    children: [
                      Expanded(child: _buildTextField(_experienceController, 'Experience', 'e.g. 10 years exp.', Icons.history)),
                      const SizedBox(width: 16),
                      Expanded(child: _buildTextField(_ratingController, 'Rating', '4.8', Icons.star, keyboardType: TextInputType.number)),
                    ],
                  ),
                  
                  const SizedBox(height: 24),
                  _buildSectionTitle('Contact Details'),
                  _buildTextField(_phoneController, 'Phone Number', '+923001234567', Icons.phone, keyboardType: TextInputType.phone, 
                    validator: (val) {
                      if (val == null || val.isEmpty) return 'Required';
                      if (!RegExp(r'^\+?[0-9]{10,15}$').hasMatch(val.replaceAll(' ', ''))) return 'Invalid format';
                      return null;
                    }
                  ),
                  _buildTextField(_whatsappController, 'WhatsApp Number (Optional)', '923001234567', Icons.message, keyboardType: TextInputType.phone,
                    validator: (val) {
                      if (val != null && val.isNotEmpty) {
                        if (!RegExp(r'^[0-9]{10,15}$').hasMatch(val.replaceAll(' ', ''))) return 'Numbers only, no +';
                      }
                      return null;
                    }
                  ),
                  _buildTextField(_websiteController, 'Website/Booking URL', 'https://...', Icons.language, keyboardType: TextInputType.url,
                    validator: (val) {
                      if (val == null || val.isEmpty) return 'Required';
                      if (!val.startsWith('http')) return 'Must start with http:// or https://';
                      return null;
                    }
                  ),

                  const SizedBox(height: 24),
                  _buildSectionTitle('Visual Style'),
                  _buildColorPicker(),

                  const SizedBox(height: 40),
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      onPressed: _saveSpecialist,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF4DB2A2),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                        elevation: 0,
                      ),
                      child: const Text('Add Specialist', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
          ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.grey)),
    );
  }

  Widget _buildTextField(
    TextEditingController controller, 
    String label, 
    String hint, 
    IconData icon, 
    {TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator}
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        validator: validator ?? (value) => (value == null || value.isEmpty) && label != 'WhatsApp Number (Optional)' ? 'Required' : null,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          prefixIcon: Icon(icon, color: Colors.grey, size: 20),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          labelStyle: const TextStyle(fontSize: 13, color: Colors.grey),
        ),
      ),
    );
  }

  Widget _buildColorPicker() {
    return Row(
      children: _colorOptions.map((color) {
        final isSelected = _selectedColor == color;
        return GestureDetector(
          onTap: () => setState(() => _selectedColor = color),
          child: Container(
            margin: const EdgeInsets.only(right: 12),
            height: 40,
            width: 40,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: isSelected ? Border.all(color: Colors.black, width: 2) : null,
              boxShadow: isSelected ? [BoxShadow(color: color.withValues(alpha: 0.4), blurRadius: 8, offset: const Offset(0, 4))] : null,
            ),
            child: isSelected ? const Icon(Icons.check, color: Colors.white, size: 20) : null,
          ),
        );
      }).toList(),
    );
  }
}
