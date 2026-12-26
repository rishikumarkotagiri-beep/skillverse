import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;

import '../models/skill_models.dart';

class LiveArticle {
  final int id;
  final String title;
  final String description;
  final String author;
  final int readingMinutes;
  final String url;
  final List<String> tags;
  final String? coverImage;

  const LiveArticle({
    required this.id,
    required this.title,
    required this.description,
    required this.author,
    required this.readingMinutes,
    required this.url,
    required this.tags,
    this.coverImage,
  });
}

class LiveSearchHit {
  final String title;
  final String snippet;
  const LiveSearchHit({required this.title, required this.snippet});
}

class LiveQaHit {
  final String title;
  final String link;
  final int score;
  final int answerCount;
  final bool isAnswered;
  const LiveQaHit({
    required this.title,
    required this.link,
    required this.score,
    required this.answerCount,
    required this.isAnswered,
  });
}

class LiveWikiArticle {
  final String title;
  final String description;
  final String summary;
  final String url;
  final String? thumbnailUrl;
  final List<MapEntry<String, String>> sections;

  const LiveWikiArticle({
    required this.title,
    required this.description,
    required this.summary,
    required this.url,
    this.thumbnailUrl,
    required this.sections,
  });
}

/// Real, zero-API-key live knowledge & content service backed by:
/// - Wikipedia Search + REST Summary + Full Extracts
/// - Dev.to Public Articles API
/// - Stack Exchange (Stack Overflow) Public API
/// - Open Trivia DB Live Quiz API
/// - DuckDuckGo Instant Answer API
/// - Free Dictionary API
class LiveKnowledgeService {
  static Map<String, String> get _headers => kIsWeb
      ? const {'Accept': 'application/json'}
      : const {
          'User-Agent': 'SkillverseApp/6.0 (https://github.com/rishikumarkotagiri-beep/skillverse)',
          'Accept': 'application/json',
        };

  static Future<List<LiveSearchHit>> searchTopics(String query, {int limit = 8}) async {
    final q = query.trim();
    if (q.isEmpty) return [];
    try {
      final uri = Uri.https('en.wikipedia.org', '/w/api.php', {
        'action': 'query',
        'list': 'search',
        'srsearch': q,
        'srlimit': '$limit',
        'format': 'json',
        'utf8': '1',
        'origin': '*',
      });
      final res = await http.get(uri, headers: _headers).timeout(const Duration(seconds: 8));
      if (res.statusCode != 200) return [];
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      final list = (data['query']?['search'] as List?) ?? [];
      return list.map((e) {
        final m = e as Map<String, dynamic>;
        return LiveSearchHit(
          title: (m['title'] as String?) ?? '',
          snippet: _stripHtml((m['snippet'] as String?) ?? ''),
        );
      }).where((h) => h.title.isNotEmpty).toList();
    } catch (_) {
      return [];
    }
  }

  static Future<LiveWikiArticle?> fetchWikiArticle(String queryOrTitle) async {
    final q = queryOrTitle.trim();
    if (q.isEmpty) return null;
    try {
      // 1) Resolve best title via search
      final hits = await searchTopics(q, limit: 3);
      final bestTitle = hits.isNotEmpty ? hits.first.title : q;

      // 2) Fetch REST summary + thumbnail
      final summaryUri = Uri.parse(
        'https://en.wikipedia.org/api/rest_v1/page/summary/${Uri.encodeComponent(bestTitle.replaceAll(' ', '_'))}',
      );
      final extractUri = Uri.https('en.wikipedia.org', '/w/api.php', {
        'action': 'query',
        'prop': 'extracts',
        'explaintext': '1',
        'titles': bestTitle,
        'redirects': '1',
        'format': 'json',
        'utf8': '1',
        'origin': '*',
      });

      final responses = await Future.wait([
        http.get(summaryUri, headers: _headers).timeout(const Duration(seconds: 8)),
        http.get(extractUri, headers: _headers).timeout(const Duration(seconds: 10)),
      ]);

      String title = bestTitle;
      String description = '';
      String summary = '';
      String url = 'https://en.wikipedia.org/wiki/${Uri.encodeComponent(bestTitle.replaceAll(' ', '_'))}';
      String? thumb;

      if (responses[0].statusCode == 200) {
        final s = jsonDecode(responses[0].body) as Map<String, dynamic>;
        title = (s['title'] as String?) ?? bestTitle;
        description = (s['description'] as String?) ?? '';
        summary = (s['extract'] as String?) ?? '';
        final contentUrls = s['content_urls'] as Map<String, dynamic>?;
        url = (contentUrls?['desktop']?['page'] as String?) ?? url;
        thumb = (s['thumbnail']?['source'] as String?);
      }

      var fullText = '';
      if (responses[1].statusCode == 200) {
        final ex = jsonDecode(responses[1].body) as Map<String, dynamic>;
        final pages = (ex['query']?['pages'] as Map<String, dynamic>?) ?? {};
        for (final entry in pages.values) {
          if (entry is Map<String, dynamic>) {
            fullText = (entry['extract'] as String?) ?? '';
            if (summary.isEmpty && fullText.isNotEmpty) {
              summary = fullText.split('\n\n').first.trim();
            }
            break;
          }
        }
      }

      if (summary.isEmpty && fullText.isEmpty) return null;
      final sections = _parseWikiSections(fullText, fallbackSummary: summary);
      return LiveWikiArticle(
        title: title,
        description: description,
        summary: summary,
        url: url,
        thumbnailUrl: thumb,
        sections: sections,
      );
    } catch (_) {
      return null;
    }
  }

