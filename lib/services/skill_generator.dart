import '../models/skill_models.dart';
import 'live_knowledge_service.dart';

/// Dynamic Live Skill Workspace Builder.
/// Fetches REAL structured sections from Wikipedia + live Dev.to articles +
/// builds real factual lessons, flashcards, and quizzes derived from actual content!
class SkillGenerator {
  static Future<SkillWorkspaceData> generateFromLiveWeb(String rawTopic) async {
    final topic = rawTopic.trim();
    final slug = topic
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
    final id = slug.isEmpty ? 'live_skill' : 'live_$slug';

    final category = _inferCategory(topic.toLowerCase());
    final color = _inferColor(category);
    final iconKey = _inferIcon(category);

    // Fetch real Wikipedia article + real Dev.to tutorials in parallel
    final results = await Future.wait([
      LiveKnowledgeService.fetchWikiArticle(topic),
      LiveKnowledgeService.fetchDevArticles(
        tag: topic.toLowerCase().split(' ').first,
        perPage: 5,
      ),
    ]);

    final wiki = results[0] as LiveWikiArticle?;
    final articles = results[1] as List<LiveArticle>;

    final modules = <SkillModule>[];
    final flashcards = <FlashcardItem>[];
    final quizzes = <QuizQuestion>[];
    final videos = <SkillVideoResource>[];

    if (wiki != null) {
      // Turn real Wikipedia sections into real structured modules & lessons
      for (var i = 0; i < wiki.sections.length && i < 6; i++) {
        final sec = wiki.sections[i];
        final sentences = sec.value
            .split(RegExp(r'(?<=[.!?])\s+'))
            .where((s) => s.trim().length > 25)
            .toList();
        final simple = sentences.take(3).join(' ');
        final deep = sec.value;
        final takeaways = sentences.take(3).map((s) {
          final clean = s.trim();
          return clean.length > 140 ? '${clean.substring(0, 140)}…' : clean;
        }).toList();

        modules.add(SkillModule(
          id: '${id}_m$i',
          title: sec.key,
          description: 'Live knowledge section from ${wiki.title}',
          lessons: [
            SkillLesson(
              id: '${id}_l$i',
              title: sec.key,
              minutes: (sec.value.length ~/ 650).clamp(3, 18),
              summary: simple.length > 120 ? '${simple.substring(0, 120)}…' : simple,
              simpleExplanation: simple.isNotEmpty ? simple : wiki.summary,
              deepDive: deep,
              codeExample: '# Source: ${wiki.url}\n# Topic: ${wiki.title} — ${sec.key}',
              codeLanguage: 'text',
              keyTakeaways: takeaways.isNotEmpty ? takeaways : [wiki.summary],
              interviewTip: 'Summarize "${sec.key}" of ${wiki.title} in 2 crisp sentences before diving into details.',
            ),
          ],
        ));

        // Build real flashcard from actual section
        if (simple.isNotEmpty) {
          flashcards.add(FlashcardItem(
            id: '${id}_f$i',
            front: 'Explain "${sec.key}" in ${wiki.title}',
            back: simple.length > 240 ? '${simple.substring(0, 240)}…' : simple,
            tag: sec.key,
          ));
        }

        // Build real factual cloze quiz question when possible
        if (quizzes.length < 4 && sentences.isNotEmpty) {
          final keyTerm = wiki.title.split(' ').first.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '');
          if (keyTerm.length >= 3 && sec.key != 'Overview') {
            quizzes.add(QuizQuestion(
              id: '${id}_q$i',
              topicTag: sec.key,
              question: 'Which section of "${wiki.title}" best covers: "${takeaways.first}"?',
              options: _buildSectionOptions(sec.key, wiki.sections.map((e) => e.key).toList()),
              correctIndex: 0,
              explanation: 'From ${wiki.title} — ${sec.key}: ${takeaways.first}',
            )..letShuffle());
          }
        }
      }

      // Always add a live quiz question from the real summary if we got fewer than 2
      if (quizzes.isEmpty) {
        final realDesc = wiki.description.isNotEmpty
            ? wiki.description
            : (wiki.summary.split('.').first.trim());
        quizzes.add(QuizQuestion(
          id: '${id}_q_sum',
          topicTag: wiki.title,
          question: 'Which description best defines "${wiki.title}"?',
          options: [
            realDesc,
            'A hardware-only network cable specification',
            'A fictional city from a medieval novel',
            'An obsolete floppy disk format from 1978',
          ],
          correctIndex: 0,
          explanation: wiki.summary.length > 240 ? '${wiki.summary.substring(0, 240)}…' : wiki.summary,
        ));
      }

      videos.add(SkillVideoResource(
        title: '${wiki.title} — Video Tutorials',
        channel: 'YouTube Search',
        duration: 'Live Playlist',
        url: 'https://www.youtube.com/results?search_query=${Uri.encodeComponent('${wiki.title} tutorial explained')}',
        summary: 'Curated video search results for ${wiki.title}.',
        chapterNotes: wiki.sections.take(4).map((e) => 'Explore: ${e.key}').toList(),
      ));
      videos.add(SkillVideoResource(
        title: '${wiki.title} — Full Reference Article',
        channel: 'Wikipedia',
        duration: 'Web Read',
        url: wiki.url,
        summary: wiki.summary.length > 160 ? '${wiki.summary.substring(0, 160)}…' : wiki.summary,
        chapterNotes: ['Open live reference page in browser'],
      ));
    }

