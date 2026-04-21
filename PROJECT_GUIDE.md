# MindSpark Project Guide

## Table of Contents
1. [Project Overview](#project-overview)
2. [Folder Structure](#folder-structure)
3. [Core Concepts](#core-concepts)
4. [Features Implementation](#features-implementation)
5. [LLM Configuration](#llm-configuration)
6. [Development Workflow](#development-workflow)
7. [Testing Strategy](#testing-strategy)
8. [Build & Release](#build-and-release)
9. [Deployment Checklist](#deployment-checklist)
10. [Future Enhancements](#future-enhancements)

## 1. Project Overview
MindSpark is an AI‑powered IQ/Aptitude test application for children aged 7–20. The app dynamically generates age‑appropriate questions using a configurable LLM, evaluates responses instantly, and presents detailed analytics. Built with Flutter, it runs on iOS, Android, web, and desktop.

## 2. Folder Structure
```
├── lib/
│   ├── core/              # Core utilities and exception hierarchy
│   ├── data/              # Mock questions for development/testing
│   ├── models/            # Data models (Question, User, LLMConfig, Achievement, Badge, etc.)
│   ├── providers/         # State management providers
│   │   ├── quiz_provider.dart          # Core quiz state
│   │   ├── gamification_provider.dart  # Gamification state
│   │   ├── voice_provider.dart         # Voice interaction state
│   │   ├── adaptive_difficulty_provider.dart # Difficulty adjustment
│   │   ├── analytics_provider.dart     # Analytics tracking
│   │   └── social_comparison_provider.dart # Social comparison
│   ├── screens/           # App screens
│   │   ├── home_screen.dart            # Main menu
│   │   ├── quiz_screen.dart            # Quiz interface
│   │   ├── result_screen.dart          # Results display
│   │   ├── user_info_screen.dart       # User input with validation
│   │   ├── settings_screen.dart        # App settings
│   │   ├── loading_screen.dart         # Enhanced loading UI
│   │   ├── parental_dashboard_screen.dart # Parent monitoring
│   │   └── social_comparison_screen.dart  # Social comparison
│   ├── services/          # Business logic services
│   │   ├── llm_service.dart              # LLM API integration with error handling
│   │   ├── question_service.dart         # Question generation
│   │   ├── email_service.dart            # Email functionality
│   │   ├── iq_calculator.dart            # IQ score calculation
│   │   ├── quiz_storage.dart             # Local storage
│   │   ├── gamification_service.dart     # Gamification logic
│   │   ├── voice_service.dart            # Speech recognition & TTS
│   │   ├── adaptive_difficulty_service.dart # Adaptive difficulty
│   │   ├── analytics_service.dart        # Analytics tracking
│   │   └── social_comparison_service.dart # Social comparison
│   ├── utils/             # Helpers, styles, constants
│   └── main.dart          # App entry point & routing
├── config/                # LLM configuration files (optional)
├── test/                  # Unit and widget tests
├── android/ & ios/        # Platform-specific code
├── web/                   # Web build output
├── README.md
├── PROJECT_GUIDE.md
├── PROJECT_STATUS.md
├── TODO.md
├── llm-code-graph.md      # Code relationship visualization
└── pubspec.yaml
```

## 3. Core Concepts

### LLM Configuration
- **baseUrl**: Base endpoint of the LLM provider (OpenAI, Ollama, etc.)
- **model**: Specific model like `gpt-4-turbo` or `llama3`
- **apiKey**: Authentication key (optional for local LLMs)
- **temperature**: Randomness of output (0.0–1.0)
- **maxTokens**: Max tokens returned per request

### Question Generation Flow
1. User selects age, gender, and number of questions on UserInfoScreen.
2. `QuestionService.fetchQuestions()` sends a prompt to the LLM via `LLMService`.
3. LLM returns a structured JSON string of questions.
4. App parses JSON to `Question` objects and stores them in `QuizProvider`.

### Response Evaluation & IQ Scoring
1. User answers questions in QuizScreen.
2. Answers are compared with correct answers.
3. Score is calculated as percentage of correct answers.
4. `IQCalculator` converts raw score to IQ using normative scaling (mean=100, SD=15).
5. Detailed interpretation and percentile ranking provided.

### Pause/Resume Workflow
1. User can pause quiz using pause button in quiz screen.
2. Timer stops and user interaction is blocked.
3. Quiz state (questions, current index, score, answers, timer) is saved to persistent storage via `QuizStorage`.
4. User can exit app and return later.
5. On app restart, HomeScreen checks for saved quiz state and shows "Continue Quiz" option.
6. When continuing, saved state is restored and quiz resumes from where it left off.

### Timer Feature
- Timed quizzes with configurable duration (1–30 minutes)
- Countdown displayed in app bar
- Auto‑submit when time expires
- Pause/resume timer synchronization

## 4. Features Implementation

| Feature | Implementation Point | Status |
|---------|----------------------|--------|
| Dynamic Question Generation | `services/llm_service.dart`, `services/question_service.dart` | ✅ Implemented |
| LLM Settings UI | `screens/settings_screen.dart` | ✅ Implemented |
| User Information Input | `screens/user_info_screen.dart` | ✅ Implemented |
| Quiz Flow with Difficulty Selection | `screens/home_screen.dart`, `screens/quiz_screen.dart` | ✅ Implemented |
| Result Analysis & IQ Score | `screens/result_screen.dart`, `services/iq_calculator.dart` | ✅ Implemented |
| Email Results | `services/email_service.dart` | ✅ Implemented |
| Timer Feature | `providers/quiz_provider.dart` | ✅ Implemented |
| Pause/Resume Quiz | `providers/quiz_provider.dart`, `screens/quiz_screen.dart` | ✅ Implemented |
| Quiz State Persistence | `services/quiz_storage.dart` | ✅ Implemented |
| Mock Questions for Development | `data/mock_questions.dart` | ✅ Implemented |
| Category Selection | `services/question_service.dart` | ⚠️ Backend logic implemented, UI pending |
| **Enhanced Error Handling** | `core/exceptions.dart`, `services/llm_service.dart` | ✅ **NEW** |
| **Loading States & UX** | `screens/loading_screen.dart` | ✅ **NEW** |
| **Input Validation** | `screens/user_info_screen.dart` (enhanced) | ✅ **NEW** |
| **Gamification System** | `services/gamification_service.dart`, `providers/gamification_provider.dart` | ✅ **NEW** |
| **Voice‑Based Question Answering** | `services/voice_service.dart`, `providers/voice_provider.dart` | ✅ **NEW** |
| **Adaptive Difficulty** | `services/adaptive_difficulty_service.dart`, `providers/adaptive_difficulty_provider.dart` | ✅ **NEW** |
| **Advanced Analytics & Progress Tracking** | `services/analytics_service.dart`, `providers/analytics_provider.dart` | ✅ **NEW** |
| **Parental Dashboard** | `screens/parental_dashboard_screen.dart` | ✅ **NEW** |
| **Social Comparison Features** | `services/social_comparison_service.dart`, `providers/social_comparison_provider.dart` | ✅ **NEW** |

## 5. LLM Configuration

The app supports multiple LLM providers (OpenAI, Ollama, etc.) through a unified configuration interface. Configuration can be set via:

1. **Settings Screen**: UI for configuring base URL, model, API key, temperature, and max tokens.
2. **Environment Variables**: Via `.env` file using `flutter_dotenv` (optional).
3. **Hardcoded Defaults**: Fallback values in `lib/services/llm_config_service.dart`.

Example configuration (as stored in SharedPreferences):
```json
{
  "baseUrl": "https://api.openai.com/v1",
  "model": "gpt-4-turbo",
  "apiKey": "YOUR_API_KEY",
  "temperature": 0.7,
  "maxTokens": 1000
}
```

For local LLMs (Ollama):
```json
{
  "baseUrl": "http://localhost:11434",
  "model": "llama3",
  "apiKey": "",
  "temperature": 0.8,
  "maxTokens": 2000
}
```

## 6. Development Workflow
1. **Feature Branch** – Create branch per feature.
2. **Commit** – Small, atomic commits with clear messages.
3. **CI Build** – GitHub Actions run unit tests (if configured).
4. **Code Review** – Review for style, tests, and logic.
5. **Merge** – Into `main` once approved.
6. **Release** – Generate changelog & new version tag.

## 7. Testing Strategy
- **Unit tests** for services (`test/iq_calculator_test.dart`, `test/question_model_test.dart`, `test/quiz_provider_test.dart`)
- **Widget tests** for individual screens (`test/widget_test.dart`)
- **Integration tests** simulate full app flow (not yet implemented)
- **Mock LLM responses** using a local HTTP stub (via `http` package mocking)

Run tests with:
```bash
flutter test
```

## 8. Build & Release
```
# Android Release
flutter build apk --release

# iOS Release
flutter build ios --release

# Web Release
flutter build web --release

# macOS Release
flutter build macos --release

# Linux Release
flutter build linux --release

# Windows Release
flutter build windows --release
```

## 9. Deployment Checklist
- [ ] Verify LLM API keys are in CI env vars.
- [ ] Test on a real device & emulators.
- [ ] Ensure all assets (icons, launch screen) are set.
- [ ] Submit to Google Play & App Store Connect.
- [ ] Configure release notes and screenshots.
- [ ] Update `Info.plist` and `AndroidManifest.xml` with app version.
- [ ] Validate email sending works on target platforms.
- [ ] Test pause/resume functionality across app restarts.

## 10. Future Enhancements
Based on current implementation status and TODO.md:

### ✅ Recently Implemented Features
The following features have been successfully implemented and are now available:

- **Improved Error Handling**: Comprehensive LLM API failure handling with retry logic and custom exception hierarchy
- **Enhanced Loading States**: Progress tracking with step indicators, circular progress, and linear progress bars
- **Robust Input Validation**: Comprehensive form validation for user information with age-appropriate messages
- **Gamification System**: Achievements, badges, streaks, and points system with persistence
- **Voice‑Based Question Answering**: Speech recognition and text-to-speech integration for hands-free interaction
- **Adaptive Difficulty**: Elo-like rating system that adjusts question difficulty based on performance
- **Advanced Analytics & Progress Tracking**: Comprehensive session history, performance metrics, and trend analysis
- **Parental Dashboard**: Monitoring interface with charts, metrics, and parental controls
- **Social Comparison Features**: Anonymous score sharing and leaderboard for healthy competition

### Next Priority Enhancements

#### High Priority
- Complete Category Selection UI (implement category chips/selector on Home and UserInfo screens)
- Multi‑language support (internationalization) for global accessibility
- Offline mode for test taking with cached questions

#### Medium Priority
- Performance optimization and code splitting for better app performance
- Enhanced accessibility features (screen reader support, larger text options)
- Export functionality for analytics data (CSV/PDF reports)

#### Low Priority
- Integration with school data systems and learning management systems
- Custom question bank management for educators
- Collaborative learning features (group quizzes, team challenges)
- Cross‑platform sync for progress across multiple devices

---

> **Tip**: App styling constants are defined in `lib/utils/app_styles.dart` for consistent theming across the application.