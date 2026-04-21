# Mind Spark App Todo List

## 🚨 Critical UX Issues

### Onboarding & Navigation
- [ ] **Add onboarding experience for first-time users** — App jumps straight to `HomeScreen`. The `WelcomeScreen` exists but is never the initial route. Add 2‑3 intro slides and store a `hasSeenOnboarding` flag in SharedPreferences.

### Layout & Overflow
- [ ] **Make `ResultScreen` scrollable** — Body uses a `Column` without `SingleChildScrollView`. With IQ card, gamification stats, social buttons, and previous score, content overflows on smaller screens.
- [ ] **Make `HomeScreen` scrollable** — Same issue: saved quiz card + difficulty chips + timer settings + start button + recent results can overflow. Wrap in `SingleChildScrollView`.

### Stubbed Functionality
- [ ] **Implement actual quiz time tracking** — 4 inline `TODO` comments in `result_screen.dart` hardcode time to `0` or `30.0s`. Track `DateTime.now()` at quiz start, pass elapsed seconds to analytics and social comparison. This breaks parental dashboard data accuracy.
- [ ] **Pass `UserInfo` to `EmailService`** — Email call passes `userInfo: null` (result_screen.dart:261). Store `UserInfo` in `QuizProvider` during setup and forward it.

---

## 🏗️ Architectural: Three Mini-Agents Implementation

### Analysis Summary
The project partially implements the "LLM-Powered Adaptive IQ Test" three mini-agents concept but has significant gaps:
1. **Question Generator (🧩)**: Partially implemented but categories don't match specification
2. **Evaluator (⚖️)**: Basic answer checking exists but missing LLM-based reasoning and difficulty adjustment
3. **Scorer (📊)**: Well implemented but not clearly separated as an agent

### Phase 1: Question Generator Refactoring
- [ ] **Update categories to match specification** — Change from 'Logical Reasoning', 'Quantitative Aptitude', etc. to: Patterns, Sequences, Analogies (logic-based), Visual/spatial reasoning
- [ ] **Update `PromptTemplate` categories** — Modify `lib/models/prompt_template.dart` default categories
- [ ] **Update `QuestionService` category handling** — Ensure new categories are supported in question generation
- [ ] **Add UI for new categories** — Update category selection UI on `UserInfoScreen` or `HomeScreen`

### Phase 2: Implement LLM-Based Evaluator Agent
- [ ] **Create `EvaluatorService`** — New service that uses LLM for answer evaluation with reasoning explanation
- [ ] **Integrate evaluator prompts** — Use existing `PromptService` evaluator templates in actual evaluation flow
- [ ] **Replace simple answer checking** — Update `QuizProvider.answer()` to use `EvaluatorService` instead of index comparison
- [ ] **Add reasoning display** — Show LLM-generated reasoning explanations in answer review screen
- [ ] **Implement LLM-based difficulty adjustment** — Use evaluator's difficulty recommendations instead of Elo-rating only

### Phase 3: Architectural Refactoring
- [ ] **Create clear agent interfaces** — Define `QuestionGeneratorAgent`, `EvaluatorAgent`, `ScorerAgent` interfaces
- [ ] **Separate agent responsibilities** — Refactor existing services to align with agent boundaries
- [ ] **Implement agent coordination** — Create `AgentCoordinator` service to manage agent interactions
- [ ] **Update dependency injection** — Ensure agents are properly injected where needed

### Phase 4: Integration & Testing
- [ ] **Update quiz flow** — Modify `QuizScreen` to use three-agent architecture
- [ ] **Add agent visualization** — Optional: Show agent activity in UI for transparency
- [ ] **Write unit tests** — Test each agent independently
- [ ] **Integration testing** — Test full three-agent workflow

### Phase 5: Performance Optimization
- [ ] **Cache evaluator responses** — Store LLM evaluation results to reduce API calls
- [ ] **Optimize agent communication** — Ensure efficient data flow between agents
- [ ] **Add fallback mechanisms** — Handle LLM failures gracefully with fallback to simpler evaluation

---


## ⚠️ High Priority UX Improvements

### Missing Screens & Features
- [ ] **Create Achievements/Badges screen** — The "View" action in reward notifications does nothing (`// TODO: Navigate to achievements screen`). Users earn badges but can't browse their collection. Add `AchievementsScreen` with progress bars and earned/locked states.
- [ ] **Add post‑quiz answer review** — After quiz, users see only score. Add a "Review Answers" button showing each question with correct/wrong highlighting.
- [ ] **Complete Category Selection UI** — `QuestionService` backend supports categories but no UI exists to select them. Add category chips on `UserInfoScreen` or `HomeScreen`.

### Visual Consistency
- [ ] **Replace hardcoded `Colors.*` with theme‑aware colors** — Many screens use raw `Colors.green`, `Colors.red`, `Colors.blue`, `Colors.amber`, etc. instead of `colorScheme`, breaking dark mode. Affected: `quiz_screen.dart`, `result_screen.dart`, `loading_screen.dart`, `parental_dashboard_screen.dart`, `social_comparison_screen.dart`.

