import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../models/syllabus_models.dart';
import '../services/content_repository.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/concept_diagram.dart';

class TopicReaderScreen extends StatefulWidget {
  final AppState appState;
  final SyllabusSubject subject;
  final SyllabusChapter chapter;
  final SyllabusTopic topic;
  final SyllabusTopic? nextTopic;

  const TopicReaderScreen({
    super.key,
    required this.appState,
    required this.subject,
    required this.chapter,
    required this.topic,
    this.nextTopic,
  });

  @override
  State<TopicReaderScreen> createState() => _TopicReaderScreenState();
}

class _TopicReaderScreenState extends State<TopicReaderScreen> {
  final ScrollController _scrollCtrl = ScrollController();
  double _readProgress = 0.0;

  @override
  void initState() {
    super.initState();
    _scrollCtrl.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollCtrl.removeListener(_onScroll);
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollCtrl.hasClients) return;
    final max = _scrollCtrl.position.maxScrollExtent;
    final next = max <= 0 ? 1.0 : (_scrollCtrl.offset / max).clamp(0.0, 1.0);
    if ((next - _readProgress).abs() > 0.01) {
      setState(() => _readProgress = next);
    }
  }

  Widget _fadeSlide(int order, Widget child) {
    return TweenAnimationBuilder<double>(
      key: ValueKey('${widget.topic.id}_sec_$order'),
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 280 + (order.clamp(0, 6) * 55)),
      curve: Curves.easeOutCubic,
      builder: (context, value, w) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, (1.0 - value) * 14),
          child: w,
        ),
      ),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.appState;
    final t = widget.topic;
    final done = s.completedTopics.contains(t.id);
    final accent = Color(widget.subject.colorValue);

    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.subject.name} · Ch ${widget.chapter.number}'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(3),
          child: LinearProgressIndicator(
            value: _readProgress,
            minHeight: 3,
            backgroundColor: context.borderColor.withValues(alpha: 0.35),
            valueColor: AlwaysStoppedAnimation<Color>(accent),
          ),
        ),
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: ListView(
            controller: _scrollCtrl,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 114),
            children: [
              _fadeSlide(
                0,
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: accent.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '${widget.subject.className}  •  ${widget.chapter.title}',
                            style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: accent),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: context.cardElevated,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: context.borderColor),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.schedule_rounded, size: 13, color: context.textMuted),
                              const SizedBox(width: 4),
                              Text(
                                '${t.minutes} min read',
                                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: context.textMuted),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      t.title,
                      style: TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.w900,
                        color: context.textPrimary,
                        height: 1.24,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      t.summary,
                      style: TextStyle(fontSize: 14, color: context.textMuted, height: 1.45),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // VISUAL DIAGRAM & OPTIONAL REAL PHOTO (strictly verified only!)
              if (ConceptDiagramCard.hasValidDiagram(t.diagramKey) ||
                  (t.wikiLookupTitle != null && t.wikiLookupTitle!.trim().isNotEmpty)) ...[
                _fadeSlide(
                  1,
                  ConceptDiagramCard(
                    diagramKey: t.diagramKey,
                    caption: t.diagramCaption,
                    wikiLookupTitle: t.wikiLookupTitle,
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // SIMPLE ANALOGY & INTUITION
              if (t.analogy != null && t.analogy!.trim().isNotEmpty) ...[
                _fadeSlide(
                  2,
                  Container(
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppColors.accent.withValues(alpha: context.isDark ? 0.2 : 0.12),
                          AppColors.primary.withValues(alpha: context.isDark ? 0.14 : 0.06),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.accent.withValues(alpha: 0.4)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.lightbulb_rounded, color: AppColors.accent, size: 22),
                        const SizedBox(width: 11),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Simple Analogy & Intuition',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.accent,
                                  letterSpacing: 0.2,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                t.analogy!,
                                style: TextStyle(
                                  fontSize: 13.8,
                                  height: 1.5,
                                  color: context.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // THEORY SECTION
              _fadeSlide(
                3,
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Theory & Concept',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: context.textPrimary),
                    ),
                    const SizedBox(height: 8),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: t.theoryParagraphs.map((p) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 11),
                              child: SelectableText(
                                p,
                                style: TextStyle(fontSize: 14.3, height: 1.6, color: context.textPrimary),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // COPYABLE FORMULA / SYNTAX BOX
              if (t.formulaBox != null && t.formulaBox!.isNotEmpty) ...[
                const SizedBox(height: 16),
                _fadeSlide(
                  4,
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'Key Formula / Syntax',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: context.textPrimary),
                          ),
                          const Spacer(),
                          TextButton.icon(
                            onPressed: () {
                              Clipboard.setData(ClipboardData(text: t.formulaBox!));
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Formula / syntax copied!'),
                                  duration: Duration(seconds: 1),
                                ),
                              );
                            },
                            icon: const Icon(Icons.copy_rounded, size: 15),
                            label: const Text('Copy'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              AppColors.primary.withValues(alpha: context.isDark ? 0.25 : 0.12),
                              AppColors.accent.withValues(alpha: context.isDark ? 0.18 : 0.08),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.accent.withValues(alpha: 0.45)),
                        ),
                        child: SelectableText(
                          t.formulaBox!,
                          style: TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            height: 1.55,
                            color: context.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              // WORKED EXAMPLE
              if (t.workedExample != null && t.workedExample!.isNotEmpty) ...[
                const SizedBox(height: 16),
                _fadeSlide(
                  5,
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Solved Example',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: context.textPrimary),
                      ),
                      const SizedBox(height: 8),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(Icons.edit_note_rounded, color: AppColors.success, size: 22),
                              const SizedBox(width: 10),
                              Expanded(
                                child: SelectableText(
                                  t.workedExample!,
                                  style: TextStyle(fontSize: 13.8, height: 1.55, color: context.textPrimary),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              // COMMON MISTAKE TO AVOID
              if (t.commonMistake != null && t.commonMistake!.trim().isNotEmpty) ...[
                const SizedBox(height: 14),
                _fadeSlide(
                  5,
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.danger.withValues(alpha: context.isDark ? 0.14 : 0.08),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.danger.withValues(alpha: 0.4)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.warning_amber_rounded, color: AppColors.danger, size: 21),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Common Mistake to Avoid',
                                style: TextStyle(fontSize: 12.2, fontWeight: FontWeight.w800, color: AppColors.danger),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                t.commonMistake!,
                                style: TextStyle(fontSize: 13.2, color: context.textPrimary, height: 1.45),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],

              // KEY POINTS
              const SizedBox(height: 16),
              _fadeSlide(
                6,
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Important Points to Remember',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: context.textPrimary),
                    ),
                    const SizedBox(height: 8),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: t.keyPoints
                              .map((kp) => Padding(
                                    padding: const EdgeInsets.only(bottom: 8),
                                    child: Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 17),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(kp, style: TextStyle(fontSize: 13.5, color: context.textPrimary, height: 1.45)),
                                        ),
                                      ],
                                    ),
                                  ))
                              .toList(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // EXAM TIP
              if (t.examTip != null && t.examTip!.isNotEmpty) ...[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.warning.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.warning.withValues(alpha: 0.38)),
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
                              'Exam / Interview Tip',
                              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.warning),
                            ),
                            const SizedBox(height: 4),
                            Text(t.examTip!, style: TextStyle(fontSize: 13, color: context.textPrimary, height: 1.45)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: () {
                  s.setTab(3);
                  Navigator.of(context).popUntil((r) => r.isFirst);
                  s.sendTutorMessage(
                    'Explain "${t.title}" (${widget.subject.className} ${widget.subject.name}) with another simple example.',
                    mode: 'Explain Simply',
                  );
                },
                icon: const Icon(Icons.smart_toy_rounded),
                label: const Text('Ask AI Tutor a Doubt About This Topic'),
              ),

              if (widget.nextTopic != null) ...[
                const SizedBox(height: 10),
                FilledButton.tonalIcon(
                  onPressed: () {
                    final all = ContentRepository.topicsFor(widget.chapter);
                    final idx = all.indexWhere((x) => x.id == widget.nextTopic!.id);
                    final afterNext = (idx >= 0 && idx + 1 < all.length) ? all[idx + 1] : null;
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute(
                        builder: (_) => TopicReaderScreen(
                          appState: s,
                          subject: widget.subject,
                          chapter: widget.chapter,
                          topic: widget.nextTopic!,
                          nextTopic: afterNext,
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.arrow_forward_rounded),
                  label: Text('Next: ${widget.nextTopic!.title}'),
                ),
              ],
            ],
          ),
        ),
      ),
      bottomSheet: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          decoration: BoxDecoration(
            color: context.cardBg,
            border: Border(top: BorderSide(color: context.borderColor)),
          ),
          child: Align(
            heightFactor: 1.0,
            alignment: Alignment.center,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 820),
              child: SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: done ? AppColors.success : AppColors.primary,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    s.toggleTopicCompleted(t);
                    setState(() {});
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(done ? 'Topic marked incomplete' : 'Topic mastered! +40 XP saved to your account'),
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  },
                  icon: Icon(done ? Icons.check_circle_rounded : Icons.done_all_rounded),
                  label: Text(
                    done ? 'Mastered (Tap to Undo)' : 'Mark Topic Complete (+40 XP)',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
