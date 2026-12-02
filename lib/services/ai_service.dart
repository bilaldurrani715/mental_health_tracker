import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
// import 'package:google_generative_ai/google_generative_ai.dart';
import '../models/log_entry.dart';
import '../models/chat_message.dart';
import '../config/app_config.dart';

class AiResponse {
  final String text;
  final bool isCrisis;

  AiResponse({
    required this.text,
    this.isCrisis = false,
  });
}

class AiService {
  // Commented out Gemini model for now
  // final GenerativeModel _model;

  AiService();
  /* 
  AiService()
    : _model = GenerativeModel(
        model: 'gemini-2.0-flash', 
        apiKey: AppConfig.geminiApiKey,
      );
  */

  // Crisis detection keywords and phrases
  static const List<String> _crisisKeywords = [
    // English
    'suicide', 'kill myself', 'kill my self', 'hurt myself', 'hurt my self', 
    'end it all', 'end my life', 'better off dead', 'dying', 'die',
    'self harm', 'self-harm', 'cutting', 'pills', 'death', 'help me now',
    'take my life', 'want to die', 'don\'t want to live', 'not worth living',
    
    // Urdu
    'خودکشی', 'مرنا', 'ختم کرنا', 'نقصان پہنچانا', 'زندگی ختم',
    
    // Pashto
    'ځان وژنه', 'وژل', 'بندول', 'ژوند ختمول'
  ];

  bool _isCrisis(String message) {
    // Normalize string: lowercase and collapse multiple spaces to a single space
    final normalized = message.toLowerCase().replaceAll(RegExp(r'\s+'), ' ').trim();
    return _crisisKeywords.any((keyword) => normalized.contains(keyword));
  }

  Future<AiResponse> getChatResponse({
    required String message,
    required List<LogEntry> logs,
    required String languageCode,
    List<ChatMessage> history = const [],
    String? previousSummary,
    bool isEmergencySession = false,
    String? emergencyNumber, // Dynamic number
  }) async {
    // 1. Check for Crisis Keywords (Safety Guardrail)
    if (_isCrisis(message)) {
      final helpNum = emergencyNumber ?? "1166";
      String responseText;
      if (languageCode == 'ur') {
        responseText = "اگر آپ خود کو مغلوب محسوس کر رہے ہیں یا فوری خطرے میں ہیں، تو براہ کرم کسی پیشہ ور ہیلپ لائن سے رابطہ کریں۔ پاکستان میں، آپ $helpNum پر کال کر سکتے ہیں۔";
      } else if (languageCode == 'ps') {
        responseText = "که تاسو د ستړیا احساس کوئ یا په سمدستي خطر کې یاست، مهرباني وکړئ د مسلکي مرستې لاین ته ورشئ. په پاکستان کې، تاسو کولی شئ $helpNum ته زنګ ووهئ.";
      } else {
        responseText = "If you are feeling overwhelmed or in immediate danger, please reach out to a professional helpline. In Pakistan, you can call $helpNum.";
      }
      
      return AiResponse(text: responseText, isCrisis: true);
    }

    try {
      // Create context string from latest logs
      String wellnessContext = "";
      if (logs.isNotEmpty) {
        final latestLogs = logs.take(5);
        wellnessContext = "User's recent wellness data:\n";
        for (var log in latestLogs) {
          wellnessContext +=
              "- Date: ${log.timestamp}, Mood: ${log.mood}, Stress: ${log.stressLevel}/10, Sleep: ${log.sleepHours}h\n";
        }
      }

      String historyContext = "";
      if (history.isNotEmpty) {
        historyContext = "\nRecent messages from TODAY's conversation:\n";
        for (var msg in history.take(10)) {
          historyContext += "${msg.isBot ? 'Bot' : 'User'}: ${msg.text}\n";
        }
      }

      String summaryContext = "";
      if (previousSummary != null && previousSummary.isNotEmpty) {
        summaryContext = "\nSummary of previous conversations: $previousSummary\n";
      }

      if (AppConfig.useGemini) {
        return await _getGeminiResponse(
          message: message,
          wellnessContext: wellnessContext,
          summaryContext: summaryContext,
          history: history,
          languageCode: languageCode,
        );
      } else if (AppConfig.useTogetherAi) {
        return await _getTogetherAiResponse(
          message: message,
          wellnessContext: wellnessContext,
          summaryContext: summaryContext,
          historyContext: historyContext,
          languageCode: languageCode,
        );
      } else if (AppConfig.useLongCat) {
        return await _getLongCatResponse(
          message: message,
          wellnessContext: wellnessContext,
          summaryContext: summaryContext,
          historyContext: historyContext,
          languageCode: languageCode,
        );
      } else {
        return AiResponse(text: "No AI service is currently configured.", isCrisis: false);
      }
    } catch (e) {
      debugPrint("AI Error: $e");
      String errorMsg = "I'm having trouble connecting to my brain (AI service).";
      if (e.toString().contains("quota") || e.toString().contains("429")) {
        errorMsg = "AI limit reached (free tier). Please try again later or reach out to our specialists.";
      } else if (e.toString().contains("503") || e.toString().contains("demand") || e.toString().contains("overloaded")) {
        errorMsg = "The AI server is currently under high demand. Please try again in a few moments.";
      } else if (e.toString().contains("not found") || e.toString().contains("404")) {
        errorMsg = "AI model configuration error. Please inform technical support.";
      } else if (e.toString().contains("invalid") || e.toString().contains("API key") || e.toString().contains("401") || e.toString().contains("403")) {
        errorMsg = "AI authentication error. Please check the API key.";
      } else if (e.toString().contains("SocketException") || e.toString().contains("Failed host lookup")) {
        errorMsg = "Unable to connect. Please check your internet connection and try again.";
      }
      return AiResponse(text: errorMsg, isCrisis: false);
    }
  }

