import 'package:material_ui/material_ui.dart';
import '../data/seed_catalog.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/progress_ring.dart';
import '../widgets/skill_icons.dart';
import '../widgets/weekly_chart.dart';
import 'skill_workspace_screen.dart';

class HomeDashboardScreen extends StatefulWidget {
  final AppState appState;
  const HomeDashboardScreen({super.key, required this.appState});

  @override
  State<HomeDashboardScreen> createState() => _HomeDashboardScreenState();
}

class _HomeDashboardScreenState extends State<HomeDashboardScreen> {
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _openSkillQuery(String raw) {
    final query = raw.trim();
    if (query.isEmpty) return;
    final skill = widget.appState.findOrGenerateSkill(query);
    _searchCtrl.clear();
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
    final nextLesson = active.allLessons.firstWhere(
      (l) => !s.completedLessons.contains(l.id),
      orElse: () => active.allLessons.first,
    );

    return Scaffold(
      body: SafeArea(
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
                      Text(
                        'SKILLVERSE',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.4,
                          color: AppColors.accent,
                        ),
                      ),
                      Text(
                        'Hi ${s.userName}, ready to master?',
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
                    color: AppColors.warning.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.warning.withValues(alpha: 0.35)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.local_fire_department_rounded,
                          size: 16, color: AppColors.warning),
                      const SizedBox(width: 4),
                      Text(
                        '${s.streakDays}d',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: AppColors.warning,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Universal Skill Search Box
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
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.35),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'What do you want to master?',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: context.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Search any skill — AI opens a complete learning workspace.',
                    style: TextStyle(fontSize: 12, color: context.textMuted),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _searchCtrl,
                    textInputAction: TextInputAction.search,
                    onSubmitted: _openSkillQuery,
                    decoration: InputDecoration(
                      hintText: 'Try Python, SQL, Kubernetes, Physics...',
                      prefixIcon: const Icon(Icons.search_rounded, color: AppColors.primaryBright),
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.arrow_forward_rounded, color: AppColors.accent),
                        onPressed: () => _openSkillQuery(_searchCtrl.text),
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
                          side: BorderSide(color: AppColors.primary.withValues(alpha: 0.25)),
                          backgroundColor: context.cardBg.withValues(alpha: 0.75),
                          labelStyle: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: context.textPrimary,
                          ),
                          onPressed: () => _openSkillQuery(chip),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Hero Progress Row (Daily Target + Career Readiness + XP Level)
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
                            size: 58,
                            strokeWidth: 6,
                            child: Text(
                              '${(dailyPct * 100).round()}%',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: context.textPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Daily Goal',
                                    style: TextStyle(fontSize: 11, color: context.textMuted)),
                                Text(
                                  '${s.todayMinutes}/${s.dailyGoalMinutes}m',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    color: context.textPrimary,
                                  ),
                                ),
                                Text(
                                  'Lvl ${s.level} · ${s.xp} XP',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: AppColors.accent,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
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
                            size: 58,
                            strokeWidth: 6,
                            color: AppColors.success,
                            child: Text(
                              '${s.careerReadinessScore}%',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: context.textPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Readiness',
                                    style: TextStyle(fontSize: 11, color: context.textMuted)),
                                Text(
                                  '${s.completedLessons.length}/${s.totalLessonsCount}',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    color: context.textPrimary,
                                  ),
                                ),
                                Text(
                                  '${s.solvedProblems.length} solved',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: AppColors.success,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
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
            const SizedBox(height: 16),

            // Continue Learning Card
            _SectionHeader(
              title: 'Continue Learning',
              actionLabel: 'All Skills',
              onAction: () => s.setTab(1),
            ),
            const SizedBox(height: 8),
            InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => SkillWorkspaceScreen(appState: s, skillId: active.id),
                ),
              ),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: AppColors.brandGradient,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    ProgressRing(
                      progress: s.skillCompletion(active.id),
                      size: 62,
                      strokeWidth: 6,
                      color: Colors.white,
                      child: Text(
                        '${(s.skillCompletion(active.id) * 100).round()}%',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '${s.skillCompletedLessons(active.id)}/${active.totalLessons} lessons · Mastery ${s.skillMasteryPercent(active.id)}%',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            active.title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Next: ${nextLesson.title} · ${nextLesson.minutes}m',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.9),
                              fontSize: 12,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.play_circle_fill_rounded, color: Colors.white, size: 38),
                  ],
                ),
              ),
            ),

            // Weak Areas Alert (Adaptive Brain!)
            if (s.weakTopics.isNotEmpty) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.danger.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.danger.withValues(alpha: 0.35)),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.danger.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.radar_rounded, color: AppColors.danger, size: 22),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Adaptive Focus Needed',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13.5,
                              color: context.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Revise: ${s.weakTopics.take(3).join(", ")}',
                            style: TextStyle(fontSize: 12, color: context.textMuted),
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        s.setTab(3);
                        s.sendTutorMessage(
                          'Help me review my weak areas: ${s.weakTopics.join(", ")}',
                          mode: 'Weak Areas',
                        );
                      },
                      child: const Text('Fix Now'),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 18),

            // Skills in Progress Carousel
            _SectionHeader(
              title: 'Explore Skill Workspaces',
              actionLabel: 'Browse All',
              onAction: () => s.setTab(1),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 136,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: s.allSkills.take(6).length,
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (ctx, i) {
                  final sk = s.allSkills[i];
                  final accent = Color(sk.colorValue);
                  final pct = s.skillCompletion(sk.id);
                  return InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => SkillWorkspaceScreen(appState: s, skillId: sk.id),
                      ),
                    ),
                    child: Container(
                      width: 162,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: context.cardBg,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: context.borderColor),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: accent.withValues(alpha: 0.16),
                                  borderRadius: BorderRadius.circular(11),
                                ),
                                child: Icon(skillIconFor(sk.iconKey), color: accent, size: 18),
                              ),
                              const Spacer(),
                              Text(
                                '${(pct * 100).round()}%',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: accent,
                                ),
                              ),
                            ],
                          ),
                          const Spacer(),
                          Text(
                            sk.title,
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: context.textPrimary,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 6),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: LinearProgressIndicator(
                              value: pct,
                              minHeight: 5,
                              backgroundColor: context.borderColor,
                              color: accent,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 18),

            // Daily Targets Checklist
            const _SectionHeader(title: 'Daily Learning Targets'),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  children: AppState.dailyTasks.map((task) {
                    final done = s.completedDailyTasks.contains(task.id);
                    return ListTile(
                      onTap: () => s.toggleDailyTask(task),
                      leading: Icon(
                        done ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                        color: done ? AppColors.success : context.textMuted,
                      ),
                      title: Text(
                        task.title,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: done ? context.textMuted : context.textPrimary,
                          decoration: done ? TextDecoration.lineThrough : null,
                        ),
                      ),
                      subtitle: Text(
                        task.subtitle,
                        style: TextStyle(fontSize: 11.5, color: context.textMuted),
                      ),
                      trailing: TextButton(
                        onPressed: () {
                          switch (task.targetTab) {
                            case 'learn':
                              s.setTab(1);
                              break;
                            case 'code':
                              s.setTab(2);
                              break;
                            case 'tutor':
                              s.setTab(3);
                              break;
                          }
                        },
                        child: const Text('Go'),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
            const SizedBox(height: 18),

            // Weekly Performance Chart
            const _SectionHeader(title: 'Weekly Performance'),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          '${s.weeklyMinutes.reduce((a, b) => a + b)} min total',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: context.textPrimary,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          'Goal: ${s.dailyGoalMinutes}m/day',
                          style: TextStyle(fontSize: 11.5, color: context.textMuted),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    WeeklyActivityChart(
                      minutes: s.weeklyMinutes,
                      goalMinutes: s.dailyGoalMinutes,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _SectionHeader({
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: context.textPrimary,
          ),
        ),
        const Spacer(),
        if (actionLabel != null && onAction != null)
          TextButton(
            onPressed: onAction,
            child: Text(actionLabel!),
          ),
      ],
    );
  }
}
