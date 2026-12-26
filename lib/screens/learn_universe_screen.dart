import 'package:material_ui/material_ui.dart';
import '../data/seed_catalog.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/progress_ring.dart';
import '../widgets/skill_icons.dart';
import 'skill_workspace_screen.dart';

class LearnUniverseScreen extends StatefulWidget {
  final AppState appState;
  const LearnUniverseScreen({super.key, required this.appState});

  @override
  State<LearnUniverseScreen> createState() => _LearnUniverseScreenState();
}

class _LearnUniverseScreenState extends State<LearnUniverseScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _selectedCategory = 'All';
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _generateAndOpen(String topic) {
    final clean = topic.trim();
    if (clean.isEmpty) return;
    final skill = widget.appState.findOrGenerateSkill(clean);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(skill.isAiGenerated
            ? 'AI generated "${skill.title}" workspace!'
            : 'Opened "${skill.title}" workspace'),
      ),
    );
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SkillWorkspaceScreen(
          appState: widget.appState,
          skillId: skill.id,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.appState;
    final filtered = s.allSkills.where((sk) {
      final matchesCat =
          _selectedCategory == 'All' || sk.category == _selectedCategory;
      final q = _query.trim().toLowerCase();
      final matchesQuery = q.isEmpty ||
          sk.title.toLowerCase().contains(q) ||
          sk.category.toLowerCase().contains(q) ||
          sk.tagline.toLowerCase().contains(q);
      return matchesCat && matchesQuery;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Course Universe'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
        children: [
          TextField(
            controller: _searchCtrl,
            onChanged: (v) => setState(() => _query = v),
            onSubmitted: _generateAndOpen,
            decoration: InputDecoration(
              hintText: 'Search or generate ANY skill workspace...',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _query.trim().isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear_rounded),
                      onPressed: () {
                        _searchCtrl.clear();
                        setState(() => _query = '');
                      },
                    )
                  : null,
            ),
          ),
          const SizedBox(height: 12),

          // Category chips
          SizedBox(
            height: 38,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: SeedCatalog.categories.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (ctx, i) {
                final cat = SeedCatalog.categories[i];
                final active = cat == _selectedCategory;
                return ChoiceChip(
                  label: Text(cat),
                  selected: active,
                  selectedColor: AppColors.primary,
                  labelStyle: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: active ? Colors.white : context.textPrimary,
                  ),
                  onSelected: (_) => setState(() => _selectedCategory = cat),
                );
              },
            ),
          ),
          const SizedBox(height: 14),

          // Dynamic AI Workspace Generator CTA if search query typed
          if (_query.trim().isNotEmpty)
            Container(
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                gradient: AppColors.brandGradient,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                children: [
                  const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 26),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Create AI Workspace: "${_query.trim()}"',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
                          ),
                        ),
                        const Text(
                          'Generates curriculum, guides, quizzes, flashcards & project',
                          style: TextStyle(color: Colors.white70, fontSize: 11.5),
                        ),
                      ],
                    ),
                  ),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.primary,
                    ),
                    onPressed: () => _generateAndOpen(_query),
                    child: const Text('Build'),
                  ),
                ],
              ),
            ),

          if (filtered.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 36),
              child: Center(
                child: Column(
                  children: [
                    Icon(Icons.auto_stories_rounded, size: 48, color: context.textMuted),
                    const SizedBox(height: 10),
                    Text(
                      'No curated match — tap Build above to generate it with AI!',
                      style: TextStyle(color: context.textMuted),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),

          ...filtered.map((sk) {
            final accent = Color(sk.colorValue);
            final pct = s.skillCompletion(sk.id);
            final mastery = s.skillMasteryPercent(sk.id);
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => SkillWorkspaceScreen(appState: s, skillId: sk.id),
                  ),
                ),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: accent.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(skillIconFor(sk.iconKey), color: accent, size: 24),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      sk.title,
                                      style: TextStyle(
                                        fontSize: 15.5,
                                        fontWeight: FontWeight.w800,
                                        color: context.textPrimary,
                                      ),
                                    ),
                                  ),
                                  if (sk.isAiGenerated)
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: AppColors.primary.withValues(alpha: 0.2),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: const Text(
                                        'AI',
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.primaryBright,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 3),
                              Text(
                                sk.tagline,
                                style: TextStyle(fontSize: 12, color: context.textMuted),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 10,
                                runSpacing: 4,
                                children: [
                                  _MetaPill(label: sk.category, color: accent),
                                  _MetaPill(
                                      label: '${sk.modules.length} mod · ${sk.totalLessons} lessons',
                                      color: context.textMuted),
                                  _MetaPill(
                                      label: '${sk.estimatedHours.round()}h',
                                      color: context.textMuted),
                                  _MetaPill(
                                      label: 'Mastery $mastery%',
                                      color: AppColors.success),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        ProgressRing(
                          progress: pct,
                          size: 46,
                          strokeWidth: 4.5,
                          color: accent,
                          child: Text(
                            '${(pct * 100).round()}%',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              color: context.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _MetaPill extends StatelessWidget {
  final String label;
  final Color color;
  const _MetaPill({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: color,
      ),
    );
  }
}