### Safety & Data Integrity
- [ ] **Add confirmation dialog before starting new quiz when saved quiz exists** — "Start Quiz" button ignores saved quiz state. User can accidentally overwrite a paused quiz.
- [ ] **Fix misleading quiz exit dialog** — Says "Your progress will be lost" but progress is auto‑saved via `QuizStorage`. Change message and ensure state is saved on exit.

---

## 🔧 Medium Priority UX Improvements

### Engagement & Polish
- [ ] **Add haptic feedback on answer selection** — `HapticFeedback.lightImpact()` on correct, `HapticFeedback.heavyImpact()` on wrong.
- [ ] **Add sound effects** — Optional correct/wrong answer sounds, quiz completion fanfare.
- [ ] **Add page transitions and micro‑animations** — Hero animations for score circle, slide/fade transitions, confetti for perfect scores.
- [ ] **Add shimmer loading placeholders** — Replace plain `CircularProgressIndicator` on Parental Dashboard and Social Comparison screens.

### Quiz Flow
- [ ] **Allow users to skip/flag questions** — Add "Skip" button and question navigation dots or grid to jump between questions.
- [ ] **Handle long question text** — Make question + options area scrollable on `QuizScreen` to prevent squeeze on long questions.

### Connectivity
- [ ] **Add offline/connectivity indicator** — Show connectivity banner when offline, disable "Generate Test" button with explanation, cache previously generated questions.

### Code Quality
- [ ] **Extract reusable widgets** — `lib/widgets/` is empty. Extract shared patterns: `StatCard`, `DifficultyChip`, `PerformanceRow`, `ScoreCircle` to reduce duplication across screens.

### Validation Fix
- [ ] **Fix age > 20 validation UX** — Returns error string `'optimized for ages 7-20, but you can continue'` which appears as red error and blocks submission. Should return `null` (pass validation) and show an informational banner instead.

---

## 💡 Low Priority / Nice‑to‑Have

- [ ] **Add branded splash screen** — App shows default white screen on launch.
- [ ] **Add quiz history list** — Only most recent result shown on home. `AnalyticsProvider` stores session history but no UI to browse past quizzes.
- [ ] **Add contextual help tooltips / help screen** — Complex features (IQ scoring, adaptive difficulty) have no user‑facing explanations.
- [ ] **Add "About" section in Settings** — Show app version, open‑source licenses, privacy policy, terms of service links.
- [ ] **Wire up Firebase Crashlytics** — Dependencies exist in `pubspec.yaml` but `main.dart` has `// TODO: Send to crash reporting service`. Crashlytics is not initialized.
- [ ] **Load `.env` file at startup** — `flutter_dotenv` is a dependency but `.env` is commented out in `pubspec.yaml` assets and `dotenv.load()` is never called. Environment variable config documented in README doesn't work.
- [ ] **Add pull‑to‑refresh** — Social comparison and parental dashboard data could be stale. Add `RefreshIndicator`.

---

## 🏗️ Technical Debt

- [ ] Default user ID is hardcoded as `'default_user'` (`main.dart:43`) — all gamification data goes to one user
- [ ] `DropdownButtonFormField` uses deprecated `initialValue` — should use `value` prop
- [ ] Test coverage is ~40% — risk of regressions
- [ ] No integration or end‑to‑end tests exist
- [ ] Implement Multi‑language Support (i18n) framework and basic translations
- [ ] Verify accessibility compliance (WCAG) — semantic labels, contrast ratios
- [ ] Performance optimization for low‑end devices

---

## 📝 Documentation

- [ ] Document Item Response Theory (IRT) scoring logic
- [ ] Write user guide for Parental Dashboard features
- [ ] Add code comments for adaptive difficulty algorithm

---

## 🚀 Deployment

- [ ] Set up CI/CD pipeline for automated builds
- [ ] Prepare store assets (screenshots, descriptions)

---

## ✅ Completed Tasks (April 2026)

### Core Features
- [x] Dynamic Question Generation (LLM & Mock fallback)
- [x] IQ Score Calculation & Interpretation
- [x] Timer Feature & Pause/Resume Functionality
- [x] Quiz State Persistence
- [x] Email Results Integration
- [x] Difficulty Selection System

### Advanced Enhancements
- [x] **Gamification System**: Achievements, badges, streaks, and points
- [x] **Parental Dashboard**: Progress monitoring UI with analytics
- [x] **Voice Interaction & TTS**: Speech recognition and text-to-speech
- [x] **Adaptive Difficulty**: Elo-based dynamic scaling
- [x] **Social Comparison**: Anonymous leaderboards and sharing
- [x] **Enhanced Error Handling**: Custom exceptions and retry logic
- [x] **Advanced Analytics**: Trend analysis and session history
- [x] **IRT Scoring**: Item Response Theory based psychometric scoring
- [x] **Report Generation**: Detailed reports for parents/users
- [x] **Input Validation**: Robust form validation and user feedback
- [x] **Dark Theme**: Light/Dark mode with `ThemeProvider` and `AppTheme`