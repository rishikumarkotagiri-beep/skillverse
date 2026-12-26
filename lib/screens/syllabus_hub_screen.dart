import 'package:material_ui/material_ui.dart';
import '../data/syllabus_classes.dart';
import '../data/syllabus_subjects.dart';
import '../models/syllabus_models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/progress_ring.dart';
import '../widgets/skill_icons.dart';
import 'live_quiz_screen.dart';
import 'skill_workspace_screen.dart';
import 'topic_reader_screen.dart';

class SyllabusHubScreen extends StatefulWidget {
  final AppState appState;
  const SyllabusHubScreen({super.key, required this.appState});

  @override
  State<SyllabusHubScreen> createState() => _SyllabusHubScreenState();
}

class _SyllabusHubScreenState extends State<SyllabusHubScreen> {
  int _mode = 0; // 0 = By Class (6-12), 1 = By Subject (CS/Tech)
  String _selectedClassId = 'class_10';
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    final matched = SyllabusClassesData.byLabel(widget.appState.selectedClass);
    _selectedClassId = matched.id;
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _searchAnyTopic(String q) async {
    final clean = q.trim();
    if (clean.isEmpty) return;
    _searchCtrl.clear();
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        content: Row(
          children: [
            const CircularProgressIndicator(),
            const SizedBox(width: 14),
            Expanded(child: Text('Building live study notes for "$clean"…')),
          ],
        ),
      ),
    );
    final sk = await widget.appState.buildLiveSkillWorkspace(clean);
    if (!mounted) return;
    Navigator.of(context, rootNavigator: true).pop();
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => SkillWorkspaceScreen(appState: widget.appState, skillId: sk.id)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.appState;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Complete Syllabus'),
        actions: [
          TextButton.icon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => LiveQuizScreen(appState: s)),
            ),
            icon: const Icon(Icons.quiz_rounded, size: 17),
            label: const Text('Live Quiz'),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: s,
        builder: (ctx, _) {
          final currentClass = SyllabusClassesData.classes.firstWhere(
            (c) => c.id == _selectedClassId,
            orElse: () => SyllabusClassesData.classes.first,
          );
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
            children: [
              // Universal Live Search
              TextField(
                controller: _searchCtrl,
                textInputAction: TextInputAction.search,
                onSubmitted: _searchAnyTopic,
                decoration: InputDecoration(
                  hintText: 'Search ANY chapter or topic (e.g. Optics, Docker)…',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.arrow_forward_rounded, color: AppColors.accent),
                    onPressed: () => _searchAnyTopic(_searchCtrl.text),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              SegmentedButton<int>(
                segments: const [
                  ButtonSegment(value: 0, label: Text('By Class (6–12)'), icon: Icon(Icons.school_rounded, size: 17)),
                  ButtonSegment(value: 1, label: Text('CS & Tech Subjects'), icon: Icon(Icons.code_rounded, size: 17)),
                ],
                selected: {_mode},
                onSelectionChanged: (sel) => setState(() => _mode = sel.first),
              ),
              const SizedBox(height: 14),

              if (_mode == 0) ...[
                // Class selector strip
                SizedBox(
                  height: 40,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: SyllabusClassesData.classes.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (ctx, i) {
                      final cls = SyllabusClassesData.classes[i];
                      final sel = cls.id == _selectedClassId;
                      return ChoiceChip(
                        label: Text(cls.label),
                        selected: sel,
                        selectedColor: Color(cls.colorValue),
                        labelStyle: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                          color: sel ? Colors.white : context.textPrimary,
                        ),
                        onSelected: (_) {
                          setState(() => _selectedClassId = cls.id);
                          s.setSelectedClass(cls.label);
                        },
                      );
                    },
                  ),
                ),
                const SizedBox(height: 14),

                // Class summary hero card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    gradient: LinearGradient(
                      colors: [
                        Color(currentClass.colorValue).withValues(alpha: context.isDark ? 0.30 : 0.16),
                        context.cardBg,
                      ],
                    ),
                    border: Border.all(color: Color(currentClass.colorValue).withValues(alpha: 0.45)),
                  ),
                  child: Row(
                    children: [
                      ProgressRing(
                        progress: s.classProgress(currentClass),
                        size: 58,
                        strokeWidth: 5.5,
                        color: Color(currentClass.colorValue),
                        child: Text(
                          '${(s.classProgress(currentClass) * 100).round()}%',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${currentClass.label} · ${currentClass.board}',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: context.textPrimary),
                            ),
                            const SizedBox(height: 3),
                            Text(currentClass.tagline, style: TextStyle(fontSize: 12, color: context.textMuted)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                ...currentClass.subjects.map((sub) => _SubjectExpansionCard(appState: s, subject: sub)),
              ] else ...[
                ...SyllabusSubjectsData.subjects.map((sub) => _SubjectExpansionCard(appState: s, subject: sub)),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _SubjectExpansionCard extends StatelessWidget {
  final AppState appState;
  final SyllabusSubject subject;

  const _SubjectExpansionCard({required this.appState, required this.subject});

  @override
  Widget build(BuildContext context) {
    final accent = Color(subject.colorValue);
    final pct = appState.subjectProgress(subject);
    final done = appState.subjectCompletedTopics(subject);

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: ExpansionTile(
          initiallyExpanded: true,
          tilePadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          leading: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(skillIconFor(subject.iconKey), color: accent, size: 22),
          ),
          title: Text(
            subject.name,
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15.5, color: context.textPrimary),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$done/${subject.totalTopics} topics completed · ${subject.chapters.length} chapters',
                style: TextStyle(fontSize: 11.5, color: context.textMuted),
              ),
              const SizedBox(height: 5),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: pct,
                  minHeight: 4,
                  color: accent,
                  backgroundColor: context.borderColor,
                ),
              ),
            ],
          ),
          children: subject.chapters.map((ch) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
              child: Material(
                color: context.cardElevated,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: BorderSide(color: context.borderColor),
                ),
                clipBehavior: Clip.antiAlias,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Chapter ${ch.number}: ${ch.title}',
                      style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5, color: accent),
                    ),
                    const SizedBox(height: 2),
                    Text(ch.overview, style: TextStyle(fontSize: 11.5, color: context.textMuted)),
                    const SizedBox(height: 8),
                    ...List.generate(ch.topics.length, (idx) {
                      final topic = ch.topics[idx];
                      final isDone = appState.completedTopics.contains(topic.id);
                      final next = idx + 1 < ch.topics.length ? ch.topics[idx + 1] : null;
                      return ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => TopicReaderScreen(
                              appState: appState,
                              subject: subject,
                              chapter: ch,
                              topic: topic,
                              nextTopic: next,
                            ),
                          ),
                        ),
                        leading: Icon(
                          isDone ? Icons.check_circle_rounded : Icons.menu_book_rounded,
                          color: isDone ? AppColors.success : accent,
                          size: 20,
                        ),
                        title: Text(topic.title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                        subtitle: Text(
                          '${topic.minutes} min · Theory + Diagram',
                          style: TextStyle(fontSize: 11, color: context.textMuted),
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded, size: 20),
                      );
                    }),
                    if (ch.quiz.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton.icon(
                          onPressed: () => _openChapterQuiz(context, ch),
                          icon: const Icon(Icons.quiz_outlined, size: 16),
                          label: Text('Chapter Quiz (${ch.quiz.length} Q)'),
                        ),
                      ),
                    ],
                  ],
                ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  void _openChapterQuiz(BuildContext context, SyllabusChapter ch) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.cardBg,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => _ChapterQuizSheet(appState: appState, chapter: ch),
    );
  }
}

