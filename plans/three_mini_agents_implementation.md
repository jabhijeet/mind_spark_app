# Three Mini-Agents Implementation Plan

## Project Context
**Idea**: LLM-Powered Adaptive IQ Test with three mini-agents working together:
1. 🧩 **Question Generator** - Creates age-appropriate questions, controls difficulty and category
2. ⚖️ **Evaluator** - Checks correctness, explains reasoning, adjusts difficulty  
3. 📊 **Scorer** - Tracks performance, estimates IQ score

## Current Status Assessment
The project **partially implements** the concept but has significant gaps:

### ✅ Existing Components
- `QuestionService` and `LLMService` for dynamic question generation
- `QuizProvider` with basic answer checking
- `IQCalculator` for IQ score estimation
- `AnalyticsService` for performance tracking
- `AdaptiveDifficultyService` (Elo-based)

### ❌ Missing/Incomplete
1. **Category mismatch**: Current categories don't match specification
2. **No LLM-based evaluator**: Missing reasoning explanations and LLM difficulty adjustment
3. **No clear agent architecture**: Components mixed across services
4. **Visual/spatial reasoning**: Not specifically implemented as text-described

## Implementation Tasks

### Phase 1: Category System Refactoring

#### Task 1.1: Update PromptTemplate Categories
**File**: `lib/models/prompt_template.dart`
**Action**: 
- Change default categories from `['Logical Reasoning', 'Quantitative Aptitude', 'Verbal Intelligence', 'Spatial Reasoning']`
- To: `['Patterns', 'Sequences', 'Analogy', 'Visual/Spatial Reasoning']`
- Update system prompt to reflect new categories

#### Task 1.2: Update QuestionService Category Handling
**File**: `lib/services/question_service.dart`
**Action**:
- Update `fetchQuestions` method to accept new categories
- Ensure LLM prompts use new category names
- Update mock questions to use new categories

#### Task 1.3: Create Category Enum
**File**: `lib/models/category.dart`
**Action**:
- Create `enum QuestionCategory { patterns, sequences, analogy, visualSpatial }`
- Add helper methods for display names, descriptions
- Integrate with existing `Question` model

#### Task 1.4: Update UI for Category Selection
**Files**: 
- `lib/screens/user_info_screen.dart`
- `lib/screens/home_screen.dart`
**Action**:
- Replace existing category dropdown/chips with new categories
- Add descriptions for each category type
- Ensure selection is passed to question generation

### Phase 2: LLM-Based Evaluator Agent

#### Task 2.1: Create EvaluatorService
**File**: `lib/services/evaluator_service.dart`
**Action**:
- Create new service class `EvaluatorService`
- Implement `evaluateAnswer` method that:
  - Takes question, user answer, user context
  - Calls LLM with evaluator prompt template
  - Parses JSON response with correctness, reasoning, difficulty adjustment
  - Returns structured evaluation result
- Add error handling and fallback mechanisms

#### Task 2.2: Integrate Evaluator with Quiz Flow
**File**: `lib/providers/quiz_provider.dart`
**Action**:
- Modify `answer` method to use `EvaluatorService`
- Replace simple index comparison with LLM evaluation
- Store evaluation results (correctness, reasoning) with answers
- Update `score` calculation based on evaluator correctness

#### Task 2.3: Add Reasoning Display
**Files**:
- `lib/screens/answer_review_screen.dart`
- `lib/screens/quiz_screen.dart`
**Action**:
- Add UI to show reasoning explanations for answers
- Display difficulty adjustment recommendations
- Show evaluator confidence scores if available

#### Task 2.4: Implement LLM-Based Difficulty Adjustment
**File**: `lib/services/adaptive_difficulty_service.dart`
**Action**:
- Integrate evaluator's difficulty recommendations
- Combine with existing Elo-rating system
- Create weighted decision system
- Update difficulty tracking to use LLM insights

### Phase 3: Architectural Refactoring

#### Task 3.1: Define Agent Interfaces
**File**: `lib/core/agents.dart`
**Action**:
- Create abstract class `Agent` with common methods
- Define `QuestionGeneratorAgent` interface
- Define `EvaluatorAgent` interface  
- Define `ScorerAgent` interface
- Add agent communication protocol definitions

