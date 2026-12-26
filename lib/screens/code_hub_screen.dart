import 'package:material_ui/material_ui.dart';
import '../data/code_arena_data.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/skill_icons.dart';
import 'live_playground_view.dart';
import 'problem_detail_screen.dart';
import 'visual_explainer_view.dart';

class CodeHubScreen extends StatefulWidget {
  final AppState appState;
  const CodeHubScreen({super.key, required this.appState});

  @override
  State<CodeHubScreen> createState() => _CodeHubScreenState();
}

class _CodeHubScreenState extends State<CodeHubScreen> {
  int _section = 0; // 0 = Challenges, 1 = Live Playground, 2 = Visualizer
  String _diffFilter = 'All';

  @override
  Widget build(BuildContext context) {
    final s = widget.appState;
    return Scaffold(
      appBar: AppBar(
        title: const Text('CodeArena & Live Sandbox'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: SegmentedButton<int>(
              segments: const [
                ButtonSegment(value: 0, label: Text('Challenges'), icon: Icon(Icons.code_rounded, size: 17)),
                ButtonSegment(value: 1, label: Text('Run Live'), icon: Icon(Icons.terminal_rounded, size: 17)),
                ButtonSegment(value: 2, label: Text('Visualizer'), icon: Icon(Icons.visibility_rounded, size: 17)),
              ],
              selected: {_section},
              onSelectionChanged: (sel) => setState(() => _section = sel.first),
            ),
          ),
          Expanded(
            child: _section == 0
                ? _buildProblems(s)
                : _section == 1
                    ? LivePlaygroundView(appState: s)
                    : const VisualExplainerView(),
          ),
        ],
      ),
    );
  }

  Widget _buildProblems(AppState s) {
    final daily = CodeArenaData.problems.firstWhere(
      (p) => p.isDaily,
      orElse: () => CodeArenaData.problems.first,
    );
    final list = CodeArenaData.problems
        .where((p) => _diffFilter == 'All' || p.difficulty == _diffFilter)
        .toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: [
        InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => ProblemDetailScreen(appState: s, problem: daily),
            ),
          ),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: AppColors.purplePinkGradient,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                const Icon(Icons.bolt_rounded, color: Colors.white, size: 34),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'REAL SANDBOX CHALLENGE',
                        style: TextStyle(color: Colors.white70, fontSize: 10.5, fontWeight: FontWeight.w800, letterSpacing: 1),
                      ),
                      Text(
                        daily.title,
                        style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800),
                      ),
                      Text(
                        '${daily.difficulty} · Runs on real Python/Node/Java/C++',
                        style: const TextStyle(color: Colors.white, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.arrow_forward_rounded, color: Colors.white),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: ['All', 'Easy', 'Medium', 'Hard'].map((d) {
            final selected = d == _diffFilter;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(d),
                selected: selected,
                selectedColor: d == 'All' ? AppColors.primary : difficultyColor(d),
                labelStyle: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: selected ? Colors.white : context.textPrimary,
                ),
                onSelected: (_) => setState(() => _diffFilter = d),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 10),
        ...list.map((p) {
          final solved = s.solvedProblems.contains(p.id);
          final color = difficultyColor(p.difficulty);
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Card(
              child: ListTile(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => ProblemDetailScreen(appState: s, problem: p),
                  ),
                ),
                leading: CircleAvatar(
                  backgroundColor: (solved ? AppColors.success : color).withValues(alpha: 0.16),
                  child: Icon(
                    solved ? Icons.check_rounded : Icons.code_rounded,
                    color: solved ? AppColors.success : color,
                    size: 20,
                  ),
                ),
                title: Text(p.title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5)),
                subtitle: Text(
                  '${p.topic} · ${p.companies.take(2).join(", ")}',
                  style: TextStyle(fontSize: 12, color: context.textMuted),
                ),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(p.difficulty, style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 11.5)),
                    Text('+${p.xpReward} XP', style: TextStyle(color: context.textMuted, fontSize: 10.5)),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }
}
