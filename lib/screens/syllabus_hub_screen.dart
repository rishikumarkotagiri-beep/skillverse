import 'package:material_ui/material_ui.dart';
import '../data/jntuh_syllabus.dart';
import '../data/languages_courses.dart';
import '../data/syllabus_classes.dart';
import '../models/syllabus_models.dart';
import '../services/content_repository.dart';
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
  // 0 = TS School (6-10), 1 = Inter (11-12 NCERT), 2 = JNTUH B.Tech (CSE/ECE), 3 = Languages
  int _track = 0;
  String _selectedTsClassId = 'ts_class_10';
  String _selectedInterId = 'inter_11';
  String _jntuhBranch = 'CSE';
  String _jntuhSem = '1-1';
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    final cls = widget.appState.selectedClass.toLowerCase();
    if (cls.contains('cse')) {
      _track = 2;
      _jntuhBranch = 'CSE';
    } else if (cls.contains('ece')) {
      _track = 2;
      _jntuhBranch = 'ECE';
    } else if (cls.contains('11') || cls.contains('12') || cls.contains('inter')) {
      _track = 1;
      _selectedInterId = cls.contains('12') ? 'inter_12' : 'inter_11';
    } else {
      _track = 0;
      final m = SyllabusClassesData.byLabel(widget.appState.selectedClass);
      if (SyllabusClassesData.tsSchoolClasses.any((c) => c.id == m.id)) {
        _selectedTsClassId = m.id;
      }
    }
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
            Expanded(child: Text('Building live notes for "$clean"…')),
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
        title: const Text('TS · NCERT · JNTUH · Code'),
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
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
            children: [
              TextField(
                controller: _searchCtrl,
                textInputAction: TextInputAction.search,
                onSubmitted: _searchAnyTopic,
                decoration: InputDecoration(
                  hintText: 'Search ANY chapter, unit or language topic…',
                  prefixIcon: const Icon(Icons.search_rounded),
                  isDense: true,
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.arrow_forward_rounded, color: AppColors.accent),
                    onPressed: () => _searchAnyTopic(_searchCtrl.text),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // 4-Track Selector
              SizedBox(
                height: 40,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    _TrackChip(label: 'TS 6–10', icon: Icons.school_rounded, selected: _track == 0, onTap: () => setState(() => _track = 0)),
                    _TrackChip(label: 'Inter 11–12', icon: Icons.menu_book_rounded, selected: _track == 1, onTap: () => setState(() => _track = 1)),
                    _TrackChip(label: 'JNTUH B.Tech', icon: Icons.engineering_rounded, selected: _track == 2, onTap: () => setState(() => _track = 2)),
                    _TrackChip(label: 'Languages', icon: Icons.code_rounded, selected: _track == 3, onTap: () => setState(() => _track = 3)),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              if (_track == 0) _buildSchoolSection(s, SyllabusClassesData.tsSchoolClasses, _selectedTsClassId, (id) => setState(() => _selectedTsClassId = id)),
              if (_track == 1) _buildSchoolSection(s, SyllabusClassesData.interClasses, _selectedInterId, (id) => setState(() => _selectedInterId = id)),
              if (_track == 2) _buildJntuhSection(s),
              if (_track == 3) _buildLanguagesSection(s),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSchoolSection(
    AppState s,
    List<SyllabusClass> list,
    String selectedId,
    void Function(String) onSelect,
  ) {
    final cls = list.firstWhere((c) => c.id == selectedId, orElse: () => list.first);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 38,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: list.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (ctx, i) {
              final c = list[i];
              final sel = c.id == cls.id;
              return ChoiceChip(
                label: Text(c.label),
                selected: sel,
                selectedColor: Color(c.colorValue),
                labelStyle: TextStyle(fontWeight: FontWeight.w700, fontSize: 12, color: sel ? Colors.white : context.textPrimary),
                onSelected: (_) {
                  onSelect(c.id);
                  s.setSelectedClass(c.label);
                },
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        _BannerCard(
          title: '${cls.label} · ${cls.board}',
          subtitle: cls.tagline,
          progress: s.classProgress(cls),
          accent: Color(cls.colorValue),
          badgeText: '${cls.subjects.length} subjects · ${cls.subjects.fold(0, (a, b) => a + b.chapters.length)} ch · ${ContentRepository.topicCountForClass(cls)} topics',
        ),
        const SizedBox(height: 12),
        ...cls.subjects.map((sub) => _SubjectCard(appState: s, subject: sub)),
      ],
    );
  }

  Widget _buildJntuhSection(AppState s) {
    final map = _jntuhBranch == 'CSE' ? JntuhSyllabusData.cseSemesters : JntuhSyllabusData.eceSemesters;
    final subjects = map[_jntuhSem] ?? [];
    final totalTopics = subjects.fold<int>(0, (sum, sub) => sum + sub.totalTopics);
    final doneTopics = subjects.fold<int>(0, (sum, sub) => sum + s.subjectCompletedTopics(sub));
    final pct = totalTopics == 0 ? 0.0 : doneTopics / totalTopics;
    final accent = _jntuhBranch == 'CSE' ? AppColors.primary : const Color(0xFFEC4899);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SegmentedButton<String>(
          segments: const [
            ButtonSegment(value: 'CSE', label: Text('JNTUH B.Tech CSE'), icon: Icon(Icons.computer_rounded, size: 17)),
            ButtonSegment(value: 'ECE', label: Text('JNTUH B.Tech ECE'), icon: Icon(Icons.memory_rounded, size: 17)),
          ],
          selected: {_jntuhBranch},
          onSelectionChanged: (sel) {
            setState(() => _jntuhBranch = sel.first);
            s.setSelectedClass('B.Tech ${sel.first} (JNTUH)');
          },
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 36,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: JntuhSyllabusData.semesters.length,
            separatorBuilder: (_, _) => const SizedBox(width: 7),
            itemBuilder: (ctx, i) {
              final sem = JntuhSyllabusData.semesters[i];
              final sel = sem == _jntuhSem;
              return ChoiceChip(
                label: Text('Sem $sem'),
                visualDensity: VisualDensity.compact,
                selected: sel,
                selectedColor: accent,
                labelStyle: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: sel ? Colors.white : context.textPrimary),
                onSelected: (_) => setState(() => _jntuhSem = sem),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        _BannerCard(
          title: 'JNTUH R22 · $_jntuhBranch — Sem $_jntuhSem',
          subtitle: 'Every year & semester syllabus with real course codes, units, formulas & exam tips.',
          progress: pct,
          accent: accent,
          badgeText: '${subjects.length} subjects · $doneTopics/$totalTopics units mastered',
        ),
        const SizedBox(height: 12),
        ...subjects.map((sub) => _SubjectCard(appState: s, subject: sub)),
      ],
    );
  }

  Widget _buildLanguagesSection(AppState s) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _BannerCard(
          title: 'Programming Languages & Courses',
          subtitle: 'C · C++ · Python · Java · JS/TS · SQL · DSA · AI/ML — structured theory + runnable code.',
          progress: 0,
          accent: AppColors.accent,
          badgeText: '8 complete tracks · Run live in LeetCode Playground',
          hideRing: true,
        ),
        const SizedBox(height: 12),
        ...LanguagesCoursesData.courses.map((sub) => _SubjectCard(appState: s, subject: sub)),
      ],
    );
  }
}