#### Task 3.2: Refactor Existing Services as Agents
**Files**:
- `lib/services/question_service.dart` → `lib/agents/question_generator_agent.dart`
- `lib/services/evaluator_service.dart` → `lib/agents/evaluator_agent.dart`
- `lib/services/iq_calculator.dart` + `lib/services/analytics_service.dart` → `lib/agents/scorer_agent.dart`
**Action**:
- Extract agent interfaces from existing services
- Implement agent-specific logic
- Maintain backward compatibility during transition

#### Task 3.3: Create Agent Coordinator
**File**: `lib/services/agent_coordinator.dart`
**Action**:
- Create `AgentCoordinator` class to manage agent interactions
- Implement workflow: QuestionGen → UserAnswer → Evaluator → Scorer
- Handle agent failures and fallbacks
- Add logging for agent activities

#### Task 3.4: Update Dependency Injection
**File**: `lib/main.dart`
**Action**:
- Update provider setup to include agent services
- Ensure proper agent lifecycle management
- Add agent configuration options

### Phase 4: Visual/Spatial Reasoning Enhancement

#### Task 4.1: Create Visual Reasoning Question Templates
**File**: `lib/templates/visual_reasoning_templates.dart`
**Action**:
- Create specialized prompt templates for visual/spatial reasoning
- Implement text-described visual patterns (e.g., "Imagine a 3x3 grid where...")
- Add example questions for each visual reasoning type

#### Task 4.2: Update LLM Service for Visual Questions
**File**: `lib/services/llm_service.dart`
**Action**:
- Add specialized visual reasoning prompt handling
- Ensure generated questions are text-described appropriately
- Add validation for visual question clarity

#### Task 4.3: Add Visual Reasoning UI Components
**Files**:
- `lib/widgets/visual_question_display.dart`
- `lib/widgets/spatial_diagram.dart`
**Action**:
- Create widgets for displaying visual reasoning questions
- Add diagram rendering for spatial problems
- Ensure accessibility with text alternatives

### Phase 5: Integration & Testing

#### Task 5.1: Update Quiz Flow Integration
**File**: `lib/screens/quiz_screen.dart`
**Action**:
- Modify to use agent architecture
- Update answer handling to show evaluator feedback
- Add difficulty adjustment indicators

#### Task 5.2: Write Unit Tests
**Files**:
- `test/agents/question_generator_agent_test.dart`
- `test/agents/evaluator_agent_test.dart`
- `test/agents/scorer_agent_test.dart`
**Action**:
- Test each agent independently
- Mock LLM responses for testing
- Verify agent communication patterns

#### Task 5.3: Integration Testing
**File**: `test/agents/agent_integration_test.dart`
**Action**:
- Test full three-agent workflow
- Verify data flow between agents
- Test error handling and fallbacks

#### Task 5.4: Performance Testing
**Action**:
- Measure agent response times
- Optimize caching strategies
- Test with slow network conditions

## Technical Specifications

### Agent Communication Protocol
```
1. QuestionGeneratorAgent.generateQuestions(params) → List<Question>
2. User selects answer → QuizProvider.answer(index)
3. QuizProvider calls EvaluatorAgent.evaluate(question, answer, userContext) → EvaluationResult
4. EvaluationResult includes: 
   - correctness: boolean
   - reasoning: string
   - difficultyAdjustment: enum {increase, decrease, maintain}
   - nextDifficulty: Difficulty
5. QuizProvider updates score based on correctness
6. QuizProvider calls ScorerAgent.recordAnswer(evaluationResult) → void
7. ScorerAgent updates analytics and IQ estimation
```

### EvaluationResult Model
```dart
class EvaluationResult {
  final bool isCorrect;
  final String reasoning;
  final DifficultyAdjustment adjustment;
  final Difficulty nextDifficulty;
  final double confidence; // 0.0-1.0
  final Map<String, dynamic> metadata;
}
```

