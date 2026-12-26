import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import '../data/code_arena_data.dart';
import '../models/skill_models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/progress_ring.dart';
import '../widgets/skill_icons.dart';
import 'lesson_reader_screen.dart';
import 'problem_detail_screen.dart';
import 'quiz_screen.dart';
import 'visual_explainer_view.dart';

class SkillWorkspaceScreen extends StatefulWidget {
  final AppState appState;
  final String skillId;

  const SkillWorkspaceScreen({
    super.key,
    required this.appState,
    required this.skillId,
  });

  @override
  State<SkillWorkspaceScreen> createState() => _SkillWorkspaceScreenState();
}

class _SkillWorkspaceScreenState extends State<SkillWorkspaceScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 6, vsync: this);
    widget.appState.setActiveSkill(widget.skillId);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.appState;
    final skill = s.getSkill(widget.skillId);
    final accent = Color(skill.colorValue);
    final pct = s.skillCompletion(skill.id);
    final mastery = s.skillMasteryPercent(skill.id);

    return ListenableBuilder(
      listenable: s,
      builder: (ctx, _) {
        return Scaffold(
          appBar: AppBar(
            title: Text(skill.title),
            actions: [
              IconButton(
                tooltip: 'Ask AI Tutor',
                onPressed: () {
                  s.setTutorContextSkill(skill.id);
                  s.setTab(3);
                  Navigator.of(context).popUntil((r) => r.isFirst);
                },
                icon: const Icon(Icons.smart_toy_rounded, color: AppColors.accent),
              ),
            ],
          ),
          body: Column(
            children: [
              // Skill Workspace Hero Banner
              Container(
                margin: const EdgeInsets.fromLTRB(16, 4, 16, 10),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: LinearGradient(
                    colors: [
                      accent.withValues(alpha: context.isDark ? 0.28 : 0.16),
                      context.cardBg,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  border: Border.all(color: accent.withValues(alpha: 0.4)),
                ),
                child: Row(
                  children: [
                    ProgressRing(
                      progress: pct,
                      size: 62,
                      strokeWidth: 6,
                      color: accent,
                      child: Text(
                        '${(pct * 100).round()}%',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                          color: context.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                skill.category,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: accent,
                                ),
                              ),
                              if (skill.isAiGenerated) ...[
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                                  decoration: BoxDecoration(
                                    color: AppColors.primary,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: const Text(
                                    'AI GENERATED',
                                    style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w800),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(
                            skill.tagline,
                            style: TextStyle(fontSize: 12.5, color: context.textMuted),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${s.skillCompletedLessons(skill.id)}/${skill.totalLessons} lessons · Mastery $mastery% · ${skill.estimatedHours.round()}h',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: context.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              TabBar(
                controller: _tabCtrl,
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                indicatorColor: accent,
                labelColor: accent,
                unselectedLabelColor: context.textMuted,
                tabs: const [
                  Tab(icon: Icon(Icons.menu_book_rounded, size: 18), text: 'Guides'),
                  Tab(icon: Icon(Icons.play_circle_outline_rounded, size: 18), text: 'Videos'),
                  Tab(icon: Icon(Icons.visibility_rounded, size: 18), text: 'Visualizer'),
                  Tab(icon: Icon(Icons.quiz_rounded, size: 18), text: 'Assessments'),
                  Tab(icon: Icon(Icons.build_rounded, size: 18), text: 'Projects'),
                  Tab(icon: Icon(Icons.style_rounded, size: 18), text: 'Flashcards'),
                ],
              ),
              Expanded(
                child: TabBarView(
                  controller: _tabCtrl,
                  children: [
                    _GuidesTab(appState: s, skill: skill, accent: accent),
                    _VideosTab(skill: skill),
                    VisualExplainerView(initialPresetId: skill.defaultVisualizerId),
                    _AssessmentsTab(appState: s, skill: skill),
                    _ProjectsTab(appState: s, skill: skill),
                    _FlashcardsTab(appState: s, skill: skill),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _GuidesTab extends StatelessWidget {
  final AppState appState;
  final SkillWorkspaceData skill;
  final Color accent;

  const _GuidesTab({
    required this.appState,
    required this.skill,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: skill.modules.length,
      itemBuilder: (ctx, i) {
        final mod = skill.modules[i];
        return Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'MODULE ${i + 1}',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.0,
                      color: accent,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    mod.title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: context.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(mod.description, style: TextStyle(fontSize: 12, color: context.textMuted)),
                  const SizedBox(height: 10),
                  ...mod.lessons.map((lesson) {
                    final done = appState.completedLessons.contains(lesson.id);
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => LessonReaderScreen(
                            appState: appState,
                            skill: skill,
                            lesson: lesson,
                          ),
                        ),
                      ),
                      leading: Icon(
                        done ? Icons.check_circle_rounded : Icons.play_circle_outline_rounded,
                        color: done ? AppColors.success : accent,
                      ),
                      title: Text(
                        lesson.title,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: context.textPrimary,
                        ),
                      ),
                      subtitle: Text(
                        '${lesson.minutes} min · ${lesson.summary}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 11.5, color: context.textMuted),
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                    );
                  }),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _VideosTab extends StatelessWidget {
  final SkillWorkspaceData skill;
  const _VideosTab({required this.skill});

  Future<void> _open(BuildContext context, String url) async {
    final uri = Uri.parse(url);
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not open video link: $url')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: skill.videos.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (ctx, i) {
        final v = skill.videos[i];
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.danger.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.ondemand_video_rounded, color: AppColors.danger),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            v.title,
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 14.5,
                              color: context.textPrimary,
                            ),
                          ),
                          Text(
                            '${v.channel} · ${v.duration}',
                            style: TextStyle(fontSize: 12, color: context.textMuted),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(v.summary, style: TextStyle(fontSize: 13, color: context.textPrimary)),
                const SizedBox(height: 10),
                ...v.chapterNotes.map(
                  (c) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text('• $c', style: TextStyle(fontSize: 12, color: context.textMuted)),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.tonalIcon(
                    onPressed: () => _open(context, v.url),
                    icon: const Icon(Icons.open_in_new_rounded, size: 17),
                    label: const Text('Watch Curated Video'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _AssessmentsTab extends StatelessWidget {
  final AppState appState;
  final SkillWorkspaceData skill;
  const _AssessmentsTab({required this.appState, required this.skill});

  @override
  Widget build(BuildContext context) {
    final best = appState.bestQuizScores[skill.id];
    final relatedProblems = CodeArenaData.problems
        .where((p) => p.skillId == skill.id || skill.id == 'python')
        .take(3)
        .toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.workspace_premium_rounded, color: AppColors.primaryBright, size: 28),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Mastery Assessment Quiz',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: context.textPrimary),
                          ),
                          Text(
                            '${skill.quizzes.length} adaptive questions · Best score: ${best != null ? "$best%" : "Not taken yet"}',
                            style: TextStyle(fontSize: 12, color: context.textMuted),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: FilledButton.icon(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => QuizScreen(appState: appState, skill: skill),
                      ),
                    ),
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: Text(best == null ? 'Start Mastery Quiz' : 'Retake Quiz'),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Related Coding Challenges',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: context.textPrimary),
        ),
        const SizedBox(height: 8),
        ...relatedProblems.map((p) {
          final solved = appState.solvedProblems.contains(p.id);
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Card(
              child: ListTile(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => ProblemDetailScreen(appState: appState, problem: p),
                  ),
                ),
                leading: Icon(
                  solved ? Icons.check_circle_rounded : Icons.code_rounded,
                  color: solved ? AppColors.success : difficultyColor(p.difficulty),
                ),
                title: Text(p.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text('${p.difficulty} · ${p.topic} · +${p.xpReward} XP'),
                trailing: const Icon(Icons.chevron_right_rounded),
              ),
            ),
          );
        }),
      ],
    );
  }
}

class _ProjectsTab extends StatelessWidget {
  final AppState appState;
  final SkillWorkspaceData skill;
  const _ProjectsTab({required this.appState, required this.skill});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: skill.projects.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (ctx, i) {
        final p = skill.projects[i];
        final done = appState.completedProjects.contains(p.id);
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: difficultyColor(p.level == 'Beginner' ? 'Easy' : 'Medium')
                            .withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '${p.level} · ${p.estimatedTime}',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: difficultyColor(p.level == 'Beginner' ? 'Easy' : 'Medium'),
                        ),
                      ),
                    ),
                    const Spacer(),
                    if (done)
                      const Icon(Icons.verified_rounded, color: AppColors.success),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  p.title,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: context.textPrimary),
                ),
                const SizedBox(height: 4),
                Text(p.description, style: TextStyle(fontSize: 13, color: context.textMuted)),
                const SizedBox(height: 10),
                ...p.deliverables.map(
                  (d) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      children: [
                        const Icon(Icons.check_rounded, size: 15, color: AppColors.accent),
                        const SizedBox(width: 6),
                        Expanded(child: Text(d, style: const TextStyle(fontSize: 12.5))),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: done ? AppColors.success : AppColors.primary,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () => appState.toggleProjectCompleted(p.id),
                    icon: Icon(done ? Icons.check_circle_rounded : Icons.rocket_launch_rounded),
                    label: Text(done ? 'Completed in Portfolio' : 'Mark Project Built (+120 XP)'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _FlashcardsTab extends StatefulWidget {
  final AppState appState;
  final SkillWorkspaceData skill;
  const _FlashcardsTab({required this.appState, required this.skill});

  @override
  State<_FlashcardsTab> createState() => _FlashcardsTabState();
}

class _FlashcardsTabState extends State<_FlashcardsTab> {
  int _idx = 0;
  bool _flipped = false;

  @override
  Widget build(BuildContext context) {
    final cards = widget.skill.flashcards;
    if (cards.isEmpty) {
      return const Center(child: Text('No flashcards yet for this skill.'));
    }
    final card = cards[_idx % cards.length];
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Text(
            'Spaced Repetition · Card ${(_idx % cards.length) + 1} of ${cards.length}',
            style: TextStyle(fontSize: 12.5, color: context.textMuted, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(24),
              onTap: () => setState(() => _flipped = !_flipped),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: _flipped
                      ? AppColors.emeraldCyanGradient
                      : AppColors.brandGradient,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        _flipped ? 'ANSWER · ${card.tag}' : 'QUESTION · ${card.tag}',
                        style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      _flipped ? card.back : card.front,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Tap card to flip',
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    widget.appState.rateFlashcard(card.id, 1);
                    setState(() {
                      _idx++;
                      _flipped = false;
                    });
                  },
                  child: const Text('Again'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton.tonal(
                  onPressed: () {
                    widget.appState.rateFlashcard(card.id, 2);
                    setState(() {
                      _idx++;
                      _flipped = false;
                    });
                  },
                  child: const Text('Good'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton(
                  onPressed: () {
                    widget.appState.rateFlashcard(card.id, 3);
                    setState(() {
                      _idx++;
                      _flipped = false;
                    });
                  },
                  child: const Text('Easy'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