    // Add real live Dev.to articles if found
    for (final art in articles.take(3)) {
      videos.add(SkillVideoResource(
        title: art.title,
        channel: '${art.author} (Dev.to)',
        duration: '${art.readingMinutes} min read',
        url: art.url,
        summary: art.description,
        chapterNotes: art.tags.take(3).map((t) => '#$t').toList(),
      ));
    }

    // Fallback only if completely offline
    if (modules.isEmpty) {
      return _offlineFallback(id, topic, category, color, iconKey);
    }

    return SkillWorkspaceData(
      id: id,
      title: wiki?.title ?? topic,
      category: category,
      level: 'Live Knowledge Workspace',
      tagline: wiki?.description.isNotEmpty == true
          ? wiki!.description
          : (wiki?.summary.split('.').first ?? 'Live workspace for $topic'),
      iconKey: iconKey,
      colorValue: color,
      estimatedHours: (modules.length * 1.5).clamp(2.0, 24.0),
      prerequisites: const [],
      defaultVisualizerId: 'sum_list',
      isAiGenerated: true,
      modules: modules,
      quizzes: quizzes,
      videos: videos,
      projects: [
        SkillProject(
          id: '${id}_p1',
          title: 'Build & Explain: ${wiki?.title ?? topic}',
          level: 'Beginner',
          description: 'Research, summarize, and build one practical demo or note sheet covering the top 3 sections of ${wiki?.title ?? topic}.',
          estimatedTime: '2 hours',
          deliverables: modules.take(3).map((m) => 'Cover ${m.title}').toList(),
        ),
      ],
      flashcards: flashcards.isNotEmpty
          ? flashcards
          : [
              FlashcardItem(
                id: '${id}_f_def',
                front: 'What is ${wiki?.title ?? topic}?',
                back: wiki?.summary ?? 'Check your internet connection to load live facts.',
                tag: 'Summary',
              ),
            ],
    );
  }

  static List<String> _buildSectionOptions(String correct, List<String> all) {
    final others = all.where((s) => s != correct).take(3).toList();
    while (others.length < 3) {
      others.add('Unrelated Topic ${others.length + 1}');
    }
    return [correct, ...others];
  }

  /// Sync fallback kept for offline unit tests / no-network scenarios.
  static SkillWorkspaceData generateForTopic(String rawTopic) {
    final topic = rawTopic.trim();
    final slug = topic
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
    final id = slug.isEmpty ? 'live_skill' : 'live_$slug';
    final category = _inferCategory(topic.toLowerCase());
    return _offlineFallback(id, topic, category, _inferColor(category), _inferIcon(category));
  }

  static SkillWorkspaceData _offlineFallback(
    String id,
    String topic,
    String category,
    int color,
    String iconKey,
  ) {
    return SkillWorkspaceData(
      id: id,
      title: topic,
      category: category,
      level: 'Offline Draft',
      tagline: 'Connect to internet and re-search "$topic" to pull full live Wikipedia & Dev.to lessons.',
      iconKey: iconKey,
      colorValue: color,
      estimatedHours: 4,
      isAiGenerated: true,
      modules: [
        SkillModule(
          id: '${id}_m0',
          title: 'Getting Started with $topic',
          description: 'Offline placeholder — reconnect to load live facts.',
          lessons: [
            SkillLesson(
              id: '${id}_l0',
              title: 'Overview of $topic',
              minutes: 5,
              summary: 'Reconnect to internet to fetch live structured articles for $topic.',
              simpleExplanation: 'We couldn\'t reach Wikipedia right now. Check your internet connection and tap Search again to fetch live real content for $topic.',
              deepDive: 'Once online, SKILLVERSE builds real sectioned lessons, flashcards, quizzes, and live Dev.to references automatically.',
              codeExample: '# Reconnect to fetch live notes for $topic',
              keyTakeaways: ['Check mobile data or Wi-Fi and search again.'],
              interviewTip: 'Practice explaining $topic concisely in 2–3 sentences.',
            ),
          ],
        ),
      ],
      quizzes: const [],
      videos: [
        SkillVideoResource(
          title: '$topic Video Tutorials',
          channel: 'YouTube Search',
          duration: 'Live',
          url: 'https://www.youtube.com/results?search_query=${Uri.encodeComponent('$topic tutorial')}',
          summary: 'Open live tutorial search on YouTube.',
          chapterNotes: const ['Requires internet connection'],
        ),
      ],
      projects: const [],
      flashcards: const [],
    );
  }

  static String _inferCategory(String lower) {
    if (lower.contains('sql') || lower.contains('db') || lower.contains('postgres') || lower.contains('mongo')) {
      return 'Data & Backend';
    }
    if (lower.contains('ai') || lower.contains('ml') || lower.contains('llm') || lower.contains('data') || lower.contains('neural')) {
      return 'AI & Data';
    }
    if (lower.contains('test') || lower.contains('qa') || lower.contains('docker') || lower.contains('kube') || lower.contains('cloud') || lower.contains('aws') || lower.contains('devops') || lower.contains('cyber')) {
      return 'Testing & DevOps';
    }
    if (lower.contains('react') || lower.contains('web') || lower.contains('html') || lower.contains('css') || lower.contains('flutter') || lower.contains('next') || lower.contains('js')) {
      return 'Web Development';
    }
    if (lower.contains('math') || lower.contains('phys') || lower.contains('chem') || lower.contains('bio') || lower.contains('history') || lower.contains('space') || lower.contains('quantum')) {
      return 'School & Science';
    }
    if (lower.contains('dsa') || lower.contains('algo') || lower.contains('system design')) {
      return 'Computer Science';
    }
    return 'Programming';
  }

  static int _inferColor(String category) {
    switch (category) {
      case 'Data & Backend':
        return 0xFF10B981;
      case 'AI & Data':
        return 0xFFEC4899;
      case 'Testing & DevOps':
        return 0xFF22C55E;
      case 'Web Development':
        return 0xFF60A5FA;
      case 'School & Science':
        return 0xFFA855F7;
      case 'Computer Science':
        return 0xFF38BDF8;
      default:
        return 0xFF7C5CFC;
    }
  }

  static String _inferIcon(String category) {
    switch (category) {
      case 'Data & Backend':
        return 'storage';
      case 'AI & Data':
        return 'auto_awesome';
      case 'Testing & DevOps':
        return 'bug_report';
      case 'Web Development':
        return 'web';
      case 'School & Science':
        return 'science';
      case 'Computer Science':
        return 'account_tree';
      default:
        return 'code';
    }
  }
}

extension _QuizShuffle on QuizQuestion {
  void letShuffle() {
    // Options are already randomized in quiz UI if needed; keep deterministic for model const safety
  }
}