### Difficulty Adjustment Logic
```dart
enum DifficultyAdjustment {
  increase,    // User answered correctly, make next question harder
  decrease,    // User answered incorrectly, make next question easier  
  maintain,    // Keep same difficulty level
  significantIncrease, // Multiple correct answers in a row
  significantDecrease, // Multiple incorrect answers in a row
}
```

## Success Criteria

### Functional Requirements
1. ✅ Questions generated with correct categories (Patterns, Sequences, Analogies, Visual/Spatial)
2. ✅ Answers evaluated by LLM with reasoning explanations
3. ✅ Difficulty adjusted based on LLM evaluation
4. ✅ Performance tracked and IQ scores calculated
5. ✅ Three agents clearly separated and communicating

### Non-Functional Requirements
1. ⏱️ Agent response time < 2 seconds for evaluation
2. 🔄 Graceful fallback when LLM unavailable
3. 📱 UI updates to show agent activities
4. 🧪 Comprehensive test coverage (> 80%)
5. 📊 Performance metrics for agent coordination

## Risk Mitigation

### Technical Risks
1. **LLM latency**: Implement caching and timeout handling
2. **Agent coordination complexity**: Start with simple synchronous flow
3. **Backward compatibility**: Maintain existing API during transition
4. **Testing complexity**: Use extensive mocking for LLM responses

### Implementation Risks
1. **Scope creep**: Focus on core three-agent functionality first
2. **Performance impact**: Profile agent interactions early
3. **Integration issues**: Incremental rollout with feature flags
4. **User experience**: Gradual introduction of agent feedback

## Timeline & Prioritization

### Immediate (Week 1-2)
- Category system refactoring
- Basic EvaluatorService implementation
- Integration with existing quiz flow

### Short-term (Week 3-4)
- Agent interface definitions
- Refactor services as agents
- Basic agent coordination

### Medium-term (Week 5-6)
- Visual/spatial reasoning enhancements
- Advanced difficulty adjustment
- Performance optimization

### Long-term (Week 7-8)
- Comprehensive testing
- UI polish for agent feedback
- Production deployment

## Dependencies

### Internal Dependencies
- `LLMService` for question generation and evaluation
- `QuizProvider` for quiz state management
- `SharedPreferences` for agent configuration storage
- `AnalyticsService` for performance tracking

### External Dependencies
- LLM API (OpenAI, Ollama, etc.)
- Flutter framework for UI components
- Provider package for state management

## Monitoring & Metrics

### Key Metrics to Track
1. **Agent performance**: Response times, success rates
2. **Evaluation quality**: Accuracy of LLM-based evaluations
3. **User engagement**: Time spent, completion rates
4. **Difficulty adjustment**: Effectiveness of difficulty changes
5. **System performance**: Memory usage, CPU utilization

### Monitoring Tools
- Custom logging for agent activities
- Performance profiling tools
- Error tracking (Firebase Crashlytics)
- User analytics (Firebase Analytics)

## Rollout Strategy

### Phase 1: Internal Testing
- Test with development team
- Validate agent interactions
- Fix critical issues

### Phase 2: Beta Testing
- Limited user group
- Gather feedback on agent feedback
- Optimize performance

### Phase 3: Gradual Rollout
- Percentage-based rollout (10%, 25%, 50%, 100%)
- Monitor key metrics
- Rollback plan if issues arise

### Phase 4: Full Deployment
- All users on new architecture
- Continuous monitoring
- Iterative improvements

## Post-Implementation Review

### Success Metrics Evaluation
1. Compare pre/post implementation metrics
2. User feedback analysis
3. Performance benchmark comparison
4. Bug/issue tracking

### Lessons Learned
1. Document implementation challenges
2. Identify areas for improvement
3. Update development processes
4. Share knowledge with team

## Appendix

### Related Files
- `lib/models/question.dart` - Question model updates
- `lib/providers/quiz_provider.dart` - Integration point
- `lib/services/llm_service.dart` - LLM communication
- `lib/screens/quiz_screen.dart` - UI integration

### References
- Project documentation in `PROJECT_GUIDE.md`
- Three mini-agents concept description
- Existing service implementations
- LLM API documentation