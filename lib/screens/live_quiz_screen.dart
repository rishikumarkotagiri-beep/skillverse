import 'package:material_ui/material_ui.dart';
import '../models/skill_models.dart';
import '../services/live_knowledge_service.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/progress_ring.dart';

class LiveQuizScreen extends StatefulWidget {
  final AppState appState;
  final int initialCategory;
  final String initialTitle;

  const LiveQuizScreen({
    super.key,
    required this.appState,
    this.initialCategory = 18,
    this.initialTitle = 'Computer Science',
  });

  @override
  State<LiveQuizScreen> createState() => _LiveQuizScreenState();
}

class _LiveQuizScreenState extends State<LiveQuizScreen> {
  static const _categories = <int, String>{
    18: 'Computer Science',
    17: 'Science & Nature',
    19: 'Mathematics',
    23: 'History',
    9: 'General Knowledge',
  };

  late int _category;
  final String _difficulty = 'All';
  List<QuizQuestion> _questions = [];
  bool _loading = true;
  int _index = 0;
  int? _selected;
  bool _answered = false;
  int _correct = 0;
  bool _finished = false;
  final List<String> _missed = [];

  @override
  void initState() {
    super.initState();
    _category = widget.initialCategory;
    _fetchQuestions();
  }

  Future<void> _fetchQuestions() async {
    setState(() {
      _loading = true;
      _index = 0;
      _selected = null;
      _answered = false;
      _correct = 0;
      _finished = false;
      _missed.clear();
    });
    final list = await LiveKnowledgeService.fetchLiveTrivia(
      category: _category,
      amount: 6,
      difficulty: _difficulty == 'All' ? null : _difficulty,
    );
    if (!mounted) return;
    setState(() {
      _questions = list;
      _loading = false;
    });
  }

  void _check() {
    if (_selected == null || _answered) return;
    final q = _questions[_index];
    final right = _selected == q.correctIndex;
    setState(() {
      _answered = true;
      if (right) {
        _correct++;
      } else {
        _missed.add(q.topicTag);
      }
    });
  }

  void _next() {
    if (_index + 1 < _questions.length) {
      setState(() {
        _index++;
        _selected = null;
        _answered = false;
      });
    } else {
      final score = ((_correct / _questions.length) * 100).round();
      widget.appState.recordQuizResult(
        skillId: 'live_quiz_$_category',
        scorePercent: score,
        missedTopics: _missed,
        masteredTopics: _missed.isEmpty ? [_categories[_category] ?? 'Quiz'] : [],
      );
      setState(() => _finished = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Live Internet Quiz'),
        actions: [
          IconButton(
            tooltip: 'Fresh questions',
            onPressed: _fetchQuestions,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          // Live category selector
          SizedBox(
            height: 40,
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              children: _categories.entries.map((e) {
                final selected = e.key == _category;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(e.value),
                    selected: selected,
                    selectedColor: AppColors.primary,
                    labelStyle: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: selected ? Colors.white : context.textPrimary,
                    ),
                    onSelected: (_) {
                      setState(() => _category = e.key);
                      _fetchQuestions();
                    },
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: _loading
                ? const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 12),
                        Text('Fetching fresh questions from Open Trivia DB…'),
                      ],
                    ),
                  )
                : _questions.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text('Could not fetch live quiz right now.'),
                            const SizedBox(height: 10),
                            FilledButton(onPressed: _fetchQuestions, child: const Text('Retry')),
                          ],
                        ),
                      )
                    : _finished
                        ? _buildResults(context)
                        : _buildQuestion(context),
          ),
        ],
      ),
    );
  }

  Widget _buildResults(BuildContext context) {
    final pct = ((_correct / _questions.length) * 100).round();
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ProgressRing(
            progress: pct / 100,
            size: 128,
            strokeWidth: 10,
            color: pct >= 70 ? AppColors.success : AppColors.warning,
            child: Text('$pct%', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
          ),
          const SizedBox(height: 18),
          Text(
            pct >= 70 ? 'Awesome Score!' : 'Good Practice!',
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          Text(
            '$_correct/${_questions.length} correct · +${40 + (pct ~/ 2)} XP earned',
            style: TextStyle(color: context.textMuted),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: FilledButton.icon(
              onPressed: _fetchQuestions,
              icon: const Icon(Icons.shuffle_rounded),
              label: const Text('Load 6 New Live Questions'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestion(BuildContext context) {
    final q = _questions[_index];
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Text(
              'Question ${_index + 1}/${_questions.length}',
              style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.accent),
            ),
            const Spacer(),
            Text(q.difficulty, style: TextStyle(fontSize: 12, color: context.textMuted)),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: (_index + 1) / _questions.length,
            minHeight: 6,
            backgroundColor: context.borderColor,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          q.question,
          style: TextStyle(fontSize: 17.5, fontWeight: FontWeight.w800, color: context.textPrimary, height: 1.35),
        ),
        const SizedBox(height: 16),
        ...List.generate(q.options.length, (i) {
          final isSel = _selected == i;
          final isCorrect = i == q.correctIndex;
          Color border = context.borderColor;
          Color bg = context.cardBg;
          if (_answered) {
            if (isCorrect) {
              border = AppColors.success;
              bg = AppColors.success.withValues(alpha: 0.14);
            } else if (isSel) {
              border = AppColors.danger;
              bg = AppColors.danger.withValues(alpha: 0.14);
            }
          } else if (isSel) {
            border = AppColors.primary;
            bg = AppColors.primary.withValues(alpha: 0.14);
          }
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: _answered ? null : () => setState(() => _selected = i),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: border, width: isSel || (_answered && isCorrect) ? 1.8 : 1),
                ),
                child: Text(q.options[i], style: TextStyle(fontSize: 14, color: context.textPrimary)),
              ),
            ),
          );
        }),
        if (_answered) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: (_selected == q.correctIndex ? AppColors.success : AppColors.warning)
                  .withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(q.explanation, style: const TextStyle(fontSize: 13)),
          ),
        ],
        const SizedBox(height: 18),
        SizedBox(
          height: 48,
          child: FilledButton(
            onPressed: !_answered ? (_selected == null ? null : _check) : _next,
            child: Text(!_answered
                ? 'Check Answer'
                : (_index + 1 < _questions.length ? 'Next Question' : 'Finish Quiz')),
          ),
        ),
      ],
    );
  }
}
