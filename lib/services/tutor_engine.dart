import 'dart:convert';
import 'package:http/http.dart' as http;

import 'live_knowledge_service.dart';

class TutorReply {
  final String text;
  final String sourceLabel;
  final List<MapEntry<String, String>> referenceLinks;

  const TutorReply({
    required this.text,
    required this.sourceLabel,
    this.referenceLinks = const [],
  });
}

/// Real Dynamic AI Personal Tutor — NO API KEY REQUIRED!
/// Priority order:
/// 1. User's optional BYOK key (if explicitly added in Settings)
/// 2. Live free Pollinations LLM (detects rate limits silently)
/// 3. Live multi-source web knowledge synthesis (Wikipedia + Stack Overflow + DuckDuckGo + Dictionary)
/// Never nags the user to enter an API key!
class TutorEngine {
  static DateTime? _lastPollinationsCall;

  static Future<TutorReply> reply({
    required String prompt,
    required String mode,
    required String skillTitle,
    required List<String> weakTopics,
    required int xp,
    required int streakDays,
    List<Map<String, String>> recentHistory = const [],
    String apiProvider = 'gemini',
    String apiKey = '',
  }) async {
    final trimmedKey = apiKey.trim();

    // 1. Optional BYOK (if user explicitly added one in Settings)
    if (trimmedKey.isNotEmpty) {
      final live = await _callByokApi(
        prompt: prompt,
        mode: mode,
        skillTitle: skillTitle,
        weakTopics: weakTopics,
        provider: apiProvider,
        apiKey: trimmedKey,
      );
      if (live != null && live.trim().isNotEmpty) {
        return TutorReply(
          text: live.trim(),
          sourceLabel: 'Live ${apiProvider.toUpperCase()}',
        );
      }
    }

    // 2. Live free AI via Pollinations (respect cooldown silently)
    final now = DateTime.now();
    final canTryPollinations = _lastPollinationsCall == null ||
        now.difference(_lastPollinationsCall!).inSeconds >= 46;
    if (canTryPollinations) {
      final poll = await _callPollinations(
        prompt: prompt,
        mode: mode,
        skillTitle: skillTitle,
        weakTopics: weakTopics,
        history: recentHistory,
      );
      if (poll != null && poll.trim().isNotEmpty) {
        _lastPollinationsCall = now;
        return TutorReply(
          text: poll.trim(),
          sourceLabel: 'Live AI Tutor',
        );
      }
    }

    // 3. Instant Live Web Research Synthesis (Wikipedia + StackOverflow + DuckDuckGo + Dictionary)
    return _synthesizeLiveKnowledge(
      prompt: prompt,
      mode: mode,
      skillTitle: skillTitle,
      weakTopics: weakTopics,
    );
  }

