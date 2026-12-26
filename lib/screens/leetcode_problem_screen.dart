import 'package:material_ui/material_ui.dart';
import '../models/syllabus_models.dart';
import '../services/live_code_runner.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/code_block.dart';
import '../widgets/concept_diagram.dart';
import '../widgets/skill_icons.dart';

class LeetCodeProblemScreen extends StatefulWidget {
  final AppState appState;
  final LeetCodeProblem problem;

  const LeetCodeProblemScreen({
    super.key,
    required this.appState,
    required this.problem,
  });

  @override
  State<LeetCodeProblemScreen> createState() => _LeetCodeProblemScreenState();
}

class _LeetCodeProblemScreenState extends State<LeetCodeProblemScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;
  late String _lang;
  late TextEditingController _codeCtrl;
  bool _running = false;
  CodeRunResult? _lastRun;
  String? _verdict;
  bool _lastAccepted = false;
  int _hintsRevealed = 0;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 4, vsync: this);
    _lang = widget.problem.starterCode.keys.first;
    _codeCtrl = TextEditingController(text: widget.problem.starterCode[_lang]);
  }

  @override
  void dispose() {
    _tabs.dispose();
    _codeCtrl.dispose();
    super.dispose();
  }

  void _changeLang(String lang) {
    setState(() {
      _lang = lang;
      _codeCtrl.text = widget.problem.starterCode[lang] ?? '';
      _lastRun = null;
      _verdict = null;
    });
  }

  Future<void> _execute({required bool isSubmit}) async {
    setState(() {
      _running = true;
      _verdict = null;
      _lastRun = null;
      _lastAccepted = false;
    });

    final p = widget.problem;
    var code = _codeCtrl.text;
    if (_lang == 'Python' && p.pythonTestHarness != null) {
      code = '$code\n${p.pythonTestHarness!}';
    } else if (_lang == 'JavaScript' && p.jsTestHarness != null) {
      code = '$code\n${p.jsTestHarness!}';
    }

    final res = await LiveCodeRunner.execute(language: _lang, code: code);
    if (!mounted) return;

    final hasHarness = (_lang == 'Python' && p.pythonTestHarness != null) ||
        (_lang == 'JavaScript' && p.jsTestHarness != null);
    final accepted = res.success && (!hasHarness || res.stdout.contains('ACCEPTED'));
    final status = res.exitCode == -1
        ? 'Offline'
        : res.compilerError.isNotEmpty
            ? 'Compiler Error'
            : accepted
                ? 'Accepted'
                : (res.stderr.contains('AssertionError') || res.stderr.contains('Wrong Answer'))
                    ? 'Wrong Answer'
                    : (res.exitCode == 0 ? 'Executed' : 'Runtime Error');

    setState(() {
      _running = false;
      _lastRun = res;
      _lastAccepted = accepted;
      _verdict = status;
    });

    if (isSubmit) {
      widget.appState.recordLeetCodeSubmission(
        CodeSubmission(
          id: 'sub_${DateTime.now().millisecondsSinceEpoch}',
          problemId: p.id,
          problemTitle: '#${p.number} ${p.title}',
          language: _lang,
          status: status,
          runtimeMs: res.elapsedMs,
          code: _codeCtrl.text,
          output: res.stdout.isNotEmpty ? res.stdout : (res.stderr.isNotEmpty ? res.stderr : res.compilerError),
          timestamp: DateTime.now(),
        ),
        p.xpReward,
      );
      if (accepted && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Accepted! Saved to Submissions (+${p.xpReward} XP)')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.problem;
    final solved = widget.appState.solvedLeetCode.contains(p.id);
    return Scaffold(
      appBar: AppBar(
        title: Text('#${p.number}. ${p.title}', overflow: TextOverflow.ellipsis),
        actions: [
          if (solved)
            const Padding(
              padding: EdgeInsets.only(right: 12),
              child: Icon(Icons.check_circle_rounded, color: AppColors.success),
            ),
        ],
        bottom: TabBar(
          controller: _tabs,
          indicatorColor: AppColors.warning,
          labelColor: AppColors.warning,
          unselectedLabelColor: context.textMuted,
          tabs: const [
            Tab(text: 'Desc'),
            Tab(text: 'Code'),
            Tab(text: 'Subs'),
            Tab(text: 'Editorial'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        children: [
          _buildDescription(p),
          _buildEditor(p),
          _buildSubmissions(p),
          _buildEditorial(p),
        ],
      ),
    );
  }

  Widget _buildDescription(LeetCodeProblem p) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            _Tag(label: p.difficulty, color: difficultyColor(p.difficulty)),
            _Tag(label: 'Acceptance ${p.acceptanceRate}', color: AppColors.accent),
            ...p.topics.map((t) => _Tag(label: t, color: context.textMuted)),
          ],
        ),
        const SizedBox(height: 14),
        Text(p.description, style: TextStyle(fontSize: 14, height: 1.5, color: context.textPrimary)),
        const SizedBox(height: 16),
        ...List.generate(p.examples.length, (i) {
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: context.cardElevated,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: context.borderColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Example ${i + 1}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5)),
                const SizedBox(height: 4),
                Text(p.examples[i], style: const TextStyle(fontFamily: 'monospace', fontSize: 12, height: 1.4)),
              ],
            ),
          );
        }),
        const SizedBox(height: 8),
        Text('Constraints', style: TextStyle(fontWeight: FontWeight.w800, color: context.textPrimary)),
        const SizedBox(height: 6),
        ...p.constraints.map((c) => Text('• $c', style: TextStyle(fontFamily: 'monospace', fontSize: 12, color: context.textMuted))),
        const SizedBox(height: 14),
        Text('Asked by: ${p.companies.join(" · ")}',
            style: const TextStyle(fontSize: 12, color: AppColors.warning, fontWeight: FontWeight.w700)),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: () => _tabs.animateTo(1),
          icon: const Icon(Icons.code_rounded),
          label: const Text('Solve in Code Editor'),
        ),
      ],
    );
  }

  Widget _buildEditor(LeetCodeProblem p) {
    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        Row(
          children: [
            DropdownButton<String>(
              value: _lang,
              underline: const SizedBox.shrink(),
              items: p.starterCode.keys
                  .map((l) => DropdownMenuItem(value: l, child: Text(l, style: const TextStyle(fontWeight: FontWeight.w700))))
                  .toList(),
              onChanged: (v) {
                if (v != null) _changeLang(v);
              },
            ),
            const Spacer(),
            TextButton.icon(
              onPressed: () => _changeLang(_lang),
              icon: const Icon(Icons.restart_alt_rounded, size: 17),
              label: const Text('Reset'),
            ),
          ],
        ),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFF0A0D18),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.darkBorder),
          ),
          padding: const EdgeInsets.all(12),
          child: TextField(
            controller: _codeCtrl,
            maxLines: 14,
            style: const TextStyle(fontFamily: 'monospace', fontSize: 12.5, color: Color(0xFFE2E8F0), height: 1.45),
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
              child: OutlinedButton.icon(
                onPressed: _running ? null : () => _execute(isSubmit: false),
                icon: const Icon(Icons.play_arrow_rounded),
                label: const Text('Run'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: AppColors.success, foregroundColor: Colors.white),
                onPressed: _running ? null : () => _execute(isSubmit: true),
                icon: _running
                    ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Icon(Icons.cloud_upload_rounded, size: 18),
                label: Text(_running ? 'Judging…' : 'Submit'),
              ),
            ),
          ],
        ),
        if (_lastRun != null) ...[
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFF0A0D18),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: _lastAccepted ? AppColors.success : AppColors.danger),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      _verdict ?? '',
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w900,
                        color: _lastAccepted ? AppColors.success : AppColors.danger,
                      ),
                    ),
                    const Spacer(),
                    Text('${_lastRun!.elapsedMs} ms · ${_lastRun!.compiler}',
                        style: const TextStyle(fontSize: 10.5, color: AppColors.darkTextMuted)),
                  ],
                ),
                const SizedBox(height: 8),
                if (_lastRun!.stdout.isNotEmpty)
                  SelectableText(_lastRun!.stdout, style: const TextStyle(fontFamily: 'monospace', fontSize: 12, color: Color(0xFF86EFAC))),
                if (_lastRun!.stderr.isNotEmpty)
                  SelectableText(_lastRun!.stderr, style: const TextStyle(fontFamily: 'monospace', fontSize: 11.5, color: Color(0xFFFCA5A5))),
                if (_lastRun!.compilerError.isNotEmpty)
                  SelectableText(_lastRun!.compilerError, style: const TextStyle(fontFamily: 'monospace', fontSize: 11.5, color: Color(0xFFFCA5A5))),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildSubmissions(LeetCodeProblem p) {
    return ListenableBuilder(
      listenable: widget.appState,
      builder: (ctx, _) {
        final subs = widget.appState.submissions.where((s) => s.problemId == p.id).toList();
        if (subs.isEmpty) {
          return Center(
            child: Text('No submissions yet. Tap Submit in the Code tab!',
                style: TextStyle(color: context.textMuted)),
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: subs.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (ctx, i) {
            final sub = subs[i];
            return Card(
              child: ListTile(
                leading: Icon(
                  sub.accepted ? Icons.check_circle_rounded : Icons.cancel_rounded,
                  color: sub.accepted ? AppColors.success : AppColors.danger,
                ),
                title: Text(
                  sub.status,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: sub.accepted ? AppColors.success : AppColors.danger,
                  ),
                ),
                subtitle: Text('${sub.language} · ${sub.runtimeMs} ms · ${sub.timestamp.hour.toString().padLeft(2, '0')}:${sub.timestamp.minute.toString().padLeft(2, '0')}'),
                trailing: TextButton(
                  onPressed: () {
                    setState(() {
                      _lang = sub.language;
                      _codeCtrl.text = sub.code;
                    });
                    _tabs.animateTo(1);
                  },
                  child: const Text('Load'),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildEditorial(LeetCodeProblem p) {
    final sol = p.solutionCode['Python'] ?? '';
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ConceptDiagramCard(
          diagramKey: p.diagramKey,
          caption: 'Visual intuition for #${p.number} ${p.title}',
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Optimal Complexity: ${p.timeComplexity} Time · ${p.spaceComplexity} Space',
                    style: const TextStyle(color: AppColors.accent, fontWeight: FontWeight.w800, fontSize: 12.5)),
                const SizedBox(height: 6),
                Text(p.editorial, style: TextStyle(fontSize: 13.5, height: 1.45, color: context.textPrimary)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (_hintsRevealed < p.hints.length)
          TextButton.icon(
            onPressed: () => setState(() => _hintsRevealed++),
            icon: const Icon(Icons.lightbulb_outline_rounded),
            label: Text('Reveal Hint ($_hintsRevealed/${p.hints.length})'),
          ),
        for (var i = 0; i < _hintsRevealed; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Card(child: Padding(padding: const EdgeInsets.all(12), child: Text('Hint ${i + 1}: ${p.hints[i]}'))),
          ),
        if (sol.isNotEmpty) ...[
          const SizedBox(height: 12),
          CodeBlock(code: sol, language: 'python'),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () {
              setState(() {
                _lang = 'Python';
                _codeCtrl.text = sol;
              });
              _tabs.animateTo(1);
            },
            icon: const Icon(Icons.download_rounded),
            label: const Text('Load Solution into Editor'),
          ),
        ],
        const SizedBox(height: 10),
        FilledButton.tonalIcon(
          onPressed: () {
            widget.appState.setTab(3);
            Navigator.of(context).popUntil((r) => r.isFirst);
            widget.appState.sendTutorMessage('Explain LeetCode #${p.number} ${p.title} step by step', mode: 'Step-by-Step');
          },
          icon: const Icon(Icons.smart_toy_rounded),
          label: const Text('Ask AI Tutor to Explain'),
        ),
      ],
    );
  }
}

class _Tag extends StatelessWidget {
  final String label;
  final Color color;
  const _Tag({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(8)),
      child: Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: color)),
    );
  }
}
