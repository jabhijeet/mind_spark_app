# Three Mini-Agents Implementation - Actionable Tasks

## Priority 1: Category System Refactoring

### Task 1.1: Update PromptTemplate Categories
**File**: `lib/models/prompt_template.dart`
**Changes**:
1. Update default categories in `PromptTemplate` constructor (line ~26):
   ```dart
   categories: const ['Patterns', 'Sequences', 'Analogy', 'Visual/Spatial Reasoning'],
   ```
2. Update system prompt to mention these specific categories
3. Update user prompt template to use new categories

### Task 1.2: Create Category Enum
**File**: `lib/models/category.dart` (new file)
**Content**:
```dart
enum QuestionCategory {
  patterns('Patterns', 'Identify and complete patterns'),
  sequences('Sequences', 'Continue number or shape sequences'),
  analogy('Analogy', 'Solve analogies (A:B as C:?)'),
  visualSpatial('Visual/Spatial Reasoning', 'Solve spatial and visual problems');

  final String displayName;
  final String description;

  const QuestionCategory(this.displayName, this.description);

  static List<QuestionCategory> get all => values.toList();
  
  static QuestionCategory? fromString(String name) {
    return values.firstWhereOrNull(
      (e) => e.name == name.toLowerCase() || 
             e.displayName.toLowerCase() == name.toLowerCase()
    );
  }
}
```

### Task 1.3: Update Question Model
**File**: `lib/models/question.dart`
**Changes**:
1. Import `QuestionCategory` enum
2. Update `Question` class to use `QuestionCategory` instead of `String` for category
3. Update `toJson`/`fromJson` methods to handle enum serialization

### Task 1.4: Update QuestionService
**File**: `lib/services/question_service.dart`
**Changes**:
1. Update `fetchQuestions` method to accept `List<QuestionCategory>` instead of `List<String>`
2. Update cache key generation to handle enum categories
3. Update LLM service call to convert categories to strings

## Priority 2: LLM-Based Evaluator Agent

### Task 2.1: Create EvaluatorService
**File**: `lib/services/evaluator_service.dart` (new file)
**Structure**:
```dart
class EvaluatorService {
  final LLMService llmService;
  
  Future<EvaluationResult> evaluateAnswer({
    required Question question,
    required int userAnswerIndex,
    required Map<String, dynamic> userContext,
  });
  
  class EvaluationResult {
    final bool isCorrect;
    final String reasoning;
    final DifficultyAdjustment adjustment;
    final Difficulty nextDifficulty;
    final double confidence;
  }
  
  enum DifficultyAdjustment { increase, decrease, maintain }
}
```

### Task 2.2: Update QuizProvider
**File**: `lib/providers/quiz_provider.dart`
**Changes**:
1. Add `EvaluatorService` dependency
2. Modify `answer` method to use evaluator
3. Store evaluation results with answers
4. Update score calculation based on evaluator correctness

### Task 2.3: Create Evaluation Display Widget
**File**: `lib/widgets/evaluation_display.dart` (new file)
**Purpose**: Show reasoning explanations and difficulty adjustments

## Priority 3: Agent Architecture

### Task 3.1: Define Agent Interfaces
**File**: `lib/core/agents.dart` (new file)
**Content**:
```dart
abstract class Agent {
  String get agentName;
  Future<void> initialize();
}

abstract class QuestionGeneratorAgent implements Agent {
  Future<List<Question>> generateQuestions({
    required int count,
    required List<QuestionCategory> categories,
    required Difficulty difficulty,
    Map<String, dynamic>? userParams,
  });
}

abstract class EvaluatorAgent implements Agent {
  Future<EvaluationResult> evaluate({
    required Question question,
    required int userAnswerIndex,
    required Map<String, dynamic> userContext,
  });
}

abstract class ScorerAgent implements Agent {
  Future<void> recordAnswer(EvaluationResult evaluation);
  Future<IQScore> calculateIQ(List<EvaluationResult> evaluations);
  Future<PerformanceReport> generateReport(List<EvaluationResult> evaluations);
}
```

### Task 3.2: Refactor Existing Services
**Files to create**:
- `lib/agents/question_generator_agent.dart` (adapt from `QuestionService`)
- `lib/agents/evaluator_agent.dart` (adapt from `EvaluatorService`)
- `lib/agents/scorer_agent.dart` (combine `IQCalculator` + `AnalyticsService`)