  static Future<String?> _callPollinations({
    required String prompt,
    required String mode,
    required String skillTitle,
    required List<String> weakTopics,
    required List<Map<String, String>> history,
  }) async {
    try {
      final sysPrompt =
          'You are SKILLVERSE AI Personal Tutor. Give a genuinely helpful, clear, direct, and accurate answer. '
          'Mode: $mode. Active topic context: $skillTitle. '
          'Weak areas: ${weakTopics.isEmpty ? "none" : weakTopics.join(", ")}. '
          'Use short clean paragraphs, examples or code where helpful, and end with 1 quick follow-up question.';

      final messages = <Map<String, String>>[
        {'role': 'system', 'content': sysPrompt},
        ...history.take(6),
        {'role': 'user', 'content': prompt},
      ];

      final res = await http
          .post(
            Uri.parse('https://text.pollinations.ai/'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'messages': messages}),
          )
          .timeout(const Duration(seconds: 16));

      if (res.statusCode == 200) {
        final body = res.body.trim();
        // Silently detect free rate-limit message so user NEVER sees an API key nag
        final lower = body.toLowerCase();
        if (body.isEmpty ||
            lower.contains('free limit reached') ||
            lower.contains('api key') ||
            lower.contains('pollinations.ai')) {
          return null;
        }
        return body;
      }
    } catch (_) {
      return null;
    }
    return null;
  }

  static Future<TutorReply> _synthesizeLiveKnowledge({
    required String prompt,
    required String mode,
    required String skillTitle,
    required List<String> weakTopics,
  }) async {
    final cleanedQuery = _extractCoreQuery(prompt);

    if (mode == 'Weak Areas' && weakTopics.isNotEmpty) {
      final focusTopic = weakTopics.first;
      final wiki = await LiveKnowledgeService.fetchWikiArticle(focusTopic);
      final buf = StringBuffer();
      buf.writeln('Adaptive Focus: $focusTopic');
      buf.writeln();
      if (wiki != null) {
        buf.writeln(wiki.summary);
        buf.writeln();
      }
      buf.writeln('Your flagged topics: ${weakTopics.join(", ")}');
      buf.writeln('• Read the summary above in your own words.');
      buf.writeln('• Take a fresh Live Quiz on the Learn tab to clear these gaps.');
      return TutorReply(
        text: buf.toString().trim(),
        sourceLabel: wiki != null ? 'Live Knowledge · Wikipedia' : 'Adaptive Coach',
        referenceLinks: wiki != null ? [MapEntry('Read full guide: ${wiki.title}', wiki.url)] : [],
      );
    }

    // Fetch live sources in parallel!
    final results = await Future.wait([
      LiveKnowledgeService.fetchWikiArticle(cleanedQuery),
      LiveKnowledgeService.fetchDuckDuckGoAnswer(cleanedQuery),
      LiveKnowledgeService.searchStackOverflow(cleanedQuery, limit: 3),
      LiveKnowledgeService.fetchDefinition(cleanedQuery),
    ]);

    final wiki = results[0] as LiveWikiArticle?;
    final ddg = results[1] as String?;
    final soHits = results[2] as List<LiveQaHit>;
    final def = results[3] as String?;

    final buf = StringBuffer();
    final links = <MapEntry<String, String>>[];
    final sourcesUsed = <String>[];

    if (wiki != null) {
      sourcesUsed.add('Wikipedia');
      buf.writeln(wiki.title);
      if (wiki.description.isNotEmpty) {
        buf.writeln(wiki.description);
      }
      buf.writeln();
      final summaryText = wiki.summary.length > 680
          ? '${wiki.summary.substring(0, 680)}…'
          : wiki.summary;
      buf.writeln(summaryText);
      links.add(MapEntry('Wikipedia: ${wiki.title}', wiki.url));

      if (wiki.sections.length > 1) {
        buf.writeln();
        buf.writeln('Key topics inside ${wiki.title}:');
        for (final s in wiki.sections.take(4)) {
          final firstSent = s.value.split(RegExp(r'(?<=[.!?])\s+')).first.trim();
          final preview = firstSent.length > 130 ? '${firstSent.substring(0, 130)}…' : firstSent;
          buf.writeln('• ${s.key}: $preview');
        }
      }
    } else if (ddg != null && ddg.isNotEmpty) {
      sourcesUsed.add('DuckDuckGo');
      buf.writeln(ddg);
    }

    if (def != null && def.isNotEmpty && wiki == null) {
      sourcesUsed.add('Dictionary');
      if (buf.isNotEmpty) buf.writeln();
      buf.writeln(def);
    }

    if (soHits.isNotEmpty && _looksTechnical(prompt, skillTitle)) {
      sourcesUsed.add('Stack Overflow');
      buf.writeln();
      buf.writeln('Top real Q&A threads:');
      for (final qa in soHits.take(3)) {
        buf.writeln('• ${qa.title} (${qa.score} votes, ${qa.answerCount} answers)');
        if (qa.link.isNotEmpty) {
          links.add(MapEntry('Q&A: ${qa.title}', qa.link));
        }
      }
    }

    if (buf.isEmpty) {
      // Retry broader search query with skill context
      final fallbackWiki = await LiveKnowledgeService.fetchWikiArticle('$skillTitle $cleanedQuery');
      if (fallbackWiki != null) {
        sourcesUsed.add('Wikipedia');
        buf.writeln(fallbackWiki.title);
        buf.writeln();
        buf.writeln(fallbackWiki.summary.length > 520
            ? '${fallbackWiki.summary.substring(0, 520)}…'
            : fallbackWiki.summary);
        links.add(MapEntry('Wikipedia: ${fallbackWiki.title}', fallbackWiki.url));
      } else {
        buf.writeln(
          'I searched live sources for "$cleanedQuery" but couldn\'t pull an exact article match right now. '
          'Try asking with a shorter topic name (for example: "Newton\'s third law", "Python decorators", "Binary search", or "Photosynthesis").',
        );
      }
    }

    buf.writeln();
    buf.writeln('Want to go deeper? Search "$cleanedQuery" in the Learn tab to build a full interactive workspace, or ask me a follow-up!');

    return TutorReply(
      text: buf.toString().trim(),
      sourceLabel: sourcesUsed.isEmpty ? 'Live Search' : 'Live · ${sourcesUsed.join(" + ")}',
      referenceLinks: links,
    );
  }

  static String _extractCoreQuery(String raw) {
    var q = raw.trim();
    final prefixes = [
      RegExp(r'^(explain|tell me about|what is|what are|how does|how to|define|teach me|help me understand|give me|walk me through|describe)\s+',
          caseSensitive: false),
      RegExp(r'^(the|a|an)\s+', caseSensitive: false),
    ];
    for (final rx in prefixes) {
      q = q.replaceFirst(rx, '');
    }
    q = q
        .replaceAll(RegExp(r'\b(simply|in simple english|with example|with examples|step by step|please|bro|like i am a beginner|like i am 5)\b',
            caseSensitive: false), '')
        .replaceAll(RegExp(r'[?!.]+$'), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    return q.isEmpty ? raw.trim() : q;
  }

  static bool _looksTechnical(String prompt, String skillTitle) {
    final combo = '${prompt.toLowerCase()} ${skillTitle.toLowerCase()}';
    return RegExp(
      r'python|java|javascript|react|flutter|dart|sql|code|error|bug|loop|api|git|docker|algo|dsa|binary|list|dict|class|function|async|css|html|node|c\+\+|rust|linux|playwright|testing|ml|ai|llm|rag',
    ).hasMatch(combo);
  }

  static Future<String?> _callByokApi({
    required String prompt,
    required String mode,
    required String skillTitle,
    required List<String> weakTopics,
    required String provider,
    required String apiKey,
  }) async {
    final sysPrompt =
        'You are SKILLVERSE AI Personal Tutor. Teach clearly and practically. '
        'Current skill: $skillTitle. Mode: $mode. Weak topics: ${weakTopics.join(", ")}.';
    try {
      if (provider == 'gemini') {
        final uri = Uri.parse(
          'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=$apiKey',
        );
        final res = await http
            .post(
              uri,
              headers: {'Content-Type': 'application/json'},
              body: jsonEncode({
                'contents': [
                  {
                    'parts': [
                      {'text': '$sysPrompt\n\nQuestion: $prompt'}
                    ]
                  }
                ]
              }),
            )
            .timeout(const Duration(seconds: 20));
        if (res.statusCode == 200) {
          final data = jsonDecode(res.body) as Map<String, dynamic>;
          final candidates = data['candidates'] as List?;
          if (candidates != null && candidates.isNotEmpty) {
            final parts = (candidates.first['content']?['parts'] as List?);
            if (parts != null && parts.isNotEmpty) {
              return parts.first['text'] as String?;
            }
          }
        }
      } else {
        final res = await http
            .post(
              Uri.parse('https://api.openai.com/v1/chat/completions'),
              headers: {
                'Content-Type': 'application/json',
                'Authorization': 'Bearer $apiKey',
              },
              body: jsonEncode({
                'model': 'gpt-4o-mini',
                'messages': [
                  {'role': 'system', 'content': sysPrompt},
                  {'role': 'user', 'content': prompt},
                ],
              }),
            )
            .timeout(const Duration(seconds: 20));
        if (res.statusCode == 200) {
          final data = jsonDecode(res.body) as Map<String, dynamic>;
          final choices = data['choices'] as List?;
          if (choices != null && choices.isNotEmpty) {
            return choices.first['message']?['content'] as String?;
          }
        }
      }
    } catch (_) {
      return null;
    }
    return null;
  }
}
