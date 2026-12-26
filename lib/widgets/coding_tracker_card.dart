import 'package:material_ui/material_ui.dart';
import '../data/leetcode_bank.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/progress_ring.dart';

/// Full LeetCode-style Progress Tracker Card:
/// - Total Solved Ring (X / 310+)
/// - Easy / Medium / Hard progress bars
/// - Live Acceptance Rate & Submissions count
/// - 12-Week Activity Heatmap driven by REAL saved submissions
/// - Topic-Wise Mastery breakdown (clickable to filter problems!)
class CodingTrackerCard extends StatelessWidget {
  final AppState appState;
  final void Function(String topic)? onTopicSelected;

  const CodingTrackerCard({
    super.key,
    required this.appState,
    this.onTopicSelected,
  });

  @override
  Widget build(BuildContext context) {
    final s = appState;
    final total = LeetCodeBank.problems.length;
    final solvedTotal = s.solvedLeetCode.length;
    final easyTot = LeetCodeBank.countByDifficulty('Easy');
    final medTot = LeetCodeBank.countByDifficulty('Medium');
    final hardTot = LeetCodeBank.countByDifficulty('Hard');
    final subsTotal = s.submissions.length;
    final subsAccepted = s.submissions.where((x) => x.accepted).length;
    final accRate = subsTotal == 0 ? 0 : ((subsAccepted / subsTotal) * 100).round();

    // Build 12-week (84-day) real submission activity map
    final today = DateTime.now();
    final dayCounts = <String, int>{};
    for (final sub in s.submissions) {
      final key = '${sub.timestamp.year}-${sub.timestamp.month}-${sub.timestamp.day}';
      dayCounts[key] = (dayCounts[key] ?? 0) + 1;
    }

    final trackedTopics = [
      'Array',
      'String',
      'Hash Table',
      'Sliding Window',
      'Two Pointers',
      'Stack',
      'Binary Search',
      'Dynamic Programming',
      'Greedy',
      'Math',
      'Bit Manipulation',
      'Graphs',
      'Trees',
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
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
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    children: [
                      _DiffRow(label: 'Easy', solved: s.leetCodeEasySolved, total: easyTot, color: AppColors.success),
                      const SizedBox(height: 5),
                      _DiffRow(label: 'Medium', solved: s.leetCodeMediumSolved, total: medTot, color: AppColors.warning),
                      const SizedBox(height: 5),
                      _DiffRow(label: 'Hard', solved: s.leetCodeHardSolved, total: hardTot, color: AppColors.danger),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _MiniStat(label: 'Subs', value: '$subsTotal', color: AppColors.accent),
                _MiniStat(label: 'Accepted', value: '$subsAccepted', color: AppColors.success),
                _MiniStat(label: 'Acc Rate', value: '$accRate%', color: AppColors.primaryBright),
                _MiniStat(label: 'Streak', value: '${s.streakDays}d', color: AppColors.warning),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              '12-Week Coding Activity Heatmap',
              style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: context.textMuted),
            ),
            const SizedBox(height: 6),
            // 12 columns x 7 rows heatmap
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: List.generate(12, (week) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 4),
                    child: Column(
                      children: List.generate(7, (dow) {
                        final daysAgo = (11 - week) * 7 + (6 - dow);
                        final dt = today.subtract(Duration(days: daysAgo));
                        final key = '${dt.year}-${dt.month}-${dt.day}';
                        final c = dayCounts[key] ?? 0;
                        final color = c == 0
                            ? context.borderColor.withValues(alpha: 0.45)
                            : c == 1
                                ? AppColors.success.withValues(alpha: 0.4)
                                : c <= 3
                                    ? AppColors.success.withValues(alpha: 0.72)
                                    : AppColors.success;
                        return Container(
                          width: 11,
                          height: 11,
                          margin: const EdgeInsets.only(bottom: 4),
                          decoration: BoxDecoration(
                            color: color,
                            borderRadius: BorderRadius.circular(3),
                          ),
                        );
                      }),
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Topic Mastery Tracker (tap to filter)',
              style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: context.textMuted),
            ),
            const SizedBox(height: 6),
            SizedBox(
              height: 30,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: trackedTopics.length,
                separatorBuilder: (_, _) => const SizedBox(width: 6),
                itemBuilder: (ctx, i) {
                  final topic = trackedTopics[i];
                  final tot = LeetCodeBank.countByTopic(topic);
                  final done = LeetCodeBank.problems
                      .where((p) => p.topics.contains(topic) && s.solvedLeetCode.contains(p.id))
                      .length;
                  return InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () => onTopicSelected?.call(topic),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                      decoration: BoxDecoration(
                        color: done > 0
                            ? AppColors.success.withValues(alpha: 0.16)
                            : context.cardElevated,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: done > 0 ? AppColors.success.withValues(alpha: 0.45) : context.borderColor,
                        ),
                      ),
                      child: Text(
                        '$topic $done/$tot',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: done > 0 ? AppColors.success : context.textPrimary,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DiffRow extends StatelessWidget {
  final String label;
  final int solved;
  final int total;
  final Color color;
  const _DiffRow({required this.label, required this.solved, required this.total, required this.color});

  @override
  Widget build(BuildContext context) {
    final pct = total == 0 ? 0.0 : solved / total;
    return Row(
      children: [
        SizedBox(width: 52, child: Text(label, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: color))),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(5),
            child: LinearProgressIndicator(value: pct, minHeight: 6, color: color, backgroundColor: context.borderColor),
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 48,
          child: Text('$solved/$total', textAlign: TextAlign.right, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: context.textMuted)),
        ),
      ],
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _MiniStat({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w900, color: color)),
        Text(label, style: TextStyle(fontSize: 10, color: context.textMuted)),
      ],
    );
  }
}
