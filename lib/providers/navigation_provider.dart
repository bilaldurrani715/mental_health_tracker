import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Provides the current active index for the home screen bottom navigation bar.
/// 0: Home (Dashboard)
/// 1: Insights
/// 2: Logging Hub (+)
/// 3: Chatbot
/// 4: Profile
final navigationProvider = StateProvider<int>((ref) => 0);