class _TrackChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _TrackChip({required this.label, required this.icon, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        avatar: Icon(icon, size: 15, color: selected ? Colors.white : AppColors.accent),
        label: Text(label),
        selected: selected,
        selectedColor: AppColors.primary,
        labelStyle: TextStyle(fontWeight: FontWeight.w700, fontSize: 12, color: selected ? Colors.white : context.textPrimary),
        onSelected: (_) => onTap(),
      ),
    );
  }
}

class _BannerCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final double progress;
  final Color accent;
  final String badgeText;
  final bool hideRing;

  const _BannerCard({
    required this.title,
    required this.subtitle,
    required this.progress,
    required this.accent,
    required this.badgeText,
    this.hideRing = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: LinearGradient(
          colors: [accent.withValues(alpha: context.isDark ? 0.28 : 0.15), context.cardBg],
        ),
        border: Border.all(color: accent.withValues(alpha: 0.45)),
      ),
      child: Row(
        children: [
          if (!hideRing) ...[
            ProgressRing(
              progress: progress,
              size: 56,
              strokeWidth: 5.5,
              color: accent,
              child: Text('${(progress * 100).round()}%', style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800)),
            ),
            const SizedBox(width: 14),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w900, color: context.textPrimary)),
                const SizedBox(height: 3),
                Text(subtitle, style: TextStyle(fontSize: 11.5, color: context.textMuted)),
                const SizedBox(height: 5),
                Text(badgeText, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: accent)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SubjectCard extends StatelessWidget {
  final AppState appState;
  final SyllabusSubject subject;

  const _SubjectCard({required this.appState, required this.subject});

  @override
  Widget build(BuildContext context) {
    final accent = Color(subject.colorValue);
    final pct = appState.subjectProgress(subject);
    final done = appState.subjectCompletedTopics(subject);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          leading: Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(skillIconFor(subject.iconKey), color: accent, size: 21),
          ),
          title: Text(subject.name, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5, color: context.textPrimary)),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('$done/${ContentRepository.topicCountForSubject(subject)} topics mastered · ${subject.chapters.length} ch/units',
                  style: TextStyle(fontSize: 11, color: context.textMuted)),
              const SizedBox(height: 4),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(value: pct, minHeight: 4, color: accent, backgroundColor: context.borderColor),
              ),
            ],
          ),
          children: subject.chapters.map((ch) {
            final topics = ContentRepository.topicsFor(ch);
            final chDone = topics.where((t) => appState.completedTopics.contains(t.id)).length;
            return Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
              child: Material(
                color: context.cardElevated,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                  side: BorderSide(color: context.borderColor),
                ),
                clipBehavior: Clip.antiAlias,
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text('Ch ${ch.number}: ${ch.title}',
                                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: accent)),
                          ),
                          Text('$chDone/${topics.length}',
                              style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: chDone == topics.length && topics.isNotEmpty ? AppColors.success : context.textMuted)),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(ch.overview, style: TextStyle(fontSize: 11, color: context.textMuted)),
                      ...List.generate(topics.length, (idx) {
                        final topic = topics[idx];
                        final next = idx + 1 < topics.length ? topics[idx + 1] : null;
                        final isDone = appState.completedTopics.contains(topic.id);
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
                            size: 18,
                          ),
                          title: Text('${idx + 1}. ${topic.title}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5)),
                          subtitle: Text('${topic.minutes} min · ${topic.summary}',
                              maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10.5)),
                          trailing: const Icon(Icons.chevron_right_rounded, size: 18),
                        );
                      }),
                      if (ch.quiz.isNotEmpty)
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton.icon(
                            onPressed: () => _openQuiz(context, ch),
                            icon: const Icon(Icons.quiz_outlined, size: 15),
                            label: Text('Quiz (${ch.quiz.length} Q)', style: const TextStyle(fontSize: 11.5)),
                          ),
                        ),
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

  void _openQuiz(BuildContext context, SyllabusChapter ch) {
    showModalBottomSheet(
      context: context,
      backgroundColor: context.cardBg,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => _MiniQuizSheet(appState: appState, chapter: ch),
    );
  }
}

class _MiniQuizSheet extends StatefulWidget {
  final AppState appState;
  final SyllabusChapter chapter;
  const _MiniQuizSheet({required this.appState, required this.chapter});

  @override
  State<_MiniQuizSheet> createState() => _MiniQuizSheetState();
}

class _MiniQuizSheetState extends State<_MiniQuizSheet> {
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
          Text('Ch ${widget.chapter.number} Quiz (${_idx + 1}/${widget.chapter.quiz.length})',
              style: const TextStyle(color: AppColors.accent, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Text(q.question, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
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
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), border: Border.all(color: border)),
                  child: Text(q.options[i]),
                ),
              ),
            );
          }),
          if (_checked)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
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
                    }
                  },
            child: Text(!_checked ? 'Check Answer' : (_idx + 1 < widget.chapter.quiz.length ? 'Next' : 'Finish')),
          ),
        ],
      ),
    );
  }
}
