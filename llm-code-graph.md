# CODE_GRAPH
MISSION: COMPACT PROJECT MAP FOR LLM AGENTS.
PROTOCOL: Follow llm-agent-rules.md
MEMORY: See llm-agent-project-learnings.md

> Legend: * core, (↑out ↓in deps), s: symbols, d: desc

- *lib/main.dart (23↑ 0↓) [TODO: Send to crash reporting service (e.g., Firebase Cr,TODO: Send to crash reporting service] | d: Contains 2 symbols.
  - s: [@override build [(BuildContext context)], MyApp [(hasSeenOnboarding: hasSeenOnboarding)]]
- *linux/runner/main.cc (1↑ 0↓) | d: include "my_application.h"
  - s: []
- *windows/runner/main.cpp (5↑ 0↓) | d: include <flutterdart_project.h> include <flutterflutter_view_controller.h> inclu
  - s: []
- lib/models/difficulty.dart (0↑ 13↓) | d: Contains 2 symbols.
  - s: [Difficulty, DifficultyExtension [on Difficulty]]
- lib/providers/quiz_provider.dart (10↑ 7↓) [TODO: Implement performance history tracking] | d: Contains 15 symbols.
  - s: [QuizProvider [extends ChangeNotifier], _handleTimeout [()], _updateAdaptiveDifficulty [ignore: use_build_context_synchronously], calculateIQScore [Calculates and stores the IQ score based on current performance. Should be called when the quiz is completed.], clearDifficulty [()], markQuizStart [Mark quiz start time. Called when the first question is shown.], pauseQuiz [Pauses the entire quiz (timer and interaction) and saves state.], pauseTimer [Pauses the timer.], reset [()], resetTimer [Resets the timer to the initial total time.], resumeQuiz [Resumes the quiz.], selectDifficulty [(Difficulty difficulty)], setQuestions [(List<Question> newQuestions)], setupTimer [Timer methods Sets up a timed quiz with [totalSeconds] total time.], startTimer [Starts the countdown timer.]]
- lib/models/user_info.dart (0↑ 5↓) | d: Contains 2 symbols.
  - s: [@override toString [()], UserInfo]
- lib/models/category.dart (0↑ 4↓) | d: Category enum for IQ test question types Based on the three mini-agents concept:
  - s: [Category [enum for IQ test question types]]
- lib/models/question.dart (2↑ 4↓) | d: Contains 1 symbols.
  - s: [Question]
- lib/services/quiz_storage.dart (2↑ 4↓) | d: Record of a single quiz attempt.
  - s: [QuizStorage [Persistent storage for quiz results and cached questions.], ResultRecord [Record of a single quiz attempt.]]
- lib/models/social_comparison.dart (2↑ 3↓) [toDo: uble(),] | d: Model for social comparison data (anonymous score sharing).
  - s: [ComparisonStats [Model for aggregated comparison statistics.], SocialComparison [Model for social comparison data (anonymous score sharing).], getPerformanceColor [Gets color for performance category.]]
- lib/models/user_progress.dart (1↑ 3↓) | d: Tracks a user's progress toward a specific achievement.
  - s: [@override toString [()], AchievementProgress [Tracks a user's progress toward a specific achievement.], AchievementWithProgress [Achievement with its current progress.], EarnedBadge [Represents a user's earned badge with metadata.], Streak [Tracks a user's daily streak for quiz completion.], UserProgress [Comprehensive user progress tracking including achievements, badges, and streaks.]]
- lib/providers/analytics_provider.dart (9↑ 3↓) | d: Provider for analytics and progress tracking.
  - s: [AnalyticsProvider [Provider for analytics and progress tracking.], _updateFromService [()]]
- lib/providers/gamification_provider.dart (3↑ 3↓) | d: Provider for gamification features. Manages user progress, achievements, badges,
  - s: [GamificationProvider [Provider for gamification features. Manages user progress, achievements, badges, and streaks.]]
- lib/widgets/stat_cards.dart (1↑ 3↓) | d: A vertical statistic card with an icon, value, and title. Commonly used in a Row
  - s: [@override build [(BuildContext context)], StatCard [A vertical statistic card with an icon, value, and title. Commonly used in a Row.], StatCircleItem [A vertical statistic item with a circular icon container, value, and label. Commonly used for gamification row summaries without cards.], StatRowCard [A horizontal statistic card with an icon on the left, and titlevalue on the right. Commonly used in a GridView or ListView.]]
- lib/models/badge.dart (0↑ 2↓) | d: Represents a visual badge that users can earn and display.
  - s: [@override toString [()], Badge [Represents a visual badge that users can earn and display.], BadgeTier [tier], Badges [Predefined badges for the Mind Spark app.], findByAchievementId [Finds badges associated with an achievement.], getAll [Returns all available badges.], getByTier [Returns badges by tier.]]
- lib/providers/social_comparison_provider.dart (3↑ 2↓) | d: Provider for social comparison state management.
  - s: [SocialComparisonProvider [Provider for social comparison state management.]]
- lib/services/gamification_service.dart (9↑ 2↓) | d: Service for managing gamification features (achievements, badges, streaks). Hand
  - s: [GamificationService [Service for managing gamification features (achievements, badges, streaks). Handles loading, saving, and updating user progress.], QuizResultUpdate [Update progress after a quiz completion. Returns list of newly earned achievements and badges.], _updateAchievementProgress [Update quiz completion achievements]]
- lib/services/iq_calculator.dart (2↑ 2↓) | d: Service for calculating IQ scores based on test performance.  Uses normative sca
  - s: [IQCalculator [The calculation assumes raw test scores follow a normal distribution. Also integrates with Item Response Theory (IRT) for more accurate scoring.], _erf [Use error function for normal CDF CDF(z) = 0.5  (1 + erf(z  sqrt(2)))], calculateIQ [[populationStdDev]: Standard deviation of raw scores for reference population (defaults to 15% of max, assuming normal distribution) Returns: IQ score rounded to nearest integer], calculateIQFromPercentage [[populationStdDevPercentage]: Standard deviation of percentages (default 15) Returns: IQ score rounded to nearest integer], calculateIQIRT [[responses]: List of IRT response records with difficulty and correctness Returns: IRT-based IQ score (mean=100, SD=15)], calculatePercentile [Calculates percentile rank for a given IQ score. Returns the percentage of the population that would score below this IQ.], getIQDescription [Provides a more detailed description of what the IQ score means.], interpretIQ [- 110-119 : High Average - 90-109 : Average - 80-89 : Low Average - 70-79 : Borderline - Below 70 : Extremely Low], probabilityCorrectIRT [Calculates probability of correct response for given difficulty. [theta]: User ability [difficulty]: Question difficulty level Returns: Probability (0-1)], recommendDifficulty [Calculates adaptive difficulty recommendation based on IRT ability. [theta]: Current ability estimate Returns: Recommended difficulty level for next question]]
- lib/core/exceptions.dart (0↑ 1↓) | d: Custom exceptions for the Mind Spark app.
  - s: [@override toString [()], LLMConfigException [Thrown when LLM configuration is invalid.], LLMConnectionException [Thrown when connection test fails.], LLMDisabledException [Thrown when LLM provider is disabled.], LLMException [Custom exceptions for the Mind Spark app. Base exception for LLM-related errors.], LLMNoQuestionsException [Thrown when LLM returns no questions.], LLMParseException [Thrown when LLM response cannot be parsed.], LLMRequestException [Thrown when LLM API request fails (network, timeout, etc.).]]
- lib/models/achievement.dart (0↑ 1↓) | d: Represents an achievement that users can earn in the app.
  - s: [@override toString [()], Achievement [Represents an achievement that users can earn in the app.], AchievementType [type], Achievements [Predefined achievements for the Mind Spark app.], getAll [Returns all available achievements.], getByType [Returns achievements by type.]]
- lib/models/llm_config.dart (1↑ 1↓) | d: Contains 6 symbols.
  - s: [@immutable LLMConfig, @override hashCode [=>], @override operator [==(Object other) =>], LLMConfig, LLMProvider, LLMProviderExtension [on LLMProvider]]
- lib/providers/adaptive_difficulty_provider.dart (3↑ 1↓) | d: Provider for adaptive difficulty state management. Tracks user performance and a
  - s: [AdaptiveDifficultyProvider [Provider for adaptive difficulty state management. Tracks user performance and adjusts question difficulty dynamically.], _updateFromService [()], recordAnswer [Record an answer for performance tracking. Call this after user answers a question.], startQuestionTracking [Start tracking time for a specific question.], startQuizSession [Start tracking a new quiz session.]]
- lib/providers/voice_provider.dart (2↑ 1↓) | d: Provider for voice-based interactions in the quiz.
  - s: [@override dispose [Clean up resources.], VoiceProvider [Provider for voice-based interactions in the quiz.], dispose [Clean up resources.], reset [Reset voice state.]]
- lib/services/adaptive_difficulty_service.dart (3↑ 1↓) | d: Service for adaptive difficulty adjustment based on user performance. Uses an El
  - s: [AdaptiveDifficultyService [Service for adaptive difficulty adjustment based on user performance. Uses an Elo-like rating system to adjust question difficulty.], _updateRating [Update Elo-like rating]]
- lib/services/agent_manager.dart (10↑ 1↓) [TODO: Implement performance history retrieval from stora,TODO: Update EvaluationResult to include category inform] | d: Contains 2 symbols.
  - s: [AgentManager [Manages the three mini-agents for the LLM-Powered Adaptive IQ Test. Coordinates between Question Generator, Evaluator, and Scorer agents.], _checkInitialized [()]]
- lib/services/analytics_service.dart (11↑ 1↓) | d: Analytics service for tracking user performance and progress over time.
  - s: [AnalyticsService [Analytics service for tracking user performance and progress over time.], DateTimeExtension [Extension to get week number from DateTime.], _updateCategoryPerformance [Update category performance], _updateDifficultyPerformance [Update difficulty performance], _updateProgressEntry [(weeklyProgress, weekKey, scorePercentage, sessionDate)], _updateProgressTrends [Update weeklymonthly progress], _updateStreak [Update streak]]
- lib/services/email_service.dart (1↑ 1↓) | d: Sends an email with quiz results.  [userInfo] optional user information (name, a
  - s: [EmailService, _composeEmailBody [(
      userInfo: userInfo,
      questions: questions,
      answers: answers,
      score: score,
      iqScore: iqScore,
    )]]
- lib/services/evaluation_service.dart (1↑ 1↓) | d: Service that manages answer evaluation with LLM-based evaluation as the primary 
  - s: [EvaluationService [Service that manages answer evaluation with LLM-based evaluation as the primary method and fallback to simple correctness checking when LLM is not available.]]
- lib/services/evaluator_agent.dart (2↑ 1↓) [toDo: uble() ?? 1.0,] | d: Contains 12 symbols.
  - s: [@override confidence, @override description [=> _description], @override dispose [()], @override evaluateAnswer [Evaluates a user's answer to a question using LLM. Returns an [EvaluationResult] with correctness, reasoning, and difficulty adjustment.], @override evaluateAnswersBatch [Evaluates multiple answers in batch (for efficiency).], @override id [=> _id], @override initialize [()], @override isActive [=> _isActive], @override name [== nextDifficultyStr,], @override supportsBatchEvaluation [=> true], EvaluationResult [Represents the evaluation result from the Evaluator agent.], EvaluatorAgent [The Evaluator agent that uses LLM to evaluate user answers, provide reasoning explanations, and suggest difficulty adjustments.]]
- lib/services/irt_scoring_service.dart (1↑ 1↓) | d: Simplified Item Response Theory (IRT) scoring service.  Implements a 1-parameter
  - s: [IRTResponse [[responses]: List of response records with difficulty and correctness Returns: Estimated ability (θ) on logistic scale (typically -3 to +3)], IRTScoringService [- Maximum likelihood estimation for ability estimation - Difficulty levels: easy (-1.0), medium (0.0), hard (1.0), very_hard (2.0)], _expectedPValueForDifficulty [(difficulty)], _getDifficultyValue [(response.difficulty)], _probabilityCorrect [(theta, b)], _zScoreForConfidence [Z-score for confidence level (95% -> 1.96)], convertToIQ [Converts ability (θ) to IQ score using normative scaling. [theta]: Estimated ability from IRT model Returns: IQ score (mean=100, SD=15)], estimateAbility [[responses]: List of response records with difficulty and correctness Returns: Estimated ability (θ) on logistic scale (typically -3 to +3)], probabilityCorrect [Calculates probability of correct response given ability and difficulty. [theta]: User ability [difficulty]: Question difficulty (string) Returns: Probability (0 to 1)], standardError [[responses]: List of response records [theta]: Estimated ability Returns: Standard error of measurement]]
- lib/services/llm_config_service.dart (2↑ 1↓) | d: Contains 1 symbols.
  - s: [LLMConfigService]
- lib/services/social_comparison_service.dart (3↑ 1↓) | d: Service for anonymous score sharing and social comparison.
  - s: [SocialComparisonService [Service for anonymous score sharing and social comparison.], _calculateMedian [(scores)], _calculatePercentile [(scores, 90)], _generateAnonymousId [Generate a new anonymous ID]]
- lib/services/voice_service.dart (1↑ 1↓) | d: Service for handling voice-based interactions. Provides speech recognition (spee
  - s: [VoiceService [Service for handling voice-based interactions. Provides speech recognition (speech-to-text) and text-to-speech capabilities.], dispose [Clean up resources.]]
- lib/utils/app_styles.dart (1↑ 1↓) | d: Common button styles used throughout the app.
  - s: [AppStyles [Common button styles used throughout the app.], largeButtonText [Text style for large button text.], mediumButtonText [Text style for medium button text.], primaryElevated [Primary elevated button style.], primaryOutlined [Outlined button style with primary color border.], secondaryElevated [Secondary elevated button style.]]
- lib/widgets/performance_row.dart (1↑ 1↓) | d: Contains 2 symbols.
  - s: [@override build [(BuildContext context)], PerformanceRow [extends StatelessWidget]]
- android/app/src/main/kotlin/com/mindspark/iqtest/MainActivity.kt (1↑ 0↓) | d: Contains 1 symbols.
  - s: [MainActivity [: FlutterActivity()]]
- ios/Flutter/ephemeral/flutter_lldb_helper.py (2↑ 0↓) | d: Generated file, do not edit.
  - s: [__lldb_init_module [(debugger: lldb.SBDebugger, _)], does [Caveat: must use BreakpointCreateByRegEx here and not], handle_new_rx_page [(frame: lldb.SBFrame, bp_loc, extra_args, intern_dict)]]
- ios/Runner/AppDelegate.swift (2↑ 0↓) | d: Contains 4 symbols.
  - s: [@objc AppDelegate [: FlutterAppDelegate, FlutterImplicitEngineDelegate], AppDelegate [: FlutterAppDelegate, FlutterImplicitEngineDelegate], application [(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  )], didInitializeImplicitFlutterEngine [(_ engineBridge: FlutterImplicitEngineBridge)]]
- ios/Runner/GeneratedPluginRegistrant.h (0↑ 0↓) | d: Generated file. Do not edit.
  - s: [@en NS_ASSUME_NONNULL_END [#endif /* GeneratedPluginRegistrant_h */], @interfac GeneratedPluginRegistrant [: NSObject], GeneratedPluginRegistrant [: NSObject]]
- ios/Runner/GeneratedPluginRegistrant.m (9↑ 0↓) | d: Generated file. Do not edit.
  - s: [@implementatio GeneratedPluginRegistrant [Generated file. Do not edit. clang-format off], @impor connectivity_plus [Generated file. Do not edit. clang-format off import GeneratedPluginRegistrant.h], @impor firebase_analytics [if __has_include(<connectivity_plusConnectivityPlusPlugin.h>) import <connectivity_plusConnectivityPlusPlugin.h> else endif], @impor firebase_core [if __has_include(<firebase_analyticsFirebaseAnalyticsPlugin.h>) import <firebase_analyticsFirebaseAnalyticsPlugin.h> else endif], @impor firebase_crashlytics [if __has_include(<firebase_coreFLTFirebaseCorePlugin.h>) import <firebase_coreFLTFirebaseCorePlugin.h> else endif], @impor flutter_email_sender [if __has_include(<firebase_crashlyticsFLTFirebaseCrashlyticsPlugin.h>) import <firebase_crashlyticsFLTFirebaseCrashlyticsPlugin.h> else endif], @impor flutter_tts [if __has_include(<flutter_email_senderFlutterEmailSenderPlugin.h>) import <flutter_email_senderFlutterEmailSenderPlugin.h> else endif], @impor shared_preferences_foundation [endif if __has_include(<flutter_ttsFlutterTtsPlugin.h>) import <flutter_ttsFlutterTtsPlugin.h> else endif], @impor speech_to_text [if __has_include(<shared_preferences_foundationSharedPreferencesPlugin.h>) import <shared_preferences_foundationSharedPreferencesPlugin.h> else endif]]
- ios/Runner/Runner-Bridging-Header.h (1↑ 0↓) | d: import "GeneratedPluginRegistrant.h"
  - s: []
- ios/Runner/SceneDelegate.swift (2↑ 0↓) | d: Contains 1 symbols.
  - s: [SceneDelegate [: FlutterSceneDelegate]]
- ios/RunnerTests/RunnerTests.swift (3↑ 0↓) | d: If you add code to the Runner application, consider adding tests here. See https
  - s: [RunnerTests [: XCTestCase], testExample [()]]
- lib/core/app_theme.dart (1↑ 0↓) | d: Centralized theme configuration for the Mind Spark app. Provides both light and 
  - s: [AppTheme [Centralized theme configuration for the Mind Spark app. Provides both light and dark theme definitions.]]
- lib/data/mock_questions.dart (1↑ 0↓) | d: A collection of mock questions for development and testing.
  - s: [MockQuestions [A collection of mock questions for development and testing.], byCategory [Get mock questions filtered by category.], byDifficulty [Get mock questions filtered by difficulty.], take [Get a subset of mock questions (e.g., for a quick quiz).]]
- lib/models/prompt_template.dart (2↑ 0↓) | d: Contains 1 symbols.
  - s: [PromptTemplate]
- lib/models/user.dart (0↑ 0↓) | d: Contains 2 symbols.
  - s: [@override toString [()], User]
- lib/providers/theme_provider.dart (1↑ 0↓) | d: Provider to manage theme mode (lightdarksystem) with persistence.
  - s: [ThemeProvider [Provider to manage theme mode (lightdarksystem) with persistence.]]
- lib/screens/achievements_screen.dart (4↑ 0↓) | d: Screen for browsing achievements and badges.
  - s: [@override build [(BuildContext context)], AchievementsScreen [Screen for browsing achievements and badges.]]
- lib/screens/answer_review_screen.dart (2↑ 0↓) | d: Screen for reviewing quiz answers after completion. Shows each question with the
  - s: [@override build [(BuildContext context)], AnswerReviewScreen [Screen for reviewing quiz answers after completion. Shows each question with the user's answer and the correct answer.]]
- lib/screens/home_screen.dart (6↑ 0↓) [toDo: uble(),] | d: Contains 8 symbols.
  - s: [@override build [(BuildContext context)], @override createState [()], @override dispose [()], @override initState [()], HomeScreen [extends StatefulWidget], _HomeScreenState [()], dispose [()], initState [()]]
- lib/screens/loading_screen.dart (8↑ 0↓) | d: Contains 7 symbols.
  - s: [@override build [(BuildContext context)], @override createState [()], @override initState [()], LoadingScreen [extends StatefulWidget], _LoadingScreenState [()], _updateProgress [Updates the progress to the next step], initState [()]]
- lib/screens/onboarding_screen.dart (1↑ 0↓) | d: Onboarding screen shown to first-time users. Displays 3 intro slides before navi
  - s: [@override build [(BuildContext context)], @override createState [()], @override dispose [()], OnboardingScreen [Onboarding screen shown to first-time users. Displays 3 intro slides before navigating to the home screen.], _OnboardingScreenState [()], _OnboardingSlide [> _slides = const [], dispose [()]]
- lib/screens/parental_dashboard_screen.dart (6↑ 0↓) | d: Parental dashboard screen for monitoring child progress and performance.
  - s: [@override build [(BuildContext context)], @override createState [()], ParentalDashboardScreen [Parental dashboard screen for monitoring child progress and performance.], _ParentalDashboardScreenState [()], _showContentRestrictions [(context)], _showExportDialog [(context, analytics)], _showNotificationSettings [(context)], _showResetConfirmation [(context, analytics)]]
- lib/screens/quiz_history_screen.dart (2↑ 0↓) | d: Screen for browsing past quiz results.
  - s: [@override build [(BuildContext context)], QuizHistoryScreen [Screen for browsing past quiz results.]]
- lib/screens/quiz_screen.dart (5↑ 0↓) | d: Contains 2 symbols.
  - s: [@override build [(BuildContext context)], QuizScreen [extends StatelessWidget]]
- lib/screens/result_screen.dart (11↑ 0↓) [toDo: uble() : 0.0;,toDo: uble(),,toDo: uble()] | d: Contains 10 symbols.
  - s: [@override build [(BuildContext context)], @override createState [()], @override dispose [()], @override initState [()], ResultScreen [extends StatefulWidget], _ResultScreenState [()], _showRewardsNotification [(context, result)], _showStreakNotification [(context, result.currentStreak)], dispose [()], initState [()]]
- lib/screens/settings_screen.dart (3↑ 0↓) [toDo: uble(),] | d: Contains 8 symbols.
  - s: [@override build [(BuildContext context)], @override createState [()], @override dispose [()], @override initState [()], SettingsScreen [extends StatefulWidget], _SettingsScreenState [()], dispose [()], initState [()]]
- lib/screens/social_comparison_screen.dart (4↑ 0↓) | d: Screen for anonymous score sharing and social comparison.
  - s: [@override build [(BuildContext context)], @override createState [()], @override initState [()], SocialComparisonScreen [Screen for anonymous score sharing and social comparison.], _SocialComparisonScreenState [()], initState [()]]
- lib/screens/user_info_screen.dart (4↑ 0↓) [toDo: uble(),] | d: Contains 7 symbols.
  - s: [@override build [(BuildContext context)], @override createState [()], @override dispose [()], UserInfoScreen [extends StatefulWidget], _UserInfoScreenState [()], _submit [()], dispose [()]]
- lib/screens/welcome_screen.dart (3↑ 0↓) | d: Contains 2 symbols.
  - s: [@override build [(BuildContext context)], WelcomeScreen [extends StatelessWidget]]
- lib/services/agent_interfaces.dart (4↑ 0↓) | d: Base interface for all agents in the Mind Spark app
  - s: [Agent [Base interface for all agents in the Mind Spark app], EvaluatorAgent [Interface for evaluation agents], PerformanceInsights [Track performance over time and provide insights], QuestionGeneratorAgent [Interface for question generation agents], ScorerAgent [Interface for scoring agents]]
- lib/services/llm_service.dart (3↑ 0↓) | d: Contains 1 symbols.
  - s: [LLMService]
- lib/services/prompt_service.dart (1↑ 0↓) | d: Contains 2 symbols.
  - s: [PromptService, with [exactly 4 options and indicate the correct answer index (0‑based).]]
- lib/services/question_generator_agent.dart (1↑ 0↓) | d: Question Generator Agent that implements the QuestionGeneratorAgent interface
  - s: [@overrid Future [<void> initialize() async], @override description [=> _description], @override dispose [()], @override generateQuestions [({
    required int count,
    required Difficulty difficulty,
    required List<Category> categories,
    int? userAge,
    String? performanceHistory,
  })], @override id [=> _id], @override initialize [()], @override isActive [=> _isActive], @override name [=> _name], @override supportedCategories [=> Category.values], @override supportedDifficulties [=> Difficulty.values], QuestionGeneratorAgentImpl [Question Generator Agent that implements the QuestionGeneratorAgent interface Wraps the existing QuestionService with agent architecture], clearCache [Clear cache when disposing], updateLLMConfig [(_llmConfig!)]]
- lib/services/question_service.dart (1↑ 0↓) | d: Contains 3 symbols.
  - s: [QuestionService, clearCache [Clears the question cache], updateLLMConfig [(LLMConfig config)]]
- lib/services/report_generation_service.dart (1↑ 0↓) | d: Service for generating comprehensive performance reports with strengthweakness a
  - s: [ReportGenerationService [Service for generating comprehensive performance reports with strengthweakness analysis and actionable recommendations.], _formatCategoryPerformance [Format category performance for LLM prompt], _formatTime [(testSummary['total_time_seconds'] as int)], _generateRecommendations [Generate recommendations]]
- lib/services/scorer_agent.dart (7↑ 0↓) [TODO: Update EvaluationResult to include category inform] | d: Scorer agent implementation that wraps the existing IQCalculator service and pro
  - s: [@overrid Future [<void> initialize() async], @override calculatePercentile [(int iqScore)], @override description [=> _agentDescription], @override dispose [()], @override getDescription [(int iqScore)], @override getInterpretation [(int iqScore)], @override id [=> _agentId], @override initialize [()], @override isActive [=> _isActive], @override name [=> _agentName], @override trackPerformance [({
    required List<EvaluationResult> history,
    required Duration timePeriod,
  })], ScorerAgentImpl [Scorer agent implementation that wraps the existing IQCalculator service and provides agent architecture for scoring and performance tracking.]]
- lib/widgets/connectivity_banner.dart (2↑ 0↓) | d: Provides connectivity awareness. Shows a banner when offline.
  - s: [@override build [(BuildContext context)], @override createState [()], @override dispose [()], @override initState [()], ConnectivityBanner [Provides connectivity awareness. Shows a banner when offline.], _ConnectivityBannerState [()], dispose [()], initState [()]]
- lib/widgets/difficulty_chip.dart (2↑ 0↓) | d: Reusable difficulty chip widget used across screens.
  - s: [@override build [(BuildContext context)], DifficultyChip [Reusable difficulty chip widget used across screens.], getDifficultyColor [(difficulty)]]
- lib/widgets/score_circle.dart (1↑ 0↓) | d: Reusable score circle widget showing progress with value in center.
  - s: [@override build [(BuildContext context)], ScoreCircle [Reusable score circle widget showing progress with value in center.]]
- lib/widgets/shimmer_placeholder.dart (1↑ 0↓) | d: Reusable shimmer placeholder widget for loading states.
  - s: [@override build [(BuildContext context)], ShimmerCard [A shimmer card placeholder simulating a typical content card.], ShimmerList [A list of shimmer card placeholders.], ShimmerPlaceholder [Reusable shimmer placeholder widget for loading states.], ShimmerStats [Shimmer placeholder that matches a stat section layout.]]
- lib/widgets/stat_card.dart (1↑ 0↓) | d: Reusable stat card widget for displaying metric values.
  - s: [@override build [(BuildContext context)], StatCard [Reusable stat card widget for displaying metric values.]]
- linux/flutter/generated_plugin_registrant.cc (1↑ 0↓) | d: Generated file. Do not edit.
  - s: [fl_register_plugins [Generated file. Do not edit. clang-format off include generated_plugin_registrant.h]]
- linux/flutter/generated_plugin_registrant.h (1↑ 0↓) | d: Generated file. Do not edit.
  - s: [fl_register_plugins [define GENERATED_PLUGIN_REGISTRANT_ include <flutter_linuxflutter_linux.h> Registers Flutter plugins.]]
- linux/runner/my_application.cc (4↑ 0↓) | d: include "my_application.h"
  - s: [_MyApplication [include <flutter_linuxflutter_linux.h> ifdef GDK_WINDOWING_X11 include <gdkgdkx.h> endif include fluttergenerated_plugin_registrant.h], first_frame_cb [Called when first Flutter frame received.], my_application_activate [Implements GApplication::activate.], my_application_class_init [(MyApplicationClass* klass)], my_application_dispose [Implements GObject::dispose.], my_application_init [(MyApplication* self)], my_application_local_command_line [Implements GApplication::local_command_line.], my_application_shutdown [Implements GApplication::shutdown.], my_application_startup [Implements GApplication::startup.]]
- linux/runner/my_application.h (1↑ 0↓) | d: ifndef FLUTTER_MY_APPLICATION_H_ define FLUTTER_MY_APPLICATION_H_
  - s: []
- macos/Flutter/GeneratedPluginRegistrant.swift (9↑ 0↓) | d: Generated file. Do not edit.
  - s: [RegisterGeneratedPlugins [(registry: FlutterPluginRegistry)]]
- macos/Runner/AppDelegate.swift (2↑ 0↓) | d: Contains 4 symbols.
  - s: [@main AppDelegate [: FlutterAppDelegate], AppDelegate [: FlutterAppDelegate], applicationShouldTerminateAfterLastWindowClosed [(_ sender: NSApplication)], applicationSupportsSecureRestorableState [(_ app: NSApplication)]]
- macos/Runner/MainFlutterWindow.swift (2↑ 0↓) | d: Contains 2 symbols.
  - s: [MainFlutterWindow [: NSWindow], awakeFromNib [()]]
- macos/RunnerTests/RunnerTests.swift (3↑ 0↓) | d: If you add code to the Runner application, consider adding tests here. See https
  - s: [RunnerTests [: XCTestCase], testExample [()]]
- test/iq_calculator_test.dart (1↑ 0↓) | d: Average score (50% correct) should give IQ 100
  - s: [main [()]]
- test/question_model_test.dart (1↑ 0↓) | d: Contains 1 symbols.
  - s: [main [()]]
- test/quiz_provider_test.dart (1↑ 0↓) | d: Contains 1 symbols.
  - s: [main [()]]
- test/widget_test.dart (1↑ 0↓) | d: Contains 1 symbols.
  - s: [main [.dart']]
- windows/flutter/generated_plugin_registrant.cc (5↑ 0↓) | d: Generated file. Do not edit.
  - s: [RegisterPlugins [include <firebase_corefirebase_core_plugin_c_api.h> include <flutter_ttsflutter_tts_plugin.h> include <speech_to_text_windowsspeech_to_text_windows.h>]]
- windows/flutter/generated_plugin_registrant.h (1↑ 0↓) | d: Generated file. Do not edit.
  - s: [RegisterPlugins [ifndef GENERATED_PLUGIN_REGISTRANT_ define GENERATED_PLUGIN_REGISTRANT_ include <flutterplugin_registry.h> Registers Flutter plugins.]]
- windows/runner/flutter_window.cpp (3↑ 0↓) | d: include "flutter_window.h"
  - s: []
- windows/runner/flutter_window.h (4↑ 0↓) | d: ifndef RUNNER_FLUTTER_WINDOW_H_ define RUNNER_FLUTTER_WINDOW_H_
  - s: [FlutterWindow [include <flutterflutter_view_controller.h> include <memory> include win32_window.h A window that does nothing but host a Flutter view.]]
- windows/runner/resource.h (0↑ 0↓) | d: {{NO_DEPENDENCIES}} Microsoft Visual C++ generated include file. Used by Runner.
  - s: []
- windows/runner/utils.cpp (6↑ 0↓) | d: include "utils.h"
  - s: [CreateAndAttachConsole [include utils.h include <flutter_windows.h> include <io.h> include <stdio.h> include <windows.h> include <iostream>]]
- windows/runner/utils.h (2↑ 0↓) | d: ifndef RUNNER_UTILS_H_ define RUNNER_UTILS_H_
  - s: [CreateAndAttachConsole [Creates a console for the process, and redirects stdout and stderr to it for both the runner and the Flutter library.]]
- windows/runner/win32_window.cpp (5↑ 0↓) | d: include "win32_window.h"
  - s: [EnableFullDpiSupportIfAvailable [Dynamically loads the |EnableNonClientDpiScaling| from the User32 module. This API is only needed for PerMonitor V1 awareness mode.], UnregisterWindowClass [Unregisters the window class. Should only be called if there are no instances of the window.], WindowClassRegistrar [Manages the Win32Window's window class registration.]]
- windows/runner/win32_window.h (4↑ 0↓) | d: ifndef RUNNER_WIN32_WINDOW_H_ define RUNNER_WIN32_WINDOW_H_
  - s: [Destroy [Release OS resources associated with window.], OnDestroy [Called when Destroy is called.], Point, SetChildContent [Inserts |content| into the window tree.], SetQuitOnClose [If true, closing this window will quit the application.], Size, UpdateTheme [Update the window frame's theme to match the system theme.], Win32Window [A class abstraction for a high DPI-aware Win32 Window. Intended to be inherited from by classes that wish to specialize with custom rendering and input handling], WindowClassRegistrar]

## EDGES
[android/app/src/main/kotlin/com/mindspark/iqtest/MainActivity.kt] -> [io.flutter.embedding.android.FlutterActivity]
[ios/Flutter/ephemeral/flutter_lldb_helper.py] -> [dummy, lldb]
[ios/Runner/AppDelegate.swift] -> [Flutter, UIKit]
[ios/Runner/GeneratedPluginRegistrant.m] -> [GeneratedPluginRegistrant.h, connectivity_plus, firebase_analytics, firebase_core, firebase_crashlytics, flutter_email_sender, flutter_tts, shared_preferences_foundation, speech_to_text]
[ios/Runner/Runner-Bridging-Header.h] -> [GeneratedPluginRegistrant.h]
[ios/Runner/SceneDelegate.swift] -> [Flutter, UIKit]
[ios/RunnerTests/RunnerTests.swift] -> [Flutter, UIKit, XCTest]
[lib/core/app_theme.dart] -> [package]
[lib/data/mock_questions.dart] -> [package]
[lib/main.dart] -> [core/app_theme.dart, dart, package, providers/adaptive_difficulty_provider.dart, providers/analytics_provider.dart, providers/gamification_provider.dart, providers/quiz_provider.dart, providers/social_comparison_provider.dart, providers/theme_provider.dart, providers/voice_provider.dart, screens/achievements_screen.dart, screens/answer_review_screen.dart, screens/home_screen.dart, screens/loading_screen.dart, screens/onboarding_screen.dart, screens/parental_dashboard_screen.dart, screens/quiz_history_screen.dart, screens/quiz_screen.dart, screens/result_screen.dart, screens/settings_screen.dart, screens/social_comparison_screen.dart, screens/user_info_screen.dart, screens/welcome_screen.dart]
[lib/models/llm_config.dart] -> [package]
[lib/models/prompt_template.dart] -> [dart, package]
[lib/models/question.dart] -> [json, package]
[lib/models/social_comparison.dart] -> [map, package]
[lib/models/user_progress.dart] -> [package]
[lib/providers/adaptive_difficulty_provider.dart] -> [lib/models/difficulty.dart, lib/services/adaptive_difficulty_service.dart, package]
[lib/providers/analytics_provider.dart] -> [lib/models/difficulty.dart, lib/services/analytics_service.dart, _analyticsReport, _monthlyProgress, _performanceInsights, _sessionHistory, _weeklyProgress, package, the]
[lib/providers/gamification_provider.dart] -> [lib/models/user_progress.dart, lib/services/gamification_service.dart, package]
[lib/providers/quiz_provider.dart] -> [lib/models/difficulty.dart, lib/models/question.dart, lib/models/user_info.dart, lib/services/evaluation_service.dart, lib/services/evaluator_agent.dart, lib/services/iq_calculator.dart, lib/services/quiz_storage.dart, adaptive_difficulty_provider.dart, dart, package]
[lib/providers/social_comparison_provider.dart] -> [lib/models/social_comparison.dart, lib/services/social_comparison_service.dart, package]
[lib/providers/theme_provider.dart] -> [package]
[lib/providers/voice_provider.dart] -> [lib/services/voice_service.dart, package]
[lib/screens/achievements_screen.dart] -> [lib/models/badge.dart, lib/models/user_progress.dart, lib/providers/gamification_provider.dart, package]
[lib/screens/answer_review_screen.dart] -> [lib/providers/quiz_provider.dart, package]
[lib/screens/home_screen.dart] -> [lib/models/difficulty.dart, lib/models/user_info.dart, lib/providers/quiz_provider.dart, lib/services/quiz_storage.dart, lib/utils/app_styles.dart, package]
[lib/screens/loading_screen.dart] -> [lib/core/exceptions.dart, lib/models/category.dart, lib/models/user_info.dart, lib/providers/quiz_provider.dart, lib/services/agent_manager.dart, lib/services/llm_config_service.dart, lib/services/quiz_storage.dart, package]
[lib/screens/onboarding_screen.dart] -> [package]
[lib/screens/parental_dashboard_screen.dart] -> [lib/providers/adaptive_difficulty_provider.dart, lib/providers/analytics_provider.dart, lib/providers/gamification_provider.dart, lib/widgets/performance_row.dart, lib/widgets/stat_cards.dart, package]
[lib/screens/quiz_history_screen.dart] -> [lib/providers/analytics_provider.dart, package]
[lib/screens/quiz_screen.dart] -> [lib/models/difficulty.dart, lib/providers/quiz_provider.dart, lib/providers/voice_provider.dart, package, the]
[lib/screens/result_screen.dart] -> [lib/models/difficulty.dart, lib/models/question.dart, lib/providers/analytics_provider.dart, lib/providers/gamification_provider.dart, lib/providers/quiz_provider.dart, lib/providers/social_comparison_provider.dart, lib/services/email_service.dart, lib/services/gamification_service.dart, lib/services/quiz_storage.dart, lib/widgets/stat_cards.dart, package]
[lib/screens/settings_screen.dart] -> [AI., an, package]
[lib/screens/social_comparison_screen.dart] -> [lib/models/social_comparison.dart, lib/providers/social_comparison_provider.dart, lib/widgets/stat_cards.dart, package]
[lib/screens/user_info_screen.dart] -> [lib/models/difficulty.dart, lib/models/user_info.dart, lib/providers/quiz_provider.dart, package]
[lib/screens/welcome_screen.dart] -> [lib/models/difficulty.dart, lib/providers/quiz_provider.dart, package]
[lib/services/adaptive_difficulty_service.dart] -> [lib/models/difficulty.dart, dart, package]
[lib/services/agent_interfaces.dart] -> [lib/models/category.dart, lib/models/difficulty.dart, lib/models/question.dart, evaluator_agent.dart]
[lib/services/agent_manager.dart] -> [lib/models/category.dart, lib/models/difficulty.dart, lib/models/llm_config.dart, lib/models/question.dart, lib/models/user_info.dart, agent_interfaces.dart, evaluator_agent.dart, package, question_generator_agent.dart, scorer_agent.dart]
[lib/services/analytics_service.dart] -> [lib/models/difficulty.dart, _analytics, _sessionHistory, categoryPerformance, dart, difficultyPerformance, item, jsonDecode, package, progressList, value]
[lib/services/email_service.dart] -> [package]
[lib/services/evaluation_service.dart] -> [package]
[lib/services/evaluator_agent.dart] -> [dart, package]
[lib/services/gamification_service.dart] -> [lib/models/achievement.dart, lib/models/badge.dart, lib/models/user_progress.dart, _userProgress.achievementProgress, _userProgress.earnedBadges, dart, initial, package, storage]
[lib/services/iq_calculator.dart] -> [dart, package]
[lib/services/irt_scoring_service.dart] -> [dart]
[lib/services/llm_config_service.dart] -> [dart, package]
[lib/services/llm_service.dart] -> [dart, item, package]
[lib/services/prompt_service.dart] -> [package]
[lib/services/question_generator_agent.dart] -> [package]
[lib/services/question_service.dart] -> [package]
[lib/services/quiz_storage.dart] -> [dart, package]
[lib/services/report_generation_service.dart] -> [package]
[lib/services/scorer_agent.dart] -> [lib/models/category.dart, lib/services/iq_calculator.dart, lib/services/irt_scoring_service.dart, agent_interfaces.dart, evaluator_agent.dart, normative, package]
[lib/services/social_comparison_service.dart] -> [lib/models/social_comparison.dart, dart, package]
[lib/services/voice_service.dart] -> [package]
[lib/utils/app_styles.dart] -> [package]
[lib/widgets/connectivity_banner.dart] -> [dart, package]
[lib/widgets/difficulty_chip.dart] -> [lib/models/difficulty.dart, package]
[lib/widgets/performance_row.dart] -> [package]
[lib/widgets/score_circle.dart] -> [package]
[lib/widgets/shimmer_placeholder.dart] -> [package]
[lib/widgets/stat_card.dart] -> [package]
[lib/widgets/stat_cards.dart] -> [package]
[linux/flutter/generated_plugin_registrant.cc] -> [generated_plugin_registrant.h]
[linux/flutter/generated_plugin_registrant.h] -> [flutter_linux/flutter_linux.h]
[linux/runner/main.cc] -> [my_application.h]
[linux/runner/my_application.cc] -> [flutter/generated_plugin_registrant.h, flutter_linux/flutter_linux.h, gdk/gdkx.h, my_application.h]
[linux/runner/my_application.h] -> [gtk/gtk.h]
[macos/Flutter/GeneratedPluginRegistrant.swift] -> [FlutterMacOS, Foundation, connectivity_plus, firebase_analytics, firebase_core, firebase_crashlytics, flutter_tts, shared_preferences_foundation, speech_to_text]
[macos/Runner/AppDelegate.swift] -> [Cocoa, FlutterMacOS]
[macos/Runner/MainFlutterWindow.swift] -> [Cocoa, FlutterMacOS]
[macos/RunnerTests/RunnerTests.swift] -> [Cocoa, FlutterMacOS, XCTest]
[test/iq_calculator_test.dart] -> [package]
[test/question_model_test.dart] -> [package]
[test/quiz_provider_test.dart] -> [package]
[test/widget_test.dart] -> [package]
[windows/flutter/generated_plugin_registrant.cc] -> [connectivity_plus/connectivity_plus_windows_plugin.h, firebase_core/firebase_core_plugin_c_api.h, flutter_tts/flutter_tts_plugin.h, generated_plugin_registrant.h, speech_to_text_windows/speech_to_text_windows.h]
[windows/flutter/generated_plugin_registrant.h] -> [flutter/plugin_registry.h]
[windows/runner/flutter_window.cpp] -> [flutter/generated_plugin_registrant.h, flutter_window.h, optional]
[windows/runner/flutter_window.h] -> [flutter/dart_project.h, flutter/flutter_view_controller.h, memory, win32_window.h]
[windows/runner/main.cpp] -> [flutter/dart_project.h, flutter/flutter_view_controller.h, flutter_window.h, utils.h, windows.h]
[windows/runner/utils.cpp] -> [flutter_windows.h, io.h, iostream, stdio.h, utils.h, windows.h]
[windows/runner/utils.h] -> [string, vector]
[windows/runner/win32_window.cpp] -> [EnableNonClientDpiScaling, dwmapi.h, flutter_windows.h, resource.h, win32_window.h]
[windows/runner/win32_window.h] -> [functional, memory, string, windows.h]