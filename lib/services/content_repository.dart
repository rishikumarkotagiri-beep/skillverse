import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import '../data/leetcode_bank.dart';
import '../models/syllabus_models.dart';

/// Fast cached asset repository loading:
/// - 310 test-verified coding problems (`assets/data/leetcode_300.json`)
/// - 604 deep multi-topic syllabus lessons (`assets/data/syllabus_deep.json`)
class ContentRepository {
  static bool _loaded = false;
  static Map<String, List<SyllabusTopic>> _deepTopicsByChapter = {};

  static bool get isLoaded => _loaded;
  static int get totalDeepTopics =>
      _deepTopicsByChapter.values.fold(0, (s, list) => s + list.length);

  static Future<void> loadAll() async {
    if (_loaded) return;
    try {
      final results = await Future.wait([
        rootBundle.loadString('assets/data/leetcode_300.json'),
        rootBundle.loadString('assets/data/syllabus_deep.json'),
      ]);

      // 1. Parse 310 coding problems
      final rawProblems = jsonDecode(results[0]) as List;
      final loaded = rawProblems.map((e) {
        final m = e as Map<String, dynamic>;
        final starter = (m['starterCode'] as Map<String, dynamic>)
            .map((k, v) => MapEntry(k, v.toString()));
        final sol = (m['solutionCode'] as Map<String, dynamic>)
            .map((k, v) => MapEntry(k, v.toString()));
        return LeetCodeProblem(
          number: (m['number'] as num).toInt(),
          id: m['id'] as String,
          title: m['title'] as String,
          difficulty: m['difficulty'] as String,
          topics: (m['topics'] as List).cast<String>(),
          companies: (m['companies'] as List).cast<String>(),
          acceptanceRate: m['acceptanceRate'] as String,
          description: m['description'] as String,
          examples: (m['examples'] as List).cast<String>(),
          constraints: (m['constraints'] as List).cast<String>(),
          starterCode: starter,
          solutionCode: sol,
          pythonTestHarness: m['pythonTestHarness'] as String?,
          jsTestHarness: m['jsTestHarness'] as String?,
          hints: (m['hints'] as List).cast<String>(),
          editorial: m['editorial'] as String,
          timeComplexity: m['timeComplexity'] as String,
          spaceComplexity: m['spaceComplexity'] as String,
          diagramKey: m['diagramKey'] as String?,
          xpReward: (m['xpReward'] as num?)?.toInt() ?? 50,
        );
      }).toList();
      if (loaded.length >= 300) {
        LeetCodeBank.replaceProblems(loaded);
      }

      // 2. Parse deep multi-topic syllabus entries
      final rawSyllabus = jsonDecode(results[1]) as Map<String, dynamic>;
      final parsed = <String, List<SyllabusTopic>>{};
      rawSyllabus.forEach((chapterId, listRaw) {
        parsed[chapterId] = (listRaw as List).map((e) {
          final m = e as Map<String, dynamic>;
          return SyllabusTopic(
            id: m['id'] as String,
            title: m['title'] as String,
            minutes: (m['minutes'] as num?)?.toInt() ?? 10,
            summary: m['summary'] as String,
            theoryParagraphs: (m['theoryParagraphs'] as List).cast<String>(),
            keyPoints: (m['keyPoints'] as List).cast<String>(),
            analogy: m['analogy'] as String?,
            commonMistake: m['commonMistake'] as String?,
            formulaBox: m['formulaBox'] as String?,
            workedExample: m['workedExample'] as String?,
            examTip: m['examTip'] as String?,
            diagramKey: m['diagramKey'] as String?,
            diagramCaption: m['diagramCaption'] as String?,
            wikiLookupTitle: m['wikiLookupTitle'] as String?,
          );
        }).toList();
      });
      _deepTopicsByChapter = parsed;
      _loaded = true;
    } catch (_) {
      // Leave graceful built-in defaults in place
    }
  }

  /// Returns expanded 4-topic list for a chapter, or falls back to its built-in topics.
  static List<SyllabusTopic> topicsFor(SyllabusChapter chapter) {
    final deep = _deepTopicsByChapter[chapter.id];
    if (deep != null && deep.isNotEmpty) return deep;
    return chapter.topics;
  }

  static int topicCountForSubject(SyllabusSubject subject) =>
      subject.chapters.fold(0, (sum, ch) => sum + topicsFor(ch).length);

  static int topicCountForClass(SyllabusClass cls) =>
      cls.subjects.fold(0, (sum, s) => sum + topicCountForSubject(s));
}