class _ChapterQuizSheet extends StatefulWidget {
  final AppState appState;
  final SyllabusChapter chapter;
  const _ChapterQuizSheet({required this.appState, required this.chapter});

  @override
  State<_ChapterQuizSheet> createState() => _ChapterQuizSheetState();
}

class _ChapterQuizSheetState extends State<_ChapterQuizSheet> {
  int _idx = 0;
  int? _sel;
  bool _checked = false;
  int _score = 0;

  @override
  Widget build(BuildContext context) {
    final q = widget.chapter.quiz[_idx];
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Ch ${widget.chapter.number} Quiz (${_idx + 1}/${widget.chapter.quiz.length})',
            style: const TextStyle(color: AppColors.accent, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          Text(q.question, style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          ...List.generate(q.options.length, (i) {
            Color border = context.borderColor;
            if (_checked && i == q.correctIndex) border = AppColors.success;
            if (_checked && _sel == i && i != q.correctIndex) border = AppColors.danger;
            if (!_checked && _sel == i) border = AppColors.primary;
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: _checked ? null : () => setState(() => _sel = i),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: border, width: _sel == i || (_checked && i == q.correctIndex) ? 1.8 : 1),
                  ),
                  child: Text(q.options[i]),
                ),
              ),
            );
          }),
          if (_checked)
            Padding(
              padding: const EdgeInsets.only(top: 4, bottom: 10),
              child: Text(q.explanation, style: const TextStyle(color: AppColors.success, fontSize: 12.5)),
            ),
          FilledButton(
            onPressed: !_checked
                ? (_sel == null
                    ? null
                    : () => setState(() {
                          _checked = true;
                          if (_sel == q.correctIndex) _score++;
                        }))
                : () {
                    if (_idx + 1 < widget.chapter.quiz.length) {
                      setState(() {
                        _idx++;
                        _sel = null;
                        _checked = false;
                      });
                    } else {
                      final pct = ((_score / widget.chapter.quiz.length) * 100).round();
                      widget.appState.recordQuizResult(
                        skillId: widget.chapter.id,
                        scorePercent: pct,
                        missedTopics: pct < 100 ? [widget.chapter.title] : [],
                        masteredTopics: pct == 100 ? [widget.chapter.title] : [],
                      );
                      Navigator.of(context).pop();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Chapter quiz complete: $pct% score saved!')),
                      );
                    }
                  },
            child: Text(!_checked
                ? 'Check Answer'
                : (_idx + 1 < widget.chapter.quiz.length ? 'Next Question' : 'Finish Quiz')),
          ),
        ],
      ),
    );
  }
}
