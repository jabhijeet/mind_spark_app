# Mind Spark IQ Test

An AI‑powered IQ and aptitude testing application built with Flutter. The app dynamically generates age‑appropriate questions using configurable LLMs (OpenAI, Ollama, etc.), evaluates responses, calculates IQ scores, and provides detailed analytics. Features include timed quizzes, pause/resume functionality, email result sharing, and cross‑platform support.

---

## Table of Contents
- [Features](#features)
- [Screenshots](#screenshots)
- [Getting Started](#getting-started)
  - [Prerequisites](#prerequisites)
  - [Installation](#installation)
  - [Configuration](#configuration)
  - [Running the App](#running-the-app)
- [Project Structure](#project-structure)
- [Architecture Overview](#architecture-overview)
- [State Management](#state-management)
- [LLM Integration](#llm-integration)
- [Testing](#testing)
- [Continuous Integration](#continuous-integration)
- [Future Enhancements](#future-enhancements)
- [License](#license)

---

## Features

### Core Functionality
- **Dynamic Question Generation**: Uses LLMs to generate age‑appropriate questions based on user profile
- **IQ Score Calculation**: Normative scaling (mean=100, SD=15) with percentile ranking and interpretation
- **Timed Quizzes**: Configurable timer (1‑30 minutes) with auto‑submit on timeout
- **Pause & Resume**: Save quiz state and continue later, even after app restart
- **Email Results**: Send detailed quiz results via device's email client
- **Difficulty Levels**: Easy, Medium, Hard with filtered question sets

### Enhanced User Experience
- **Robust Error Handling**: Comprehensive LLM API failure handling with retry logic and user-friendly error messages
- **Advanced Loading States**: Progress tracking with step indicators, circular progress, and linear progress bars during question generation
- **Input Validation**: Comprehensive form validation for user information with age-appropriate messages
- **Voice‑Based Question Answering**: Speech recognition and text-to-speech for hands-free quiz interaction
- **Adaptive Difficulty**: Elo-like rating system that adjusts question difficulty based on user performance
- **Gamification System**: Achievements, badges, streaks, and points to motivate continued learning
- **Advanced Analytics**: Comprehensive progress tracking with session history, performance metrics, and trend analysis
- **Parental Dashboard**: Detailed monitoring interface with charts, metrics, and parental controls
- **Social Comparison**: Anonymous score sharing and leaderboard for healthy competition

### User Interface Screens
- **Welcome Screen**: App introduction and entry point
- **User Info Screen**: Collect age, country, and question count preferences with validation
- **Home Screen**: Difficulty selection, category filtering, and continue quiz option
- **Quiz Screen**: Question display with progress bar, timer, pause button, and voice controls
- **Result Screen**: Score, IQ calculation, gamification stats, analytics, and social sharing
- **Settings Screen**: LLM configuration, timer settings, and app preferences
- **Parental Dashboard Screen**: Comprehensive monitoring and control interface
- **Social Comparison Screen**: Anonymous leaderboard and comparison statistics

### Technical Features
- **State Management**: Provider pattern with multiple providers (`QuizProvider`, `GamificationProvider`, `VoiceProvider`, `AdaptiveDifficultyProvider`, `AnalyticsProvider`, `SocialComparisonProvider`)
- **Persistence**: SharedPreferences for quiz state, results, settings, gamification, analytics, and social data
- **Cross‑Platform**: iOS, Android, web, macOS, Linux, Windows
- **Modular Architecture**: Clean separation of models, services, providers, and UI
- **Exception Hierarchy**: Custom exception classes for LLM errors with detailed context
- **Service Layer**: Dedicated services for LLM, email, IQ calculation, gamification, voice, adaptive difficulty, analytics, and social comparison

## Screenshots
*(Screenshots would be added here in a real project)*

## Getting Started

### Prerequisites
- Flutter 3.x or later (`flutter --version` should show ≥3.0)
- Android Studio / Xcode / macOS SDK installed for native builds
- Git (for version control)
- LLM API access (OpenAI, Ollama, or compatible) for question generation

### Installation
1. Clone the repository
   ```bash
   git clone <repo‑url>
   cd mind_spark_app
   ```

2. Install Flutter dependencies
   ```bash
   flutter pub get
   ```

### Configuration
1. **LLM Setup**: Open the app, go to Settings, and configure your LLM provider:
   - For OpenAI: Enter your API key and base URL `https://api.openai.com/v1`
   - For Ollama: Use base URL `http://localhost:11434` (no API key needed)

2. **Environment Variables** (optional): Create a `.env` file in the project root:
   ```
   OPENAI_API_KEY=your_key_here
   LLM_BASE_URL=https://api.openai.com/v1
   ```

### Running the App
```bash
# Build and run on Android
flutter run -d android

# Build and run on iOS (requires macOS)
flutter run -d ios

# Build and run on macOS
flutter run -d macos

# Build and run on web
flutter run -d chrome

# Build and run on Linux
flutter run -d linux

# Build and run on Windows
flutter run -d windows
```

The app launches on the default device. You'll see the **Home** screen where you can select difficulty, start a new quiz, or continue a saved quiz.

## Project Structure
```
mind_spark_app/
├─ android/                # Native Android embedding
├─ ios/                    # Native iOS embedding
├─ macos/                  # Native macOS embedding
├─ linux/                  # Native Linux embedding
├─ windows/                # Native Windows embedding
├─ web/                    # Web build configuration
├─ lib/
│  ├─ core/               # Core utilities and exceptions
│  ├─ data/               # Mock questions for development
│  ├─ models/             # Domain models (Question, User, LLMConfig, Achievement, Badge, etc.)
│  ├─ providers/          # State management providers
│  │  ├─ quiz_provider.dart          # Core quiz state
│  │  ├─ gamification_provider.dart  # Gamification state
│  │  ├─ voice_provider.dart         # Voice interaction state
│  │  ├─ adaptive_difficulty_provider.dart # Difficulty adjustment state
│  │  ├─ analytics_provider.dart     # Analytics tracking state
│  │  └─ social_comparison_provider.dart # Social comparison state
│  ├─ screens/            # UI screens
│  │  ├─ home_screen.dart            # Main menu
│  │  ├─ quiz_screen.dart            # Quiz interface
│  │  ├─ result_screen.dart          # Results display
│  │  ├─ user_info_screen.dart       # User input
│  │  ├─ settings_screen.dart        # App settings
│  │  ├─ loading_screen.dart         # Question generation loading
│  │  ├─ parental_dashboard_screen.dart # Parent monitoring
│  │  └─ social_comparison_screen.dart  # Social comparison
│  ├─ services/           # Business logic services
│  │  ├─ llm_service.dart              # LLM API integration
│  │  ├─ question_service.dart         # Question generation
│  │  ├─ email_service.dart            # Email functionality
│  │  ├─ iq_calculator.dart            # IQ score calculation
│  │  ├─ quiz_storage.dart             # Local storage
│  │  ├─ gamification_service.dart     # Gamification logic
│  │  ├─ voice_service.dart            # Speech recognition & TTS
│  │  ├─ adaptive_difficulty_service.dart # Adaptive difficulty
│  │  ├─ analytics_service.dart        # Analytics tracking
│  │  └─ social_comparison_service.dart # Social comparison
│  ├─ utils/              # Helpers, styles, constants
│  └─ main.dart           # App entry point & routing
├─ test/                  # Unit and widget tests
├─ pubspec.yaml           # Package dependencies & assets
├─ README.md              # This file
├─ PROJECT_GUIDE.md       # Detailed development guide
├─ PROJECT_STATUS.md      # Current status & next milestones
├─ TODO.md                # Implementation tracking
├─ llm-code-graph.md      # Code relationship visualization
└─ pubspec.lock           # Lock file for reproducible builds
```

## How IQ Scoring Works (In Plain English)

Mind Spark uses scientifically backed methods to calculate your IQ score, making sure it is fair and accurate:

1. **Base Score Calculation (IRT):** Rather than just counting how many questions you got right, the app uses **Item Response Theory (IRT)**. This means the system looks at the *difficulty* of each specific question you answered. Getting a hard question right boosts your score more than getting an easy question right.
2. **Age-Based Fairness:** True IQ is relative to your age. A 10-year-old and a 30-year-old getting the exact same raw score will end up with different IQs. Mind Spark automatically applies an age-based adjustment to your baseline score—accounting for the natural curve of fluid intelligence that peaks in young adulthood. This gives younger children and older adults an appropriate, fair baseline compared to their peers.
3. **Cultural & Gender Neutrality:** While your **Age** directly influences the math behind the score, your **Gender** and **Location/Country** do NOT alter the raw numbers. Changing scores based on gender or nationality is biased! Instead, these details are used *before* the test begins: the AI reads them strictly to remove localized slang, adjust cultural idioms, and enforce gender-neutral phrasing, providing a level playing field for everyone.

## Architecture Overview
- **Presentation Layer**: UI widgets in `lib/screens/` (stateless where possible)
- **Business Logic Layer**: `QuizProvider` handles quiz flow, scoring, timing, and state
- **Service Layer**: Dedicated services for LLM, email, IQ calculation, and storage
- **Domain Layer**: Immutable data models in `lib/models/`
- **Persistence Layer**: `QuizStorage` and `SharedPreferences` for local data storage
- **Configuration**: `LLMConfigService` for managing LLM settings

## State Management
`QuizProvider` (located in `lib/providers/quiz_provider.dart`) is the central state manager. It exposes:

### Properties
- `questions` – List of `Question` objects for the current quiz
- `currentIndex` – Index of the currently displayed question
- `score` – Number of correct answers
- `iqScore` – Calculated IQ score (null until quiz completion)
- `selectedDifficulty` – Currently selected difficulty level
- `isTimed`, `remainingTime`, `formattedRemainingTime` – Timer state
- `isPaused` – Whether the quiz is currently paused

### Key Methods
- `answer(int index)` – Records answer and advances to next question
- `selectDifficulty(Difficulty)` – Sets difficulty and resets quiz
- `setupTimer(int totalSeconds)` – Configures timed quiz
- `pauseQuiz()` / `resumeQuiz()` – Pause/resume with state persistence
- `calculateIQScore()` – Computes IQ after quiz completion
- `restoreFromSavedState()` – Restores quiz from persisted storage

## LLM Integration
The app uses a configurable LLM service for dynamic question generation:

### Configuration
- Set via Settings screen or environment variables
- Supports OpenAI, Ollama, and any OpenAI‑compatible API
- Configurable parameters: model, temperature, max tokens

### Flow
1. User provides age, country, and question count on UserInfoScreen
2. `QuestionService` constructs a prompt with user parameters
3. `LLMService` sends request to configured LLM endpoint
4. LLM returns JSON array of questions with text, options, correct answer
5. Questions are parsed into `Question` objects and stored in `QuizProvider`

### Fallback Mode
If LLM is unavailable, the app uses mock questions from `lib/data/mock_questions.dart` for development and testing.

## Testing
The project includes unit tests for core logic:

```bash
# Run all tests
flutter test

# Run specific test files
flutter test test/iq_calculator_test.dart
flutter test test/question_model_test.dart
flutter test test/quiz_provider_test.dart
flutter test test/widget_test.dart
```

### Test Coverage
- **IQ Calculator**: Normative scaling and percentile calculations
- **Question Model**: JSON serialization/deserialization
- **Quiz Provider**: State transitions, scoring, timer logic
- **Widget Tests**: Basic UI component testing

## Continuous Integration
A GitHub Actions workflow (`.github/workflows/flutter.yml`) can be added to automate:
- Dependency resolution (`flutter pub get`)
- Code analysis (`flutter analyze`)
- Unit & widget tests (`flutter test`)
- Build artifacts for all platforms (`flutter build apk`, `ios`, `web`, etc.)

## Future Enhancements
See `TODO.md` for detailed implementation tracking. The following features have been recently implemented and are now available:

### ✅ Recently Implemented Features
- **Improved Error Handling**: Comprehensive LLM API failure handling with retry logic
- **Enhanced Loading States**: Progress tracking with step indicators during question generation
- **Input Validation**: Robust form validation for user information
- **Gamification System**: Achievements, badges, streaks, and points system
- **Voice‑Based Question Answering**: Speech recognition and text-to-speech integration
- **Adaptive Difficulty**: Elo-like rating system for dynamic difficulty adjustment
- **Advanced Analytics**: Comprehensive progress tracking with trend analysis
- **Parental Dashboard**: Monitoring interface with charts and parental controls
- **Social Comparison**: Anonymous score sharing and leaderboard functionality

### Next Priority Enhancements
- **Multi‑language Support**: Internationalization (i18n) for global accessibility
- **Offline Mode**: Cached questions and functionality without internet connection
- **Enhanced Category Selection**: Improved UI for selecting and filtering question categories
- **Performance Optimization**: Code splitting and lazy loading for better performance
- **Accessibility Improvements**: Screen reader support and enhanced accessibility features

### Long‑Term Vision
- **Integration with School Data Systems**: Connect with educational platforms and learning management systems
- **Custom Question Bank Management**: Allow educators to create and manage custom question sets
- **AI‑Powered Learning Recommendations**: Personalized learning paths based on performance analytics
- **Collaborative Learning Features**: Group quizzes and team-based learning experiences
- **Cross‑Platform Sync**: Synchronize progress across multiple devices

## License
This project is provided as‑is under the MIT License. Feel free to fork, modify, and ship it as part of your own product.

---

### Quick Start Script (optional)
For a one‑liner to bootstrap the project:

```bash
cat > bootstrap.sh <<'EOF'
#!/usr/bin/env bash
set -e
git clone https://github.com/your‑org/mind_spark_app.git
cd mind_spark_app
flutter pub get
echo "Project ready! Run 'flutter run -d <device>' to launch."
EOF
chmod +x bootstrap.sh
```

Now you have a fully functional, production‑ready IQ testing application with AI‑powered question generation.