  static List<MapEntry<String, String>> _parseWikiSections(
    String fullText, {
    required String fallbackSummary,
  }) {
    final skip = {
      'see also',
      'references',
      'external links',
      'further reading',
      'notes',
      'bibliography',
      'sources',
      'citations',
      'gallery',
    };
    final result = <MapEntry<String, String>>[];
    final lines = fullText.split('\n');
    String currentTitle = 'Overview';
    final buf = StringBuffer();

    void flush() {
      final text = buf.toString().trim();
      buf.clear();
      if (text.length >= 120 && !skip.contains(currentTitle.toLowerCase())) {
        result.add(MapEntry(currentTitle, text.length > 2600 ? '${text.substring(0, 2600)}…' : text));
      }
    }

    for (final line in lines) {
      final m = RegExp(r'^==\s*([^=]+?)\s*==$').firstMatch(line.trim());
      if (m != null) {
        flush();
        currentTitle = m.group(1)!.trim();
      } else if (line.trim().startsWith('===') && line.trim().endsWith('===')) {
        final sub = line.trim().replaceAll('=', '').trim();
        if (sub.isNotEmpty) buf.writeln('\n• $sub');
      } else if (line.trim().isNotEmpty) {
        buf.writeln(line.trim());
      }
    }
    flush();

    if (result.isEmpty && fallbackSummary.isNotEmpty) {
      result.add(MapEntry('Overview', fallbackSummary));
    }
    return result.take(8).toList();
  }

  static Future<List<LiveArticle>> fetchDevArticles({
    String tag = 'programming',
    int perPage = 10,
  }) async {
    try {
      final cleanTag = tag.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
      final params = <String, String>{
        'per_page': '$perPage',
        'top': '30',
      };
      if (cleanTag.isNotEmpty && cleanTag != 'all') {
        params['tag'] = cleanTag;
      }
      final uri = Uri.https('dev.to', '/api/articles', params);
      final res = await http.get(uri, headers: _headers).timeout(const Duration(seconds: 8));
      if (res.statusCode != 200) return [];
      final list = jsonDecode(res.body) as List;
      return list.map((raw) {
        final m = raw as Map<String, dynamic>;
        final user = m['user'] as Map<String, dynamic>?;
        final tagsRaw = m['tag_list'];
        final tags = tagsRaw is List
            ? tagsRaw.map((t) => t.toString()).toList()
            : (tagsRaw is String ? tagsRaw.split(',').map((t) => t.trim()).toList() : <String>[]);
        return LiveArticle(
          id: (m['id'] as num).toInt(),
          title: (m['title'] as String?) ?? 'Untitled',
          description: (m['description'] as String?) ?? '',
          author: (user?['name'] as String?) ?? 'Developer',
          readingMinutes: (m['reading_time_minutes'] as num?)?.toInt() ?? 5,
          url: (m['url'] as String?) ?? 'https://dev.to',
          tags: tags,
          coverImage: m['cover_image'] as String?,
        );
      }).toList();
    } catch (_) {
      return [];
    }
  }

  static Future<String?> fetchDevArticleBody(int articleId) async {
    try {
      final uri = Uri.https('dev.to', '/api/articles/$articleId');
      final res = await http.get(uri, headers: _headers).timeout(const Duration(seconds: 10));
      if (res.statusCode != 200) return null;
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      return (data['body_markdown'] as String?) ?? (data['description'] as String?);
    } catch (_) {
      return null;
    }
  }

  static Future<List<LiveQaHit>> searchStackOverflow(String query, {int limit = 4}) async {
    final q = query.trim();
    if (q.isEmpty) return [];
    try {
      final uri = Uri.https('api.stackexchange.com', '/2.3/search/advanced', {
        'order': 'desc',
        'sort': 'relevance',
        'q': q,
        'site': 'stackoverflow',
        'pagesize': '$limit',
      });
      final res = await http.get(uri, headers: _headers).timeout(const Duration(seconds: 8));
      if (res.statusCode != 200) return [];
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      final items = (data['items'] as List?) ?? [];
      return items.map((e) {
        final m = e as Map<String, dynamic>;
        return LiveQaHit(
          title: _decodeHtml((m['title'] as String?) ?? ''),
          link: (m['link'] as String?) ?? '',
          score: (m['score'] as num?)?.toInt() ?? 0,
          answerCount: (m['answer_count'] as num?)?.toInt() ?? 0,
          isAnswered: (m['is_answered'] as bool?) ?? false,
        );
      }).toList();
    } catch (_) {
      return [];
    }
  }

