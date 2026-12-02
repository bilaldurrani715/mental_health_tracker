import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../services/ai_service.dart';
import '../providers/tracking_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/locale_provider.dart';
import '../models/chat_message.dart';
import '../providers/config_provider.dart';

// Chat state model
class ChatState {
  final List<ChatMessage> messages;
  final bool isLoading;
  final String? error;
  final bool isCrisisTriggered;

  ChatState({
    required this.messages, 
    this.isLoading = false, 
    this.error,
    this.isCrisisTriggered = false,
  });

  ChatState copyWith({
    List<ChatMessage>? messages, 
    bool? isLoading, 
    String? error,
    bool? isCrisisTriggered,
  }) {
    return ChatState(
      messages: messages ?? this.messages,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
      isCrisisTriggered: isCrisisTriggered ?? this.isCrisisTriggered,
    );
  }
}

class ChatNotifier extends StateNotifier<ChatState> {
  final AiService _aiService;
  final Ref _ref;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  String get _todayStr => DateFormat('yyyy-MM-dd').format(DateTime.now());

  ChatNotifier(this._aiService, this._ref) : super(ChatState(messages: [])) {
    _loadDailyChat();
  }

  void resetCrisisFlag() {
    state = state.copyWith(isCrisisTriggered: false);
  }

  Future<void> _loadDailyChat() async {
    state = state.copyWith(isLoading: true);
    final user = _ref.read(authStateProvider).value;
    if (user == null) {
      state = state.copyWith(isLoading: false);
      return;
    }

    try {
      // 1. Load messages for today
      final querySnapshot = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('daily_chats')
          .doc(_todayStr)
          .collection('messages')
          .orderBy('timestamp', descending: false)
          .get();

      final messages = querySnapshot.docs
          .map((doc) => ChatMessage.fromMap(doc.data(), doc.id))
          .toList();

      if (messages.isEmpty) {
        // Add welcome message if new day
        messages.add(ChatMessage(
          text: "Hello! I am your AI assistant. How can I help you today?",
          isBot: true,
          timestamp: DateTime.now(),
          userId: user.uid,
        ));
      }

      state = ChatState(messages: messages, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: "Failed to load chat history");
    }
  }

  Future<void> sendMessage(String text) async {
    final user = _ref.read(authStateProvider).value;
    if (user == null) return;

    final userMsg = ChatMessage(
      text: text, 
      isBot: false, 
      timestamp: DateTime.now(), 
      userId: user.uid
    );
    
    // Save to Firestore optimistically
    _saveMessage(userMsg);

    state = state.copyWith(
      messages: [...state.messages, userMsg],
      isLoading: true,
    );

    try {
      final logs = await _ref.read(logsStreamProvider(user.uid).future);
      final languageCode = _ref.read(localeProvider).languageCode;
      
      // Fetch dynamic emergency number from config doc
      final config = _ref.read(configProvider).value;
      final emergencyNum = config?['emergencyNumber'] as String?;
      
      // Fetch summary from yesterday or previous sessions for continuity
      final previousSummary = await _getPreviousSummary(user.uid);
      
      final response = await _aiService.getChatResponse(
        message: text,
        logs: logs,
        languageCode: languageCode,
        history: state.messages.take(10).toList(), // Limit history for prompt
        previousSummary: previousSummary,
        emergencyNumber: emergencyNum,
      );
      
      final botMsg = ChatMessage(
        text: response.text, 
        isBot: true, 
        timestamp: DateTime.now(), 
        userId: user.uid
      );
      
      _saveMessage(botMsg);

      state = state.copyWith(
        messages: [...state.messages, botMsg],
        isLoading: false,
        isCrisisTriggered: response.isCrisis,
      );

      // Periodically update summary (e.g. after every 5 messages)
      if (state.messages.length % 5 == 0) {
        _updateDailySummary(user.uid, languageCode);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: "Failed to get AI response");
    }
  }

  Future<void> _saveMessage(ChatMessage msg) async {
    final user = _ref.read(authStateProvider).value;
    if (user == null) return;

    await _firestore
        .collection('users')
        .doc(user.uid)
        .collection('daily_chats')
        .doc(_todayStr)
        .collection('messages')
        .add(msg.toMap());

    // Update session metadata
    await _firestore
        .collection('users')
        .doc(user.uid)
        .collection('daily_chats')
        .doc(_todayStr)
        .set({
          'date': _todayStr,
          'lastMessage': msg.text,
          'lastUpdated': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
  }

  Future<String?> _getPreviousSummary(String uid) async {
    try {
      final querySnapshot = await _firestore
          .collection('users')
          .doc(uid)
          .collection('daily_chats')
          .where('date', isLessThan: _todayStr)
          .orderBy('date', descending: true)
          .limit(1)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        return querySnapshot.docs.first.data()['summary'];
      }
    } catch (e) {
      debugPrint("Summary fetch error: $e");
    }
    return null;
  }

  Future<void> _updateDailySummary(String uid, String languageCode) async {
    final summary = await _aiService.generateSummary(state.messages, languageCode);
    if (summary != null) {
      await _firestore
          .collection('users')
          .doc(uid)
          .collection('daily_chats')
          .doc(_todayStr)
          .update({'summary': summary});
    }
  }
}

final aiServiceProvider = Provider<AiService>((ref) => AiService());

final chatProvider = StateNotifierProvider<ChatNotifier, ChatState>((ref) {
  return ChatNotifier(ref.watch(aiServiceProvider), ref);
});
