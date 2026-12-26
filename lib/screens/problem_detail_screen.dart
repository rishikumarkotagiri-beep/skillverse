import 'package:material_ui/material_ui.dart';
import '../models/skill_models.dart';
import '../services/code_evaluator.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/skill_icons.dart';

class ProblemDetailScreen extends StatefulWidget {
  final AppState appState;
  final CodingProblem problem;

  const ProblemDetailScreen({
    super.key,
    required this.appState,
    required this.problem,
  });

  @override
  State<ProblemDetailScreen> createState() => _ProblemDetailScreenState();
}

class _ProblemDetailScreenState extends State<ProblemDetailScreen> {
  late String _language;
  late TextEditingController _codeCtrl;
  EvaluationResult? _result;
  int _hintsShown = 0;
  bool _showSolution = false;

  @override
  void initState() {
    super.initState();
    _language = widget.problem.starterCode.keys.first;
    _codeCtrl = TextEditingController(text: widget.problem.starterCode[_language]);
  }

  @override
  void dispose() {
    _codeCtrl.dispose();
    super.dispose();
  }

  void _switchLanguage(String lang) {
    setState(() {
      _language = lang;
      _codeCtrl.text = widget.problem.starterCode[lang] ?? '';
      _result = null;
    });
  }

  void _runAndVerify() {
    final res = CodeEvaluator.evaluate(widget.problem, _codeCtrl.text);
    setState(() => _result = res);
    if (res.accepted) {
      widget.appState.markProblemSolved(widget.problem);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Accepted! +${widget.problem.xpReward} XP earned 🎉'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.problem;
    final solved = widget.appState.solvedProblems.contains(p.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(p.title),
        actions: [
          if (solved)
            const Padding(
              padding: EdgeInsets.only(right: 12),
              child: Icon(Icons.check_circle_rounded, color: AppColors.success),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              _Pill(label: p.difficulty, color: difficultyColor(p.difficulty)),
              _Pill(label: p.topic, color: AppColors.accent),
              _Pill(label: '+${p.xpReward} XP', color: AppColors.warning),
              ...p.companies.map((c) => _Pill(label: c, color: context.textMuted)),
            ],
          ),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(p.description, style: TextStyle(fontSize: 13.5, height: 1.45, color: context.textPrimary)),
                  const SizedBox(height: 12),
                  const Text('Examples', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                  const SizedBox(height: 6),
                  ...p.examples.map(
                    (ex) => Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: context.cardElevated,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(ex, style: const TextStyle(fontFamily: 'monospace', fontSize: 12)),
                    ),
                  ),
                  Text('Constraints: ${p.constraints.join(" · ")}',
                      style: TextStyle(fontSize: 11.5, color: context.textMuted)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Language selector
          Row(
            children: [
              const Text('Editor', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
              const Spacer(),
              DropdownButton<String>(
                value: _language,
                underline: const SizedBox.shrink(),
                items: p.starterCode.keys
                    .map((lang) => DropdownMenuItem(value: lang, child: Text(lang)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) _switchLanguage(v);
                },
              ),
            ],
          ),
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFF0A0D18),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.darkBorder),
            ),
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _codeCtrl,
              maxLines: 12,
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 12.5,
                color: Color(0xFFE2E8F0),
                height: 1.45,
              ),
              decoration: const InputDecoration(
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                filled: false,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Runs in a safe in-app sandbox verifier (no arbitrary OS execution).',
            style: TextStyle(fontSize: 11, color: context.textMuted),
          ),
          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: _runAndVerify,
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: const Text('Submit & Verify'),
                ),
              ),
              const SizedBox(width: 10),
              OutlinedButton.icon(
                onPressed: () {
                  widget.appState.setTutorContextSkill(p.skillId);
                  widget.appState.setTab(3);
                  Navigator.of(context).popUntil((r) => r.isFirst);
                  widget.appState.sendTutorMessage(
                    'Give me a guided hint for solving "${p.title}" without revealing the whole code.',
                    mode: 'Step-by-Step',
                  );
                },
                icon: const Icon(Icons.smart_toy_rounded, size: 18),
                label: const Text('AI Hint'),
              ),
            ],
          ),

          if (_result != null) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: (_result!.accepted ? AppColors.success : AppColors.danger)
                    .withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: (_result!.accepted ? AppColors.success : AppColors.danger)
                      .withValues(alpha: 0.4),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        _result!.accepted ? Icons.check_circle_rounded : Icons.error_outline_rounded,
                        color: _result!.accepted ? AppColors.success : AppColors.danger,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _result!.accepted
                            ? 'Accepted (${_result!.passedCount}/${_result!.totalCount})'
                            : 'Needs Revision (${_result!.passedCount}/${_result!.totalCount})',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: _result!.accepted ? AppColors.success : AppColors.danger,
                        ),
                      ),
                      const Spacer(),
                      if (_result!.accepted)
                        Text(
                          '${_result!.runtimeMs}ms · ${_result!.memoryMb}MB',
                          style: TextStyle(fontSize: 11, color: context.textMuted),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(_result!.summary, style: TextStyle(fontSize: 12.5, color: context.textPrimary)),
                  const SizedBox(height: 8),
                  ..._result!.caseResults.map(
                    (tc) => Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        children: [
                          Icon(
                            tc.passed ? Icons.check_rounded : Icons.close_rounded,
                            size: 16,
                            color: tc.passed ? AppColors.success : AppColors.danger,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              '${tc.testCase.isHidden ? "[Hidden] " : ""}${tc.testCase.inputLabel} → ${tc.detail}',
                              style: const TextStyle(fontFamily: 'monospace', fontSize: 11),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 16),
          Row(
            children: [
              TextButton.icon(
                onPressed: _hintsShown < p.hints.length
                    ? () => setState(() => _hintsShown++)
                    : null,
                icon: const Icon(Icons.lightbulb_outline_rounded, size: 18),
                label: Text('Reveal Hint ($_hintsShown/${p.hints.length})'),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: () => setState(() => _showSolution = !_showSolution),
                icon: const Icon(Icons.psychology_rounded, size: 18),
                label: Text(_showSolution ? 'Hide Approach' : 'Optimal Approach'),
              ),
            ],
          ),
          for (var i = 0; i < _hintsShown; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text('Hint ${i + 1}: ${p.hints[i]}', style: const TextStyle(fontSize: 12.5)),
                ),
              ),
            ),
          if (_showSolution)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Optimal Complexity: ${p.timeComplexity} time · ${p.spaceComplexity} space',
                      style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.accent, fontSize: 12.5),
                    ),
                    const SizedBox(height: 6),
                    Text(p.optimalApproach, style: const TextStyle(fontSize: 13, height: 1.4)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  final String label;
  final Color color;
  const _Pill({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: color),
      ),
    );
  }
}
