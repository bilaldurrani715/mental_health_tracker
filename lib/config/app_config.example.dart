class AppConfig {
  // Google Gemini Configuration (Primary Provider)
  static const String geminiApiKey = "YOUR_GEMINI_API_KEY";
  static const String geminiBaseUrl = "https://generativelanguage.googleapis.com/v1beta";
  static const String geminiModel = "gemini-2.5-flash";
  static const bool useGemini = true;

  // Together AI Configuration
  static const String togetherAiApiKey = "YOUR_TOGETHER_AI_API_KEY";
  static const String togetherAiBaseUrl = "https://api.together.xyz/v1";
  static const String togetherAiModel = "meta-llama/Meta-Llama-3.1-8B-Instruct-Turbo";
  static const bool useTogetherAi = false;

  // LongCat API Configuration (Alternative / Fallback)
  static const String longCatApiKey = "YOUR_LONGCAT_API_KEY";
  static const String longCatBaseUrl = "https://api.longcat.chat/openai/v1";
  static const String longCatModel = "LongCat-Flash-Chat";
  static const bool useLongCat = false;
}