  Future<String?> generateSummary(List<ChatMessage> messages, String languageCode) async {
    if (messages.isEmpty) return null;
    
    try {
      String conversationText = "";
      for (var msg in messages) {
        conversationText += "${msg.isBot ? 'Bot' : 'User'}: ${msg.text}\n";
      }

      if (AppConfig.useGemini) {
        return await _getGeminiSummary(conversationText, languageCode);
      } else if (AppConfig.useTogetherAi) {
        return await _getTogetherAiSummary(conversationText, languageCode);
      } else if (AppConfig.useLongCat) {
        return await _getLongCatSummary(conversationText, languageCode);
      }
      return null;
    } catch (e) {
      debugPrint("Summary Generation Error: $e");
      return null;
    }
  }

  Future<AiResponse> _getGeminiResponse({
    required String message,
    required String wellnessContext,
    required String summaryContext,
    required List<ChatMessage> history,
    required String languageCode,
  }) async {
    final url = Uri.parse(
      "${AppConfig.geminiBaseUrl}/models/${AppConfig.geminiModel}:generateContent?key=${AppConfig.geminiApiKey}",
    );

    final systemPrompt = """
You are a supportive, warm, and empathetic mental health assistant for a mobile wellness tracking app.
$wellnessContext
$summaryContext

Guidelines:
1. LANGUAGE: Respond ONLY in the language corresponding to code: $languageCode (en=English, ur=Urdu, ps=Pashto).
2. SCOPE: ONLY discuss mental health, wellness, relaxation, emotional support, stress management, and the user's feelings.
3. OFF-TOPIC: If the user asks about unrelated topics (e.g. general trivia, coding, politics), politely decline and steer the conversation back to their mental well-being.
4. Keep responses warm, helpful, and concise (1 to 2 short paragraphs max).
5. Do NOT provide medical prescriptions or clinical diagnoses.
6. SAFETY: If the user indicates extreme distress or crisis not caught by filters, warmly encourage them to seek professional help or consult a specialist.
""";

    // Clean and build conversation turns for Gemini
    final List<Map<String, dynamic>> contents = [];

    final cleanHistory = history.where((m) {
      if (m.text.trim().isEmpty) return false;
      // Filter out system error messages
      if (m.isBot && m.text.contains("trouble connecting to my brain")) return false;
      if (m.isBot && m.text.contains("AI limit reached")) return false;
      return true;
    }).toList();

    // Take recent messages for context
    final recentHistory = cleanHistory.length > 8 
        ? cleanHistory.sublist(cleanHistory.length - 8) 
        : cleanHistory;

    String? lastRole;
    for (var msg in recentHistory) {
      if (!msg.isBot && msg.text.trim() == message.trim()) continue;

      final role = msg.isBot ? "model" : "user";
      if (role != lastRole) {
        contents.add({
          "role": role,
          "parts": [
            {"text": msg.text}
          ],
        });
        lastRole = role;
      }
    }

    // Add current user prompt
    contents.add({
      "role": "user",
      "parts": [
        {"text": message}
      ],
    });

    final body = jsonEncode({
      "system_instruction": {
        "parts": [
          {"text": systemPrompt}
        ]
      },
      "contents": contents,
      "generationConfig": {
        "temperature": 0.7,
        "maxOutputTokens": 800,
      },
    });

    try {
      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json; charset=utf-8",
        },
        body: body,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        final candidates = data['candidates'] as List?;
        if (candidates != null && candidates.isNotEmpty) {
          final content = candidates[0]['content'];
          final parts = content['parts'] as List?;
          if (parts != null && parts.isNotEmpty) {
            final responseText = (parts[0]['text'] as String?)?.trim() ?? "";
            return AiResponse(text: responseText, isCrisis: false);
          }
        }
        return AiResponse(
          text: "I'm here for you. How can I help you today?",
          isCrisis: false,
        );
      } else {
        throw Exception("Gemini error: ${response.statusCode} ${response.body}");
      }
    } catch (e) {
      debugPrint("Gemini API Error: $e");
      rethrow;
    }
  }

  Future<String?> _getGeminiSummary(String conversationText, String languageCode) async {
    final url = Uri.parse(
      "${AppConfig.geminiBaseUrl}/models/${AppConfig.geminiModel}:generateContent?key=${AppConfig.geminiApiKey}",
    );

    final systemPrompt =
        "Summarize the following mental health chat conversation in 2-3 concise sentences. Focus on the user's feelings, key challenges, and any progress made. Respond in the language corresponding to: $languageCode.";

    final body = jsonEncode({
      "system_instruction": {
        "parts": [
          {"text": systemPrompt}
        ]
      },
      "contents": [
        {
          "role": "user",
          "parts": [
            {"text": "CONVERSATION:\n$conversationText"}
          ]
        }
      ],
      "generationConfig": {
        "temperature": 0.4,
        "maxOutputTokens": 300,
      },
    });

    try {
      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json; charset=utf-8",
        },
        body: body,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        final candidates = data['candidates'] as List?;
        if (candidates != null && candidates.isNotEmpty) {
          final content = candidates[0]['content'];
          final parts = content['parts'] as List?;
          if (parts != null && parts.isNotEmpty) {
            return (parts[0]['text'] as String?)?.trim();
          }
        }
      }
    } catch (e) {
      debugPrint("Gemini Summary Error: $e");
    }
    return null;
  }

  Future<AiResponse> _getTogetherAiResponse({
    required String message,
    required String wellnessContext,
    required String summaryContext,
    required String historyContext,
    required String languageCode,
  }) async {
    final url = Uri.parse("${AppConfig.togetherAiBaseUrl}/chat/completions");
    
    final systemPrompt = """
You are a supportive and empathetic mental health assistant for a mobile app. 
$wellnessContext
$summaryContext
$historyContext

Guidelines:
1. LANGUAGE: Respond ONLY in the language corresponding to code: $languageCode (en=English, ur=Urdu, ps=Pashto).
2. SCOPE: ONLY discuss mental health, wellness, relaxation, and the user's recent wellness data.
3. OFF-TOPIC: If the user asks about unrelated topics, politely decline and steer the conversation back to their well-being.
4. Keep responses concise and natural.
5. Max response length: 2 short paragraphs for most queries.
6. Do not provide medical prescriptions.
7. SAFETY: If the user indicates extreme distress not caught by filters, encourage professional help.
""";

    try {
      final response = await http.post(
        url,
        headers: {
          'Authorization': 'Bearer ${AppConfig.togetherAiApiKey}',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'model': AppConfig.togetherAiModel,
          'messages': [
            {'role': 'system', 'content': systemPrompt},
            {'role': 'user', 'content': message},
          ],
          'temperature': 0.7,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        final responseText = data['choices'][0]['message']['content'];
        return AiResponse(text: responseText, isCrisis: false);
      } else {
        throw Exception("Together AI error: ${response.statusCode} ${response.body}");
      }
    } catch (e) {
      debugPrint("Together AI API Error: $e");
      rethrow;
    }
  }

  Future<String?> _getTogetherAiSummary(String conversationText, String languageCode) async {
    final url = Uri.parse("${AppConfig.togetherAiBaseUrl}/chat/completions");
    
    final systemPrompt = "Summarize the following mental health chat conversation in 2-3 concise sentences. Focus on the user's feelings, key challenges, and any progress made. Respond in the language corresponding to: $languageCode.";

    try {
      final response = await http.post(
        url,
        headers: {
          'Authorization': 'Bearer ${AppConfig.togetherAiApiKey}',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'model': AppConfig.togetherAiModel,
          'messages': [
            {'role': 'system', 'content': systemPrompt},
            {'role': 'user', 'content': 'CONVERSATION:\n$conversationText'},
          ],
          'temperature': 0.5,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        return data['choices'][0]['message']['content'];
      }
    } catch (e) {
      debugPrint("Together AI Summary Error: $e");
    }
    return null;
  }

  Future<AiResponse> _getLongCatResponse({
    required String message,
    required String wellnessContext,
    required String summaryContext,
    required String historyContext,
    required String languageCode,
  }) async {
    final url = Uri.parse("${AppConfig.longCatBaseUrl}/chat/completions");
    
    final systemPrompt = """
You are a supportive and empathetic mental health assistant for a mobile app. 
$wellnessContext
$summaryContext
$historyContext

Guidelines:
1. LANGUAGE: Respond ONLY in the language corresponding to code: $languageCode (en=English, ur=Urdu, ps=Pashto).
2. SCOPE: ONLY discuss mental health, wellness, relaxation, and the user's recent wellness data.
3. OFF-TOPIC: If the user asks about unrelated topics, politely decline and steer the conversation back to their well-being.
4. Keep responses concise and natural.
5. Max response length: 2 short paragraphs for most queries.
6. Do not provide medical prescriptions.
7. SAFETY: If the user indicates extreme distress not caught by filters, encourage professional help.
""";

    try {
      final response = await http.post(
        url,
        headers: {
          'Authorization': 'Bearer ${AppConfig.longCatApiKey}',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'model': AppConfig.longCatModel,
          'messages': [
            {'role': 'system', 'content': systemPrompt},
            {'role': 'user', 'content': message},
          ],
          'temperature': 0.7,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        final responseText = data['choices'][0]['message']['content'];
        return AiResponse(text: responseText, isCrisis: false);
      } else {
        throw Exception("LongCat error: ${response.statusCode} ${response.body}");
      }
    } catch (e) {
      debugPrint("LongCat API Error: $e");
      rethrow;
    }
  }

  Future<String?> _getLongCatSummary(String conversationText, String languageCode) async {
    final url = Uri.parse("${AppConfig.longCatBaseUrl}/chat/completions");
    
    final systemPrompt = "Summarize the following mental health chat conversation in 2-3 concise sentences. Focus on the user's feelings, key challenges, and any progress made. Respond in the language corresponding to: $languageCode.";

    try {
      final response = await http.post(
        url,
        headers: {
          'Authorization': 'Bearer ${AppConfig.longCatApiKey}',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'model': AppConfig.longCatModel,
          'messages': [
            {'role': 'system', 'content': systemPrompt},
            {'role': 'user', 'content': 'CONVERSATION:\n$conversationText'},
          ],
          'temperature': 0.5,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        return data['choices'][0]['message']['content'];
      }
    } catch (e) {
      debugPrint("LongCat Summary Error: $e");
    }
    return null;
  }
}