### Task 3.3: Create Agent Coordinator
**File**: `lib/services/agent_coordinator.dart` (new file)
**Purpose**: Orchestrate agent interactions

## Priority 4: Visual/Spatial Reasoning

### Task 4.1: Create Visual Question Templates
**File**: `lib/templates/visual_reasoning_templates.dart` (new file)
**Content**: Specialized prompt templates for visual/spatial reasoning questions

### Task 4.2: Update LLM Service
**File**: `lib/services/llm_service.dart`
**Changes**: Add method for generating visual reasoning questions

## Priority 5: Integration

### Task 5.1: Update Quiz Screen
**File**: `lib/screens/quiz_screen.dart`
**Changes**:
1. Show evaluator reasoning after answer
2. Display difficulty adjustments
3. Show agent activity indicators

### Task 5.2: Update Answer Review Screen
**File**: `lib/screens/answer_review_screen.dart`
**Changes**: Show detailed evaluation results for each question

## Testing Tasks

### Task T1: Unit Tests
**Files**:
- `test/agents/question_generator_agent_test.dart`
- `test/agents/evaluator_agent_test.dart`
- `test/agents/scorer_agent_test.dart`
- `test/services/agent_coordinator_test.dart`

### Task T2: Integration Tests
**File**: `test/agents/agent_integration_test.dart`
**Purpose**: Test full three-agent workflow

## Implementation Order

### Week 1
1. Task 1.1-1.3: Category system refactoring
2. Task 2.1: Create EvaluatorService
3. Task 2.2: Update QuizProvider

### Week 2
4. Task 3.1-3.2: Agent interfaces and refactoring
5. Task 3.3: Agent Coordinator
6. Task 5.1: Update Quiz Screen

### Week 3
7. Task 4.1-4.2: Visual/Spatial reasoning
8. Task 5.2: Update Answer Review Screen
9. Task T1: Unit tests

### Week 4
10. Task T2: Integration tests
11. Bug fixes and polish
12. Performance optimization

## Files to Modify

### Core Models
- `lib/models/prompt_template.dart`
- `lib/models/question.dart`
- `lib/models/category.dart` (new)
- `lib/models/evaluation_result.dart` (new)

### Services → Agents
- `lib/services/question_service.dart` → `lib/agents/question_generator_agent.dart`
- `lib/services/evaluator_service.dart` (new)
- `lib/agents/scorer_agent.dart` (new)
- `lib/services/agent_coordinator.dart` (new)

### Providers
- `lib/providers/quiz_provider.dart`

### UI Components
- `lib/screens/quiz_screen.dart`
- `lib/screens/answer_review_screen.dart`
- `lib/widgets/evaluation_display.dart` (new)

### Tests
- Multiple test files in `test/agents/`

## Success Checklist

### Category System
- [ ] Categories updated to Patterns, Sequences, Analogies, Visual/Spatial
- [ ] Enum created with display names and descriptions
- [ ] All services use new category enum
- [ ] UI shows new categories

### Evaluator Agent
- [ ] EvaluatorService created with LLM integration
- [ ] Answers evaluated with reasoning explanations
- [ ] Difficulty adjustments based on LLM evaluation
- [ ] Results stored with quiz answers

### Agent Architecture
- [ ] Clear agent interfaces defined
- [ ] Services refactored as agents
- [ ] Agent Coordinator manages workflow
- [ ] Dependency injection updated

### Integration
- [ ] Quiz screen shows evaluator feedback
- [ ] Answer review shows detailed reasoning
- [ ] Difficulty adjustments visible to user
- [ ] All tests passing

### Performance
- [ ] Agent response time < 2 seconds
- [ ] Caching implemented for common evaluations
- [ ] Fallback to simple evaluation when LLM unavailable
- [ ] Memory usage optimized

## Notes for Code Mode

1. **Start with category refactoring** - This is the foundation
2. **Implement one agent at a time** - QuestionGenerator → Evaluator → Scorer
3. **Maintain backward compatibility** - Keep existing tests passing
4. **Use feature flags** for gradual rollout
5. **Add comprehensive logging** for debugging agent interactions
6. **Profile performance** early and often
7. **Update documentation** as you go

## Dependencies to Add

No new external dependencies needed. Uses existing:
- `provider` for state management
- `http` for LLM API calls
- `shared_preferences` for configuration
- Existing LLM service infrastructure