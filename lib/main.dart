import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:firebase_core/firebase_core.dart';
import 'l10n/app_localizations.dart';
import 'providers/auth_provider.dart';
import 'providers/locale_provider.dart';
import 'views/login_view.dart';
import 'views/home_view.dart';
import 'views/splash_view.dart';
import 'views/onboarding_view.dart';
import 'views/verification_view.dart';
import 'views/forgot_password_view.dart';
import 'views/personalization_view.dart';
import 'views/profile_view.dart';
import 'views/profile_edit_view.dart';
import 'views/about_view.dart';
import 'views/privacy_policy_view.dart';
import 'views/welcome_view.dart';
import 'views/logging_hub_view.dart';
import 'views/journal_list_view.dart';
import 'views/journal_detail_view.dart';
import 'views/journal_entry_view.dart';
import 'views/stress_log_view.dart';
import 'views/sleep_log_view.dart';
import 'views/tracks_insights_view.dart';
import 'views/tracks_try_this_view.dart';
import 'views/track_details_view.dart';
import 'views/notification_view.dart';
import 'views/settings_view.dart';
import 'views/pro_consultation_view.dart';
import 'views/auth_complete_view.dart';
import 'views/mood_logging_view.dart';
import 'views/feedback_view.dart';
import 'providers/onboarding_provider.dart';

import 'services/notification_service.dart';
import 'services/migration_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: "AIzaSyCKdYqshOANdvTxiWC7m7E0-TDEoDtp794",
      appId: "1:499430802870:android:ab8d49730092953e336d17",
      messagingSenderId: "499430802870",
      projectId: "mental-health-tracker-953f3",
      storageBucket: "mental-health-tracker-953f3.firebasestorage.app",
    ),
  );
  
  // Run initial data migration
  await MigrationService().runInitialMigration();
  
  // Initialize Notifications
  await NotificationService().init();
  
  runApp(
    const ProviderScope(
      child: MyApp(),
    ),
  );
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  static final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Listen to auth state changes to handle global navigation (Login/Logout)
    ref.listen(authStateProvider, (previous, next) {
      if (next.hasValue) {
        if (next.value == null && previous?.value != null) {
          // User logged out - clear stack and go to login
          navigatorKey.currentState?.pushNamedAndRemoveUntil('/login', (route) => false);
        }
      }
    });

    final locale = ref.watch(localeProvider);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      navigatorKey: navigatorKey,
      locale: locale,
      onGenerateTitle: (context) => AppLocalizations.of(context)!.appTitle,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF4DB2A2),
          primary: const Color(0xFF4DB2A2),
          secondary: const Color(0xFF9B51E0),
          surface: const Color(0xFFF9F9F9),
        ),
        useMaterial3: true,
        textTheme: const TextTheme(
          headlineMedium: TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF4DB2A2),
          ),
          titleLarge: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF4DB2A2),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
            padding: const EdgeInsets.symmetric(vertical: 15),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          filled: true,
          fillColor: Colors.white,
        ),
      ),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('en'), // English
        Locale('ur'), // Urdu
        Locale('ps'), // Pashto
      ],
      home: const AuthWrapper(),
      routes: {
        '/onboarding': (context) => const OnboardingView(),
        '/welcome': (context) => const WelcomeView(),
        '/login': (context) => const LoginView(),
        '/verify': (context) => const VerificationView(),
        '/personalize': (context) => const PersonalizationView(),
        '/forgot-password': (context) => const ForgotPasswordView(),
        '/auth-complete': (context) => const AuthCompleteView(),
        '/home': (context) => const HomeView(),
        '/profile': (context) => const ProfileView(),
        '/edit-profile': (context) => const ProfileEditView(),
        '/about': (context) => const AboutView(),
        '/privacy': (context) => const PrivacyPolicyView(),
        '/logging-hub': (context) => const LoggingHubView(),
        '/stress-log': (context) => const StressLogView(),
        '/logo-log': (context) => const StressLogView(),
        '/sleep-log': (context) => const SleepLogView(),
        '/journal-list': (context) => const JournalListView(),
        '/journal-detail': (context) => const JournalDetailView(),
        '/journal-entry': (context) => const JournalEntryView(),
        '/tracks-insights': (context) => const TracksInsightsView(),
        '/tracks-try-this': (context) => const TracksTryThisView(),
        '/track-details': (context) => const TrackDetailsView(),
        '/notifications': (context) => const NotificationView(),
        '/settings': (context) => const SettingsView(),
        '/pro-consultation': (context) => const ProfessionalConsultationView(),
        '/mood-log': (context) => const MoodLoggingView(),
        '/feedback': (context) => const FeedbackView(),
      },
    );
  }
}

class AuthWrapper extends ConsumerWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);
    final onboardingState = ref.watch(onboardingProvider);
    
    return authState.when(
      data: (user) {
        if (user != null) {
          return const HomeView();
        } else {
          // User is not logged in, check if they've seen onboarding
          return onboardingState.when(
            data: (hasSeen) => hasSeen ? const LoginView() : const OnboardingView(),
            loading: () => const SplashView(),
            error: (_, __) => const LoginView(),
          );
        }
      },
      loading: () => const SplashView(),
      error: (_, __) => const LoginView(),
    );
  }
}
