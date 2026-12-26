import 'package:material_ui/material_ui.dart';
import '../data/leetcode_bank.dart';
import '../data/syllabus_classes.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/progress_ring.dart';
import '../widgets/skill_icons.dart';
import '../widgets/weekly_chart.dart';
import 'live_quiz_screen.dart';
import 'topic_reader_screen.dart';

class HomeDashboardScreen extends StatelessWidget {
  final AppState appState;
  const HomeDashboardScreen({super.key, required this.appState});

  @override
  Widget build(BuildContext context) {
    final s = appState;
    final myClass = SyllabusClassesData.byLabel(s.selectedClass);
    final dailyPct = (s.todayMinutes / s.dailyGoalMinutes).clamp(0.0, 1.0);
    final lcTotal = LeetCodeBank.problems.length;
    final lcSolved = s.solvedLeetCode.length;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
          children: [
            // Header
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
                        '${s.selectedClass.toUpperCase()}  •  SKILLVERSE',
                        style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.2,
                          color: AppColors.accent,
                        ),
                      ),
                      Text(
                        'Welcome, ${s.userName}',
                        style: TextStyle(fontSize: 17.5, fontWeight: FontWeight.w800, color: context.textPrimary),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Toggle theme',
                  onPressed: s.toggleTheme,
                  icon: Icon(s.isDarkMode ? Icons.light_mode_rounded : Icons.dark_mode_rounded),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppColors.success.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text('${s.xp} XP',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.success)),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // My Class Subjects Strip
            Row(
              children: [
                Text('${myClass.label} Syllabus',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: context.textPrimary)),
                const Spacer(),
                TextButton(onPressed: () => s.setTab(1), child: const Text('All Classes')),
              ],
            ),
            SizedBox(
              height: 40,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: SyllabusClassesData.classes.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (ctx, i) {
                  final cls = SyllabusClassesData.classes[i];
                  final selected = cls.id == myClass.id;
                  return ChoiceChip(
                    label: Text(cls.label),
                    visualDensity: VisualDensity.compact,
                    selected: selected,
                    selectedColor: Color(cls.colorValue),
                    labelStyle: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                      color: selected ? Colors.white : context.textPrimary,
                    ),
                    onSelected: (_) => s.setSelectedClass(cls.label),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),

            // Featured Subjects in Selected Class
            ...myClass.subjects.map((sub) {
              final accent = Color(sub.colorValue);
              final firstChapter = sub.chapters.first;
              final firstTopic = firstChapter.topics.first;
              final done = s.subjectCompletedTopics(sub);
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => TopicReaderScreen(
                        appState: s,
                        subject: sub,
                        chapter: firstChapter,
                        topic: firstTopic,
                      ),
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
                              color: accent.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(13),
                            ),
                            child: Icon(skillIconFor(sub.iconKey), color: accent, size: 22),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(sub.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5)),
                                Text(
                                  '${sub.chapters.length} chapters · $done/${sub.totalTopics} mastered · Theory + Diagrams',
                                  style: TextStyle(fontSize: 11.5, color: context.textMuted),
                                ),
                              ],
                            ),
                          ),
                          Icon(Icons.play_circle_fill_rounded, color: accent, size: 30),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
            const SizedBox(height: 10),

            // LeetCode Progress Snapshot Card
            InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () => s.setTab(2),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF1F1A36), Color(0xFF12233B)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.warning.withValues(alpha: 0.45)),
                ),
                child: Row(
                  children: [
                    ProgressRing(
                      progress: lcTotal == 0 ? 0 : lcSolved / lcTotal,
                      size: 64,
                      strokeWidth: 6,
                      color: AppColors.warning,
                      child: Text('$lcSolved/$lcTotal',
                          style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w900)),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('LEETCODE ARENA',
                              style: TextStyle(color: AppColors.warning, fontSize: 10.5, fontWeight: FontWeight.w800, letterSpacing: 1)),
                          const SizedBox(height: 2),
                          const Text('Practice Real Interview Problems',
                              style: TextStyle(color: Colors.white, fontSize: 14.5, fontWeight: FontWeight.w800)),
                          const SizedBox(height: 5),
                          Text(
                            'Easy ${s.leetCodeEasySolved}  •  Med ${s.leetCodeMediumSolved}  •  Hard ${s.leetCodeHardSolved}',
                            style: const TextStyle(color: Colors.white70, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded, color: AppColors.warning),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Quick Actions
            Row(
              children: [
                Expanded(
                  child: _ActionBox(
                    icon: Icons.quiz_rounded,
                    title: 'Live Quiz',
                    color: AppColors.accent,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => LiveQuizScreen(appState: s)),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _ActionBox(
                    icon: Icons.smart_toy_rounded,
                    title: 'AI Tutor',
                    color: AppColors.success,
                    onTap: () => s.setTab(3),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _ActionBox(
                    icon: Icons.account_circle_rounded,
                    title: 'Account',
                    color: AppColors.primaryBright,
                    onTap: () => s.setTab(4),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Daily Goal Checklist
            Text('Today\'s Study Plan',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: context.textPrimary)),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                      child: Row(
                        children: [
                          Text('${s.todayMinutes}/${s.dailyGoalMinutes} min today',
                              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                          const Spacer(),
                          Text('${(dailyPct * 100).round()}%',
                              style: const TextStyle(color: AppColors.accent, fontWeight: FontWeight.w800)),
                        ],
                      ),
                    ),
                    ...AppState.dailyTasks.map((task) {
                      final done = s.completedDailyTasks.contains(task.id);
                      return ListTile(
                        dense: true,
                        onTap: () => s.toggleDailyTask(task),
                        leading: Icon(
                          done ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                          color: done ? AppColors.success : context.textMuted,
                        ),
                        title: Text(task.title,
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                              decoration: done ? TextDecoration.lineThrough : null,
                            )),
                        subtitle: Text(task.subtitle, style: TextStyle(fontSize: 11, color: context.textMuted)),
                        trailing: TextButton(
                          onPressed: () {
                            if (task.targetTab == 'learn') s.setTab(1);
                            if (task.targetTab == 'code') s.setTab(2);
                            if (task.targetTab == 'tutor') s.setTab(3);
                          },
                          child: const Text('Open'),
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Weekly Activity Chart
            Text('Weekly Progress',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: context.textPrimary)),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: WeeklyActivityChart(minutes: s.weeklyMinutes, goalMinutes: s.dailyGoalMinutes),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionBox extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color color;
  final VoidCallback onTap;

  const _ActionBox({required this.icon, required this.title, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Column(
            children: [
              Icon(icon, color: color, size: 24),
              const SizedBox(height: 5),
              Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
            ],
          ),
        ),
      ),
    );
  }
}
