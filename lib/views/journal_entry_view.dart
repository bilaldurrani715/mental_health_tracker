import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../l10n/app_localizations.dart';
import '../providers/auth_provider.dart';
import '../providers/journal_provider.dart';
import '../models/journal_entry.dart';

class JournalEntryView extends ConsumerStatefulWidget {
  const JournalEntryView({super.key});

  @override
  ConsumerState<JournalEntryView> createState() => _JournalEntryViewState();
}

class _JournalEntryViewState extends ConsumerState<JournalEntryView> {
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  String? _editingEntryId;
  bool _isInitialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isInitialized) {
      final arg = ModalRoute.of(context)?.settings.arguments;
      if (arg is JournalEntry) {
        _titleController.text = arg.title;
        _contentController.text = arg.content;
        _selectedDate = arg.timestamp;
        _editingEntryId = arg.id;
      }
      _isInitialized = true;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final userAsync = ref.watch(authStateProvider);
    final journalAction = ref.watch(journalActionProvider);
    final journalNotifier = ref.read(journalActionProvider.notifier);
    const tealColor = Color(0xFF5AB4A1);
    final isEditing = _editingEntryId != null;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Column(
            children: [
              const SizedBox(height: 10),
              // Same Header as List
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios, size: 20),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.journal,
                          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF333333)),
                        ),
                        Text(
                          l10n.journalSubtitle,
                          style: const TextStyle(fontSize: 14, color: Color(0xFF666666)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 25),
              
              // New Entry Card
              Expanded(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [
                      BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 4)),
                    ],
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              isEditing ? l10n.editEntry : l10n.newEntry,
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF333333)),
                            ),
                            IconButton(
                              icon: const Icon(Icons.close, size: 20, color: Color(0xFFADB5BD)),
                              onPressed: () => Navigator.pop(context),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        
                        // Date Field
                        _buildLabel(l10n.date),
                        const SizedBox(height: 8),
                        GestureDetector(
                          onTap: () => _selectDate(context),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            decoration: BoxDecoration(
                              border: Border.all(color: const Color(0xFFE9ECEF)),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              children: [
                                Text(
                                  DateFormat('MMMM dd, yyyy').format(_selectedDate),
                                  style: const TextStyle(color: Color(0xFF495057)),
                                ),
                                const Spacer(),
                                const Icon(Icons.calendar_today_outlined, size: 16, color: Color(0xFFADB5BD)),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        
                        // Title Field
                        _buildLabel(l10n.title),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _titleController,
                          decoration: _inputDecoration(l10n.title),
                        ),
                        const SizedBox(height: 20),
                        
                        // Content Field
                        _buildLabel(l10n.content),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _contentController,
                          maxLines: 10,
                          decoration: _inputDecoration(l10n.content),
                        ),
                        const SizedBox(height: 30),
                        
                        // Action Buttons
                        Row(
                          children: [
                            Expanded(
                              flex: 2,
                              child: ElevatedButton(
                                onPressed: journalAction.isLoading
                                    ? null
                                    : () async {
                                        final user = userAsync.value;
                                        if (user == null || _titleController.text.isEmpty || _contentController.text.isEmpty) return;

                                        final entry = JournalEntry(
                                          id: _editingEntryId,
                                          userId: user.uid,
                                          title: _titleController.text,
                                          content: _contentController.text,
                                          timestamp: _selectedDate,
                                        );
                                        await journalNotifier.saveEntry(entry);
                                        if (!context.mounted) return;
                                        Navigator.pop(context);
                                      },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: tealColor,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                  minimumSize: const Size(0, 50),
                                ),
                                child: journalAction.isLoading
                                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                                    : Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          const Icon(Icons.check, size: 18),
                                          const SizedBox(width: 8),
                                          Text(isEditing ? l10n.updateEntry : l10n.saveEntry, style: const TextStyle(fontWeight: FontWeight.bold)),
                                        ],
                                      ),
                              ),
                            ),
                            const SizedBox(width: 15),
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () => Navigator.pop(context),
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(vertical: 15),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                  side: const BorderSide(color: Color(0xFFE9ECEF)),
                                ),
                                child: Text(l10n.cancel, style: const TextStyle(color: Color(0xFF666666), fontWeight: FontWeight.bold)),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF495057)),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFFADB5BD)),
      filled: false,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFE9ECEF)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFE9ECEF)),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    );
  }
}
