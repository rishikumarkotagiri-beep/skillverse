import 'package:material_ui/material_ui.dart';
import '../models/skill_models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/code_block.dart';

class LessonReaderScreen extends StatefulWidget {
  final AppState appState;
  final SkillWorkspaceData skill;
  final SkillLesson lesson;

  const LessonReaderScreen({
    super.key,
    required this.appState,
    required this.skill,
    required this.lesson,
  });

  @override
  State<LessonReaderScreen> createState() => _LessonReaderScreenState();
}

class _LessonReaderScreenState extends State<LessonReaderScreen> {
  bool _deepDive = false;

  @override
  Widget build(BuildContext context) {
    final s = widget.appState;
    final done = s.completedLessons.contains(widget.lesson.id);
    final bookmarked = s.bookmarkedLessons.contains(widget.lesson.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.skill.title),
        actions: [
          IconButton(
            tooltip: bookmarked ? 'Remove bookmark' : 'Bookmark lesson',
            onPressed: () {
              s.toggleBookmarkLesson(widget.lesson.id);
              setState(() {});
            },
            icon: Icon(
              bookmarked ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
              color: bookmarked ? AppColors.warning : null,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
        children: [
          Text(
            widget.lesson.title,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: context.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(Icons.schedule_rounded, size: 15, color: AppColors.accent),
              const SizedBox(width: 4),
              Text(
                '${widget.lesson.minutes} min read',
                style: TextStyle(fontSize: 12.5, color: context.textMuted),
              ),
              const SizedBox(width: 14),
              if (done)
                const Row(
                  children: [
                    Icon(Icons.check_circle_rounded, size: 15, color: AppColors.success),
                    SizedBox(width: 4),
                    Text(
                      'Completed',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: AppColors.success,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 16),

          // Level toggle
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(value: false, label: Text('Explain Simply'), icon: Icon(Icons.lightbulb_outline_rounded)),
              ButtonSegment(value: true, label: Text('Deep Dive'), icon: Icon(Icons.science_outlined)),
            ],
            selected: {_deepDive},
            onSelectionChanged: (sel) => setState(() => _deepDive = sel.first),
          ),
          const SizedBox(height: 14),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _deepDive ? 'Technical Deep Dive' : 'Simple Intuition',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.6,
                      color: AppColors.accent,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _deepDive ? widget.lesson.deepDive : widget.lesson.simpleExplanation,
                    style: TextStyle(
                      fontSize: 14.5,
                      height: 1.55,
                      color: context.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          Text(
            'Worked Example',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: context.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          CodeBlock(
            code: widget.lesson.codeExample,
            language: widget.lesson.codeLanguage,
          ),
          const SizedBox(height: 16),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Key Takeaways',
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                      color: context.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...widget.lesson.keyTakeaways.map(
                    (t) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.check_circle_outline_rounded,
                              size: 17, color: AppColors.success),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              t,
                              style: TextStyle(fontSize: 13.5, color: context.textPrimary, height: 1.4),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.warning.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.warning.withValues(alpha: 0.35)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.tips_and_updates_rounded, color: AppColors.warning, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Interview & Exam Tip',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: AppColors.warning,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.lesson.interviewTip,
                        style: TextStyle(fontSize: 13, color: context.textPrimary, height: 1.4),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          OutlinedButton.icon(
            onPressed: () {
              s.setTutorContextSkill(widget.skill.id);
              s.setTab(3);
              Navigator.of(context).popUntil((route) => route.isFirst);
              s.sendTutorMessage(
                'Explain "${widget.lesson.title}" with an extra real-world example and quiz me.',
                mode: 'Real-World Example',
              );
            },
            icon: const Icon(Icons.smart_toy_rounded),
            label: const Text('Ask AI Tutor About This Lesson'),
          ),
        ],
      ),
      bottomSheet: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          decoration: BoxDecoration(
            color: context.cardBg,
            border: Border(top: BorderSide(color: context.borderColor)),
          ),
          child: SizedBox(
            width: double.infinity,
            height: 48,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: done ? AppColors.success : AppColors.primary,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                s.toggleLessonCompleted(
                  widget.skill.id,
                  widget.lesson.id,
                  widget.lesson.minutes,
                );
                setState(() {});
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(done
                        ? 'Lesson marked incomplete'
                        : 'Lesson completed! +35 XP awarded'),
                    duration: const Duration(seconds: 2),
                  ),
                );
              },
              icon: Icon(done ? Icons.check_circle_rounded : Icons.done_all_rounded),
              label: Text(
                done ? 'Completed (Tap to Undo)' : 'Mark Lesson Complete (+35 XP)',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
