import 'dart:math';
import 'package:material_ui/material_ui.dart';
import '../data/leetcode_bank.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/progress_ring.dart';
import '../widgets/skill_icons.dart';
import 'leetcode_problem_screen.dart';
import 'live_playground_view.dart';
import 'visual_explainer_view.dart';

class LeetCodeHubScreen extends StatefulWidget {
  final AppState appState;
  const LeetCodeHubScreen({super.key, required this.appState});

  @override
  State<LeetCodeHubScreen> createState() => _LeetCodeHubScreenState();
}

class _LeetCodeHubScreenState extends State<LeetCodeHubScreen> {
  int _tab = 0; // 0=Problems, 1=Run Live, 2=Visualizer
  String _diff = 'All';
  String _topic = 'All';
  String _query = '';
  bool _onlyUnsolved = false;

  @override
  Widget build(BuildContext context) {
    final s = widget.appState;
    return Scaffold(
      appBar: AppBar(
        title: const Text('LeetCode Arena'),
        actions: [
          IconButton(
            tooltip: 'Pick Random Problem',
            icon: const Icon(Icons.shuffle_rounded, color: AppColors.warning),
            onPressed: () {
              final list = LeetCodeBank.problems;
              final p = list[Random().nextInt(list.length)];
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => LeetCodeProblemScreen(appState: s, problem: p)),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 2, 16, 8),
            child: SegmentedButton<int>(
              segments: const [
                ButtonSegment(value: 0, label: Text('Problems'), icon: Icon(Icons.list_alt_rounded, size: 17)),
                ButtonSegment(value: 1, label: Text('Playground'), icon: Icon(Icons.terminal_rounded, size: 17)),
                ButtonSegment(value: 2, label: Text('Visualizer'), icon: Icon(Icons.visibility_rounded, size: 17)),
              ],
              selected: {_tab},
              onSelectionChanged: (sel) => setState(() => _tab = sel.first),
            ),
          ),
          Expanded(
            child: _tab == 0
                ? _buildProblems(s)
                : _tab == 1
                    ? LivePlaygroundView(appState: s)
                    : const VisualExplainerView(),
          ),
        ],
      ),
    );
  }

  Widget _buildProblems(AppState s) {
    final total = LeetCodeBank.problems.length;
    final solvedTotal = s.solvedLeetCode.length;
    final easyTot = LeetCodeBank.countByDifficulty('Easy');
    final medTot = LeetCodeBank.countByDifficulty('Medium');
    final hardTot = LeetCodeBank.countByDifficulty('Hard');

    final filtered = LeetCodeBank.problems.where((p) {
      if (_diff != 'All' && p.difficulty != _diff) return false;
      if (_topic != 'All' && !p.topics.contains(_topic)) return false;
      if (_onlyUnsolved && s.solvedLeetCode.contains(p.id)) return false;
      if (_query.trim().isNotEmpty) {
        final q = _query.trim().toLowerCase();
        return p.title.toLowerCase().contains(q) || '${p.number}'.contains(q);
      }
      return true;
    }).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
      children: [
        // LeetCode-style stats dashboard
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                ProgressRing(
                  progress: total == 0 ? 0 : solvedTotal / total,
                  size: 74,
                  strokeWidth: 7,
                  color: AppColors.warning,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('$solvedTotal', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
                      Text('/$total', style: TextStyle(fontSize: 10, color: context.textMuted)),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    children: [
                      _DiffBar(label: 'Easy', solved: s.leetCodeEasySolved, total: easyTot, color: AppColors.success),
                      const SizedBox(height: 6),
                      _DiffBar(label: 'Medium', solved: s.leetCodeMediumSolved, total: medTot, color: AppColors.warning),
                      const SizedBox(height: 6),
                      _DiffBar(label: 'Hard', solved: s.leetCodeHardSolved, total: hardTot, color: AppColors.danger),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        TextField(
          onChanged: (v) => setState(() => _query = v),
          decoration: const InputDecoration(
            hintText: 'Search #number or problem title…',
            prefixIcon: Icon(Icons.search_rounded),
            isDense: true,
          ),
        ),
        const SizedBox(height: 10),

        // Difficulty + unsolved chips
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              ...['All', 'Easy', 'Medium', 'Hard'].map((d) => Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChoiceChip(
                      label: Text(d),
                      visualDensity: VisualDensity.compact,
                      selected: _diff == d,
                      selectedColor: d == 'All' ? AppColors.primary : difficultyColor(d),
                      labelStyle: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: _diff == d ? Colors.white : context.textPrimary,
                      ),
                      onSelected: (_) => setState(() => _diff = d),
                    ),
                  )),
              FilterChip(
                label: const Text('Unsolved'),
                visualDensity: VisualDensity.compact,
                selected: _onlyUnsolved,
                onSelected: (v) => setState(() => _onlyUnsolved = v),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),

        // Topic chips
        SizedBox(
          height: 32,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: LeetCodeBank.allTopics.length,
            separatorBuilder: (_, _) => const SizedBox(width: 6),
            itemBuilder: (ctx, i) {
              final t = LeetCodeBank.allTopics[i];
              final sel = t == _topic;
              return ChoiceChip(
                label: Text(t),
                visualDensity: VisualDensity.compact,
                selected: sel,
                onSelected: (_) => setState(() => _topic = t),
              );
            },
          ),
        ),
        const SizedBox(height: 12),

        ...filtered.map((p) {
          final solved = s.solvedLeetCode.contains(p.id);
          final color = difficultyColor(p.difficulty);
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Card(
              child: ListTile(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => LeetCodeProblemScreen(appState: s, problem: p)),
                ),
                leading: SizedBox(
                  width: 34,
                  child: Center(
                    child: solved
                        ? const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 22)
                        : Text('#${p.number}', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: context.textMuted)),
                  ),
                ),
                title: Text(p.title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                subtitle: Text('${p.topics.join(" · ")}  •  Acc ${p.acceptanceRate}',
                    style: TextStyle(fontSize: 11, color: context.textMuted)),
                trailing: Text(p.difficulty, style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 11.5)),
              ),
            ),
          );
        }),
      ],
    );
  }
}

class _DiffBar extends StatelessWidget {
  final String label;
  final int solved;
  final int total;
  final Color color;
  const _DiffBar({required this.label, required this.solved, required this.total, required this.color});

  @override
  Widget build(BuildContext context) {
    final pct = total == 0 ? 0.0 : solved / total;
    return Row(
      children: [
        SizedBox(
          width: 52,
          child: Text(label, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: color)),
        ),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(5),
            child: LinearProgressIndicator(value: pct, minHeight: 6, color: color, backgroundColor: context.borderColor),
          ),
        ),
        const SizedBox(width: 8),
        Text('$solved/$total', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: context.textMuted)),
      ],
    );
  }
}
