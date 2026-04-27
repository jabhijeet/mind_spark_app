import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/app_theme.dart';
import 'providers/quiz_provider.dart';
import 'providers/gamification_provider.dart';
import 'providers/voice_provider.dart';
import 'providers/adaptive_difficulty_provider.dart';
import 'providers/analytics_provider.dart';
import 'providers/social_comparison_provider.dart';
import 'providers/theme_provider.dart';
import 'screens/home_screen.dart';
import 'screens/welcome_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/user_info_screen.dart';
import 'screens/loading_screen.dart';
import 'screens/quiz_screen.dart';
import 'screens/result_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/llm_provider_screen.dart';
import 'screens/social_comparison_screen.dart';
import 'screens/achievements_screen.dart';
import 'screens/answer_review_screen.dart';
import 'screens/quiz_history_screen.dart';
import 'services/feedback_service.dart';
import 'services/encryption_service.dart';
import 'widgets/connectivity_banner.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    debugPrint('Flutter error: ${details.exceptionAsString()}');
  };

  PlatformDispatcher.instance.onError = (error, stack) {
    debugPrint('Platform error: $error\n$stack');
    return true;
  };

  final prefs = await SharedPreferences.getInstance();
  final hasSeenOnboarding = prefs.getBool('hasSeenOnboarding') ?? false;

  // Initialize feedback service
  final feedbackService = FeedbackService();
  await feedbackService.initialize();

  // Initialize always-on encryption for LLM payloads
  await EncryptionService.initializeInstance();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => QuizProvider()),
        ChangeNotifierProvider(create: (_) => GamificationProvider(userId: 'default_user')),
        ChangeNotifierProvider(create: (_) => VoiceProvider()),
        ChangeNotifierProvider(create: (_) => AdaptiveDifficultyProvider()),
        ChangeNotifierProvider(create: (_) => AnalyticsProvider()),
        ChangeNotifierProvider(create: (_) => SocialComparisonProvider()),
      ],
      child: MyApp(hasSeenOnboarding: hasSeenOnboarding),
    ),
  );
}

class MyApp extends StatelessWidget {
  final bool hasSeenOnboarding;

  const MyApp({super.key, required this.hasSeenOnboarding});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();

    return ConnectivityBanner(
      child: MaterialApp(
        title: 'Mind Spark',
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: themeProvider.themeMode,
        initialRoute: hasSeenOnboarding ? '/home' : '/onboarding',
        routes: {
          '/home': (_) => const HomeScreen(),
          '/welcome': (_) => const WelcomeScreen(),
          '/onboarding': (_) => const OnboardingScreen(),
          '/user-info': (_) => const UserInfoScreen(),
          '/loading': (_) => const LoadingScreen(),
          '/quiz': (_) => const QuizScreen(),
          '/result': (_) => const ResultScreen(),
          '/settings': (_) => const SettingsScreen(),
          '/llm-provider': (_) => const LLMProviderScreen(),
          '/social-comparison': (_) => const SocialComparisonScreen(),
          '/achievements': (_) => const AchievementsScreen(),
          '/answer-review': (_) => const AnswerReviewScreen(),
          '/quiz-history': (_) => const QuizHistoryScreen(),
        },
      ),
    );
  }
}