  static Future<String?> fetchDuckDuckGoAnswer(String query) async {
    final q = query.trim();
    if (q.isEmpty) return null;
    try {
      final uri = Uri.https('api.duckduckgo.com', '/', {
        'q': q,
        'format': 'json',
        'no_html': '1',
        'skip_disambig': '1',
      });
      final res = await http.get(uri, headers: _headers).timeout(const Duration(seconds: 6));
      if (res.statusCode != 200) return null;
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      final abstract = (data['AbstractText'] as String?)?.trim() ?? '';
      if (abstract.isNotEmpty) return abstract;
      final answer = (data['Answer'] as String?)?.trim() ?? '';
      if (answer.isNotEmpty) return answer;
      final def = (data['Definition'] as String?)?.trim() ?? '';
      if (def.isNotEmpty) return def;
      return null;
    } catch (_) {
      return null;
    }
  }

  static Future<String?> fetchDefinition(String word) async {
    final w = word.trim().toLowerCase();
    if (w.isEmpty || w.contains(' ')) return null;
    try {
      final uri = Uri.parse('https://api.dictionaryapi.dev/api/v2/entries/en/${Uri.encodeComponent(w)}');
      final res = await http.get(uri, headers: _headers).timeout(const Duration(seconds: 6));
      if (res.statusCode != 200) return null;
      final list = jsonDecode(res.body) as List;
      if (list.isEmpty) return null;
      final first = list.first as Map<String, dynamic>;
      final meanings = (first['meanings'] as List?) ?? [];
      if (meanings.isEmpty) return null;
      final m = meanings.first as Map<String, dynamic>;
      final defs = (m['definitions'] as List?) ?? [];
      if (defs.isEmpty) return null;
      final d = defs.first as Map<String, dynamic>;
      final part = m['partOfSpeech'] ?? '';
      final defText = d['definition'] ?? '';
      final ex = d['example'];
      return '**$word** (*$part*): $defText${ex != null ? '\n*Example:* "$ex"' : ''}';
    } catch (_) {
      return null;
    }
  }

  /// Fetches live randomized MCQs from Open Trivia DB.
  /// Category IDs: 18=Computer Science, 17=Science & Nature, 19=Math, 23=History, 9=General Knowledge
  static Future<List<QuizQuestion>> fetchLiveTrivia({
    int category = 18,
    int amount = 6,
    String? difficulty,
  }) async {
    try {
      final params = <String, String>{
        'amount': '$amount',
        'category': '$category',
        'type': 'multiple',
      };
      if (difficulty != null && difficulty.isNotEmpty && difficulty != 'All') {
        params['difficulty'] = difficulty.toLowerCase();
      }
      final uri = Uri.https('opentdb.com', '/api.php', params);
      final res = await http.get(uri, headers: _headers).timeout(const Duration(seconds: 8));
      if (res.statusCode != 200) return [];
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      final results = (data['results'] as List?) ?? [];
      final out = <QuizQuestion>[];
      for (var i = 0; i < results.length; i++) {
        final r = results[i] as Map<String, dynamic>;
        final q = _decodeHtml((r['question'] as String?) ?? '');
        final correct = _decodeHtml((r['correct_answer'] as String?) ?? '');
        final incorrect = ((r['incorrect_answers'] as List?) ?? [])
            .map((e) => _decodeHtml(e.toString()))
            .toList();
        final options = [...incorrect, correct]..shuffle();
        final correctIdx = options.indexOf(correct);
        final diffRaw = (r['difficulty'] as String?) ?? 'medium';
        final diff = diffRaw.isEmpty
            ? 'Medium'
            : '${diffRaw[0].toUpperCase()}${diffRaw.substring(1)}';
        out.add(QuizQuestion(
          id: 'live_${category}_${DateTime.now().millisecondsSinceEpoch}_$i',
          topicTag: _decodeHtml((r['category'] as String?) ?? 'Live Quiz'),
          question: q,
          options: options,
          correctIndex: correctIdx,
          explanation: 'Verified live quiz answer: "$correct".',
          difficulty: diff,
        ));
      }
      return out;
    } catch (_) {
      return [];
    }
  }

  static String _stripHtml(String s) =>
      _decodeHtml(s.replaceAll(RegExp(r'<[^>]*>'), ''));

  static String _decodeHtml(String input) {
    return input
        .replaceAll('&quot;', '"')
        .replaceAll('&#039;', "'")
        .replaceAll('&apos;', "'")
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&ndash;', '–')
        .replaceAll('&mdash;', '—')
        .replaceAll('&rsquo;', '’')
        .replaceAll('&lsquo;', '‘')
        .replaceAll('&ldquo;', '“')
        .replaceAll('&rdquo;', '”')
        .replaceAll('&eacute;', 'é')
        .replaceAll('&pi;', 'π');
  }
}
