import 'package:material_ui/material_ui.dart';
import '../models/skill_models.dart';
import '../services/code_evaluator.dart';
import '../services/live_code_runner.dart';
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
  bool _running = false;
  CodeRunResult? _liveResult;
  bool _allPassed = false;
  String? _statusMessage;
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
      _liveResult = null;
      _statusMessage = null;
      _allPassed = false;
    });
  }

  String _buildHarnessCode(String userCode) {
    final id = widget.problem.id;
    if (_language == 'Python') {
      switch (id) {
        case 'two_sum':
          return '''$userCode

assert two_sum([2, 7, 11, 15], 9) == [0, 1], "Case 1 failed"
assert two_sum([3, 2, 4], 6) == [1, 2], "Case 2 failed"
assert two_sum([3, 3], 6) == [0, 1], "Hidden case failed"
print("PASS: 3/3 real Python tests passed!")''';
        case 'valid_parens':
          return '''$userCode

assert is_valid("()[]{}") == True, "Case 1 failed"
assert is_valid("(]") == False, "Case 2 failed"
assert is_valid("([{}])") == True, "Hidden case failed"
print("PASS: 3/3 real Python tests passed!")''';
        case 'binary_search_p':
          return '''$userCode

assert search([-1, 0, 3, 5, 9, 12], 9) == 4, "Case 1 failed"
assert search([-1, 0, 3, 5, 9, 12], 2) == -1, "Case 2 failed"
assert search([5], 5) == 0, "Hidden case failed"
print("PASS: 3/3 real Python tests passed!")''';
        case 'max_subarray':
          return '''$userCode

assert max_subarray([-2, 1, -3, 4, -1, 2, 1, -5, 4]) == 6, "Case 1 failed"
assert max_subarray([1]) == 1, "Case 2 failed"
assert max_subarray([-3, -1, -2]) == -1, "Hidden case failed"
print("PASS: 3/3 real Python tests passed!")''';
        case 'merge_intervals':
          return '''$userCode

assert merge([[1, 3], [2, 6], [8, 10]]) == [[1, 6], [8, 10]], "Case 1 failed"
assert merge([[1, 4], [4, 5]]) == [[1, 5]], "Case 2 failed"
print("PASS: 2/2 real Python tests passed!")''';
        case 'lru_cache':
          return '''$userCode

c = LRUCache(2)
c.put(1, 1); c.put(2, 2)
assert c.get(1) == 1, "Case 1 failed"
c.put(3, 3)
assert c.get(2) == -1, "Case 2 failed"
print("PASS: 2/2 real Python tests passed!")''';
      }
    } else if (_language == 'JavaScript') {
      switch (id) {
        case 'two_sum':
          return '''$userCode
const a = JSON.stringify(twoSum([2,7,11,15],9)) === "[0,1]";
const b = JSON.stringify(twoSum([3,2,4],6)) === "[1,2]";
const c = JSON.stringify(twoSum([3,3],6)) === "[0,1]";
if (a && b && c) console.log("PASS: 3/3 real JS tests passed!");
else { console.error("FAIL:", {a,b,c}); process.exit(1); }''';
        case 'valid_parens':
          return '''$userCode
if (isValid("()[]{}") === true && isValid("(]") === false && isValid("([{}])") === true)
  console.log("PASS: 3/3 real JS tests passed!");
else { console.error("FAIL"); process.exit(1); }''';
        case 'binary_search_p':
          return '''$userCode
if (search([-1,0,3,5,9,12],9) === 4 && search([-1,0,3,5,9,12],2) === -1)
  console.log("PASS: 2/2 real JS tests passed!");
else { console.error("FAIL"); process.exit(1); }''';
      }
    }
    return userCode;
  }

  Future<void> _runRealTests() async {
    setState(() {
      _running = true;
      _liveResult = null;
      _statusMessage = null;
      _allPassed = false;
    });

    final fullCode = _buildHarnessCode(_codeCtrl.text);
    final res = await LiveCodeRunner.execute(language: _language, code: fullCode);
    if (!mounted) return;

    if (res.success && res.stdout.contains('PASS:')) {
      widget.appState.markProblemSolved(widget.problem);
      setState(() {
        _running = false;
        _liveResult = res;
        _allPassed = true;
        _statusMessage = 'Accepted by real $_language cloud sandbox! +${widget.problem.xpReward} XP';
      });
    } else if (res.exitCode == -1) {
      // Offline fallback — still give honest static check
      final local = CodeEvaluator.evaluate(widget.problem, _codeCtrl.text);
      setState(() {
        _running = false;
        _liveResult = res;
        _allPassed = false;
        _statusMessage = 'Offline mode: ${local.summary}';
      });
    } else {
      setState(() {
        _running = false;
        _liveResult = res;
        _allPassed = res.success && res.stdout.isNotEmpty;
        _statusMessage = res.success
            ? 'Executed successfully (${res.elapsedMs} ms)'
            : 'Test or runtime error — inspect real output below.';
      });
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
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              const Text('Real Code Editor', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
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
              maxLines: 13,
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
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: _running ? null : _runRealTests,
                  icon: _running
                      ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : const Icon(Icons.play_arrow_rounded),
                  label: Text(_running ? 'Running Tests…' : 'Run Real Tests'),
                ),
              ),
              const SizedBox(width: 10),
              OutlinedButton.icon(
                onPressed: () {
                  widget.appState.setTutorContextSkill(p.skillId);
                  widget.appState.setTab(3);
                  Navigator.of(context).popUntil((r) => r.isFirst);
                  widget.appState.sendTutorMessage(
                    'Explain how to solve "${p.title}" step by step with time complexity',
                    mode: 'Step-by-Step',
                  );
                },
                icon: const Icon(Icons.smart_toy_rounded, size: 18),
                label: const Text('Ask Tutor'),
              ),
            ],
          ),

          if (_liveResult != null) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF0A0D18),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: _allPassed ? AppColors.success : AppColors.danger),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        _allPassed ? Icons.check_circle_rounded : Icons.error_outline_rounded,
                        color: _allPassed ? AppColors.success : AppColors.danger,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _statusMessage ?? '',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 12.5,
                            color: _allPassed ? AppColors.success : AppColors.danger,
                          ),
                        ),
                      ),
                      Text('${_liveResult!.elapsedMs} ms',
                          style: const TextStyle(color: AppColors.darkTextMuted, fontSize: 11)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (_liveResult!.stdout.isNotEmpty)
                    SelectableText(
                      _liveResult!.stdout,
                      style: const TextStyle(fontFamily: 'monospace', fontSize: 12, color: Color(0xFF86EFAC)),
                    ),
                  if (_liveResult!.compilerError.isNotEmpty)
                    SelectableText(
                      _liveResult!.compilerError,
                      style: const TextStyle(fontFamily: 'monospace', fontSize: 11.5, color: Color(0xFFFCA5A5)),
                    ),
                  if (_liveResult!.stderr.isNotEmpty)
                    SelectableText(
                      _liveResult!.stderr,
                      style: const TextStyle(fontFamily: 'monospace', fontSize: 11.5, color: Color(0xFFFCA5A5)),
                    ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 16),
          Row(
            children: [
              TextButton.icon(
                onPressed: _hintsShown < p.hints.length ? () => setState(() => _hintsShown++) : null,
                icon: const Icon(Icons.lightbulb_outline_rounded, size: 18),
                label: Text('Hint ($_hintsShown/${p.hints.length})'),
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
                      'Complexity: ${p.timeComplexity} time · ${p.spaceComplexity} space',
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
      child: Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: color)),
    );
  }
}
