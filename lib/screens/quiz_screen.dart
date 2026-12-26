import 'package:material_ui/material_ui.dart';
import '../models/skill_models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/progress_ring.dart';

class QuizScreen extends StatefulWidget {
  final AppState appState;
  final SkillWorkspaceData skill;

  const QuizScreen({
    super.key,
    required this.appState,
    required this.skill,
  });

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int _index = 0;
  int? _selected;
  bool _answered = false;
  int _correct = 0;
  bool _finished = false;
  final List<String> _missedTopics = [];
  final List<String> _masteredTopics = [];

  void _submitAnswer() {
    if (_selected == null || _answered) return;
    final q = widget.skill.quizzes[_index];
    final right = _selected == q.correctIndex;
    setState(() {
      _answered = true;
      if (right) {
        _correct++;
        _masteredTopics.add(q.topicTag);
      } else {
        _missedTopics.add(q.topicTag);
      }
    });
  }

  void _next() {
    if (_index + 1 < widget.skill.quizzes.length) {
      setState(() {
        _index++;
        _selected = null;
        _answered = false;
      });
    } else {
      final score =
          ((_correct / widget.skill.quizzes.length) * 100).round();
      widget.appState.recordQuizResult(
        skillId: widget.skill.id,
        scorePercent: score,
        missedTopics: _missedTopics,
        masteredTopics: _masteredTopics,
      );
      setState(() => _finished = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final questions = widget.skill.quizzes;
    if (questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text('${widget.skill.title} Quiz')),
        body: const Center(child: Text('No quiz questions available yet.')),
      );
    }

    if (_finished) {
      final pct = ((_correct / questions.length) * 100).round();
      final passed = pct >= 70;
      return Scaffold(
        appBar: AppBar(title: const Text('Assessment Results')),
        body: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ProgressRing(
                progress: pct / 100,
                size: 132,
                strokeWidth: 10,
                color: passed ? AppColors.success : AppColors.warning,
                child: Text(
                  '$pct%',
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w900,
                    color: context.textPrimary,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                passed ? 'Mastery Demonstrated!' : 'Adaptive Review Ready',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: context.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'You scored $_correct/${questions.length} and earned +${40 + (pct ~/ 2)} XP.',
                style: TextStyle(color: context.textMuted, fontSize: 14),
                textAlign: TextAlign.center,
              ),
              if (_missedTopics.isNotEmpty) ...[
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.danger.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    'Added to Weak Areas for adaptive revision: ${_missedTopics.toSet().join(", ")}',
                    style: const TextStyle(fontSize: 13, color: AppColors.danger, fontWeight: FontWeight.w600),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Back to Workspace'),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final q = questions[_index];
    return Scaffold(
      appBar: AppBar(
        title: Text('Question ${_index + 1} of ${questions.length}'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: (_index + 1) / questions.length,
              minHeight: 6,
              backgroundColor: context.borderColor,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  q.topicTag,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryBright,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                q.difficulty,
                style: TextStyle(fontSize: 12, color: context.textMuted),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            q.question,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: context.textPrimary,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 18),
          ...List.generate(q.options.length, (i) {
            final isSelected = _selected == i;
            final isCorrect = i == q.correctIndex;
            Color border = context.borderColor;
            Color bg = context.cardBg;
            if (_answered) {
              if (isCorrect) {
                border = AppColors.success;
                bg = AppColors.success.withValues(alpha: 0.14);
              } else if (isSelected && !isCorrect) {
                border = AppColors.danger;
                bg = AppColors.danger.withValues(alpha: 0.14);
              }
            } else if (isSelected) {
              border = AppColors.primary;
              bg = AppColors.primary.withValues(alpha: 0.14);
            }
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: _answered ? null : () => setState(() => _selected = i),
                child: Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: bg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: border, width: isSelected || (_answered && isCorrect) ? 1.8 : 1),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 13,
                        backgroundColor: border.withValues(alpha: 0.25),
                        child: Text(
                          String.fromCharCode(65 + i),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: context.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          q.options[i],
                          style: TextStyle(fontSize: 14, color: context.textPrimary, height: 1.3),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
          if (_answered) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: (_selected == q.correctIndex ? AppColors.success : AppColors.warning)
                    .withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _selected == q.correctIndex ? 'Correct!' : 'Not quite — here’s why:',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      color: _selected == q.correctIndex ? AppColors.success : AppColors.warning,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(q.explanation, style: TextStyle(color: context.textPrimary, height: 1.4)),
                ],
              ),
            ),
          ],
          const SizedBox(height: 20),
          SizedBox(
            height: 48,
            child: FilledButton(
              onPressed: !_answered
                  ? (_selected == null ? null : _submitAnswer)
                  : _next,
              child: Text(
                !_answered
                    ? 'Check Answer'
                    : (_index + 1 < questions.length ? 'Next Question' : 'Finish Assessment'),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
