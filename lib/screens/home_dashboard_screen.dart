import 'package:material_ui/material_ui.dart';
import '../data/seed_catalog.dart';
import '../services/live_knowledge_service.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/progress_ring.dart';
import '../widgets/skill_icons.dart';
import '../widgets/weekly_chart.dart';
import 'article_reader_screen.dart';
import 'live_quiz_screen.dart';
import 'skill_workspace_screen.dart';

class HomeDashboardScreen extends StatefulWidget {
  final AppState appState;
  const HomeDashboardScreen({super.key, required this.appState});

  @override
  State<HomeDashboardScreen> createState() => _HomeDashboardScreenState();
}

class _HomeDashboardScreenState extends State<HomeDashboardScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _goalCtrl = TextEditingController();
  String _track = 'College & Career';
  List<LiveArticle> _trending = [];
  bool _loadingFeed = true;

  @override
  void initState() {
    super.initState();
    _loadTrending();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _nameCtrl.dispose();
    _goalCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadTrending() async {
    setState(() => _loadingFeed = true);
    final items = await LiveKnowledgeService.fetchDevArticles(tag: 'programming', perPage: 6);
    if (!mounted) return;
    setState(() {
      _trending = items;
      _loadingFeed = false;
    });
  }

  Future<void> _openLiveSkill(String raw) async {
    final query = raw.trim();
    if (query.isEmpty) return;
    _searchCtrl.clear();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const AlertDialog(
        content: Row(
          children: [
            CircularProgressIndicator(),
            SizedBox(width: 16),
            Expanded(child: Text('Building live workspace from web knowledge…')),
          ],
        ),
      ),
    );

    final skill = await widget.appState.buildLiveSkillWorkspace(query);
    if (!mounted) return;
    Navigator.of(context, rootNavigator: true).pop();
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
    final dailyPct = (s.todayMinutes / s.dailyGoalMinutes).clamp(0.0, 1.0);
    final active = s.activeSkill;

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadTrending,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
            children: [
              // Top bar
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      gradient: AppColors.brandGradient,
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'SKILLVERSE LIVE',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.4,
                            color: AppColors.accent,
                          ),
                        ),
                        Text(
                          'Hi ${s.userName}',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: context.textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Toggle theme',
                    onPressed: s.toggleTheme,
                    icon: Icon(
                      s.isDarkMode ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                      color: context.textPrimary,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.success.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.success.withValues(alpha: 0.35)),
                    ),
                    child: Text(
                      '${s.xp} XP',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: AppColors.success,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Clean First-Launch Personalization Card (NO fake user data!)
              if (!s.onboarded) ...[
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.waving_hand_rounded, color: AppColors.warning, size: 20),
                            const SizedBox(width: 8),
                            Text('Personalize Your Space',
                                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: context.textPrimary)),
                            const Spacer(),
                            TextButton(
                              onPressed: s.dismissOnboarding,
                              child: const Text('Skip'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _nameCtrl,
                          decoration: const InputDecoration(hintText: 'Your name', isDense: true),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _goalCtrl,
                          decoration: const InputDecoration(
                            hintText: 'Your goal (e.g. Python Developer, JEE, AI Engineer)',
                            isDense: true,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                initialValue: _track,
                                isDense: true,
                                items: const [
                                  DropdownMenuItem(value: 'School (Class 1–12)', child: Text('School (1–12)')),
                                  DropdownMenuItem(value: 'College & Career', child: Text('College & Career')),
                                  DropdownMenuItem(value: 'Working Professional', child: Text('Professional')),
                                ],
                                onChanged: (v) {
                                  if (v != null) setState(() => _track = v);
                                },
                              ),
                            ),
                            const SizedBox(width: 10),
                            FilledButton(
                              onPressed: () => s.completeOnboarding(
                                name: _nameCtrl.text,
                                goal: _goalCtrl.text,
                                track: _track,
                              ),
                              child: const Text('Save'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
              ],

              // Universal Live Skill Search Box
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  gradient: LinearGradient(
                    colors: context.isDark
                        ? [const Color(0xFF1A1740), const Color(0xFF10243E)]
                        : [const Color(0xFFECE8FF), const Color(0xFFE0F4FF)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  border: Border.all(color: AppColors.primary.withValues(alpha: 0.35)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Learn ANYTHING Live',
                      style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800, color: context.textPrimary),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Search any subject — pulls real Wikipedia lessons, Dev.to guides, flashcards & quizzes.',
                      style: TextStyle(fontSize: 12, color: context.textMuted),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _searchCtrl,
                      textInputAction: TextInputAction.search,
                      onSubmitted: _openLiveSkill,
                      decoration: InputDecoration(
                        hintText: 'Quantum Computing, Rust, History, Docker…',
                        prefixIcon: const Icon(Icons.public_rounded, color: AppColors.primaryBright),
                        suffixIcon: IconButton(
                          icon: const Icon(Icons.arrow_forward_rounded, color: AppColors.accent),
                          onPressed: () => _openLiveSkill(_searchCtrl.text),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 32,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: 8,
                        separatorBuilder: (_, _) => const SizedBox(width: 8),
                        itemBuilder: (ctx, i) {
                          final chip = SeedCatalog.popularSearchChips[i];
                          return ActionChip(
                            label: Text(chip),
                            visualDensity: VisualDensity.compact,
                            backgroundColor: context.cardBg.withValues(alpha: 0.8),
                            labelStyle: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: context.textPrimary),
                            onPressed: () => _openLiveSkill(chip),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Quick Live Action Row (Live Quiz + Live Code Playground + Free AI Tutor)
              Row(
                children: [
                  Expanded(
                    child: _QuickTile(
                      icon: Icons.quiz_rounded,
                      label: 'Live Quiz',
                      subtitle: 'Fresh MCQs',
                      color: AppColors.warning,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => LiveQuizScreen(appState: s)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _QuickTile(
                      icon: Icons.terminal_rounded,
                      label: 'Run Code',
                      subtitle: '4 Languages',
                      color: AppColors.success,
                      onTap: () => s.setTab(2),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _QuickTile(
                      icon: Icons.smart_toy_rounded,
                      label: 'AI Tutor',
                      subtitle: 'No Key',
                      color: AppColors.accent,
                      onTap: () => s.setTab(3),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Real Progress Stats
              Row(
                children: [
                  Expanded(
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            ProgressRing(
                              progress: dailyPct,
                              size: 54,
                              strokeWidth: 5.5,
                              child: Text(
                                '${(dailyPct * 100).round()}%',
                                style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Today', style: TextStyle(fontSize: 11, color: context.textMuted)),
                                  Text('${s.todayMinutes}/${s.dailyGoalMinutes}m',
                                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                                  Text('Level ${s.level}',
                                      style: const TextStyle(fontSize: 11, color: AppColors.accent, fontWeight: FontWeight.w600)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            ProgressRing(
                              progress: s.careerReadinessScore / 100,
                              size: 54,
                              strokeWidth: 5.5,
                              color: AppColors.success,
                              child: Text(
                                '${s.careerReadinessScore}%',
                                style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Readiness', style: TextStyle(fontSize: 11, color: context.textMuted)),
                                  Text('${s.completedLessons.length} done',
                                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                                  Text('${s.solvedProblems.length} solved',
                                      style: const TextStyle(fontSize: 11, color: AppColors.success, fontWeight: FontWeight.w600)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Live Dev.to Trending Guides
              Row(
                children: [
                  Text('Live Developer Guides',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: context.textPrimary)),
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.success.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Text('LIVE', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: AppColors.success)),
                  ),
                  const Spacer(),
                  TextButton(onPressed: _loadTrending, child: const Text('Refresh')),
                ],
              ),
              const SizedBox(height: 8),
              if (_loadingFeed)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (_trending.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Text('Connect to internet to load live tutorials from Dev.to.',
                        style: TextStyle(color: context.textMuted, fontSize: 12.5)),
                  ),
                )
              else
                ..._trending.take(4).map((a) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Card(
                      child: ListTile(
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => ArticleReaderScreen(appState: s, article: a),
                          ),
                        ),
                        leading: CircleAvatar(
                          backgroundColor: AppColors.primary.withValues(alpha: 0.16),
                          child: const Icon(Icons.article_rounded, color: AppColors.primaryBright, size: 20),
                        ),
                        title: Text(a.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
                        subtitle: Text('${a.author} · ${a.readingMinutes} min read',
                            style: TextStyle(fontSize: 11.5, color: context.textMuted)),
                        trailing: const Icon(Icons.chevron_right_rounded),
                      ),
                    ),
                  );
                }),
              const SizedBox(height: 14),

              // Active Workspace Resume
              Text('Your Active Workspace',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: context.textPrimary)),
              const SizedBox(height: 8),
              InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => SkillWorkspaceScreen(appState: s, skillId: active.id),
                  ),
                ),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(11),
                          decoration: BoxDecoration(
                            color: Color(active.colorValue).withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(13),
                          ),
                          child: Icon(skillIconFor(active.iconKey), color: Color(active.colorValue)),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(active.title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5)),
                              Text(
                                '${s.skillCompletedLessons(active.id)}/${active.totalLessons} lessons done',
                                style: TextStyle(fontSize: 12, color: context.textMuted),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.play_arrow_rounded, color: AppColors.accent, size: 28),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Weekly Activity (100% REAL!)
              Text('Weekly Activity',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: context.textPrimary)),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: WeeklyActivityChart(
                    minutes: s.weeklyMinutes,
                    goalMinutes: s.dailyGoalMinutes,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _QuickTile({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
          child: Column(
            children: [
              Icon(icon, color: color, size: 24),
              const SizedBox(height: 5),
              Text(label, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800)),
              Text(subtitle, style: TextStyle(fontSize: 10.5, color: context.textMuted)),
            ],
          ),
        ),
      ),
    );
  }
}
