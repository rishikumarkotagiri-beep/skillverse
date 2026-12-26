class SkillLesson {
  final String id;
  final String title;
  final int minutes;
  final String summary;
  final String simpleExplanation;
  final String deepDive;
  final String codeExample;
  final String codeLanguage;
  final List<String> keyTakeaways;
  final String interviewTip;

  const SkillLesson({
    required this.id,
    required this.title,
    required this.minutes,
    required this.summary,
    required this.simpleExplanation,
    required this.deepDive,
    required this.codeExample,
    this.codeLanguage = 'python',
    required this.keyTakeaways,
    required this.interviewTip,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'minutes': minutes,
        'summary': summary,
        'simpleExplanation': simpleExplanation,
        'deepDive': deepDive,
        'codeExample': codeExample,
        'codeLanguage': codeLanguage,
        'keyTakeaways': keyTakeaways,
        'interviewTip': interviewTip,
      };

  factory SkillLesson.fromJson(Map<String, dynamic> j) => SkillLesson(
        id: j['id'] as String,
        title: j['title'] as String,
        minutes: (j['minutes'] as num).toInt(),
        summary: j['summary'] as String,
        simpleExplanation: j['simpleExplanation'] as String,
        deepDive: j['deepDive'] as String,
        codeExample: j['codeExample'] as String,
        codeLanguage: (j['codeLanguage'] as String?) ?? 'python',
        keyTakeaways: (j['keyTakeaways'] as List).cast<String>(),
        interviewTip: j['interviewTip'] as String,
      );
}

class SkillModule {
  final String id;
  final String title;
  final String description;
  final List<SkillLesson> lessons;

  const SkillModule({
    required this.id,
    required this.title,
    required this.description,
    required this.lessons,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'lessons': lessons.map((e) => e.toJson()).toList(),
      };

  factory SkillModule.fromJson(Map<String, dynamic> j) => SkillModule(
        id: j['id'] as String,
        title: j['title'] as String,
        description: j['description'] as String,
        lessons: (j['lessons'] as List)
            .map((e) => SkillLesson.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class QuizQuestion {
  final String id;
  final String topicTag;
  final String question;
  final List<String> options;
  final int correctIndex;
  final String explanation;
  final String difficulty;

  const QuizQuestion({
    required this.id,
    required this.topicTag,
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
    this.difficulty = 'Easy',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'topicTag': topicTag,
        'question': question,
        'options': options,
        'correctIndex': correctIndex,
        'explanation': explanation,
        'difficulty': difficulty,
      };

  factory QuizQuestion.fromJson(Map<String, dynamic> j) => QuizQuestion(
        id: j['id'] as String,
        topicTag: j['topicTag'] as String,
        question: j['question'] as String,
        options: (j['options'] as List).cast<String>(),
        correctIndex: (j['correctIndex'] as num).toInt(),
        explanation: j['explanation'] as String,
        difficulty: (j['difficulty'] as String?) ?? 'Easy',
      );
}

class SkillVideoResource {
  final String title;
  final String channel;
  final String duration;
  final String url;
  final String summary;
  final List<String> chapterNotes;

  const SkillVideoResource({
    required this.title,
    required this.channel,
    required this.duration,
    required this.url,
    required this.summary,
    required this.chapterNotes,
  });

  Map<String, dynamic> toJson() => {
        'title': title,
        'channel': channel,
        'duration': duration,
        'url': url,
        'summary': summary,
        'chapterNotes': chapterNotes,
      };

  factory SkillVideoResource.fromJson(Map<String, dynamic> j) =>
      SkillVideoResource(
        title: j['title'] as String,
        channel: j['channel'] as String,
        duration: j['duration'] as String,
        url: j['url'] as String,
        summary: j['summary'] as String,
        chapterNotes: (j['chapterNotes'] as List).cast<String>(),
      );
}

class SkillProject {
  final String id;
  final String title;
  final String level; // Beginner, Intermediate, Advanced
  final String description;
  final String estimatedTime;
  final List<String> deliverables;

  const SkillProject({
    required this.id,
    required this.title,
    required this.level,
    required this.description,
    required this.estimatedTime,
    required this.deliverables,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'level': level,
        'description': description,
        'estimatedTime': estimatedTime,
        'deliverables': deliverables,
      };

  factory SkillProject.fromJson(Map<String, dynamic> j) => SkillProject(
        id: j['id'] as String,
        title: j['title'] as String,
        level: j['level'] as String,
        description: j['description'] as String,
        estimatedTime: j['estimatedTime'] as String,
        deliverables: (j['deliverables'] as List).cast<String>(),
      );
}

class FlashcardItem {
  final String id;
  final String front;
  final String back;
  final String tag;

  const FlashcardItem({
    required this.id,
    required this.front,
    required this.back,
    required this.tag,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'front': front,
        'back': back,
        'tag': tag,
      };

  factory FlashcardItem.fromJson(Map<String, dynamic> j) => FlashcardItem(
        id: j['id'] as String,
        front: j['front'] as String,
        back: j['back'] as String,
        tag: j['tag'] as String,
      );
}

class SkillWorkspaceData {
  final String id;
  final String title;
  final String category;
  final String level;
  final String tagline;
  final String iconKey;
  final int colorValue;
  final double estimatedHours;
  final List<String> prerequisites;
  final List<SkillModule> modules;
  final List<QuizQuestion> quizzes;
  final List<SkillVideoResource> videos;
  final List<SkillProject> projects;
  final List<FlashcardItem> flashcards;
  final String defaultVisualizerId;
  final bool isAiGenerated;

  const SkillWorkspaceData({
    required this.id,
    required this.title,
    required this.category,
    required this.level,
    required this.tagline,
    required this.iconKey,
    required this.colorValue,
    required this.estimatedHours,
    this.prerequisites = const [],
    required this.modules,
    required this.quizzes,
    required this.videos,
    required this.projects,
    required this.flashcards,
    this.defaultVisualizerId = 'sum_list',
    this.isAiGenerated = false,
  });

  int get totalLessons =>
      modules.fold(0, (sum, m) => sum + m.lessons.length);

  List<SkillLesson> get allLessons =>
      modules.expand((m) => m.lessons).toList();

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'category': category,
        'level': level,
        'tagline': tagline,
        'iconKey': iconKey,
        'colorValue': colorValue,
        'estimatedHours': estimatedHours,
        'prerequisites': prerequisites,
        'modules': modules.map((e) => e.toJson()).toList(),
        'quizzes': quizzes.map((e) => e.toJson()).toList(),
        'videos': videos.map((e) => e.toJson()).toList(),
        'projects': projects.map((e) => e.toJson()).toList(),
        'flashcards': flashcards.map((e) => e.toJson()).toList(),
        'defaultVisualizerId': defaultVisualizerId,
        'isAiGenerated': isAiGenerated,
      };

  factory SkillWorkspaceData.fromJson(Map<String, dynamic> j) =>
      SkillWorkspaceData(
        id: j['id'] as String,
        title: j['title'] as String,
        category: j['category'] as String,
        level: j['level'] as String,
        tagline: j['tagline'] as String,
        iconKey: j['iconKey'] as String,
        colorValue: (j['colorValue'] as num).toInt(),
        estimatedHours: (j['estimatedHours'] as num).toDouble(),
        prerequisites: ((j['prerequisites'] as List?) ?? []).cast<String>(),
        modules: (j['modules'] as List)
            .map((e) => SkillModule.fromJson(e as Map<String, dynamic>))
            .toList(),
        quizzes: (j['quizzes'] as List)
            .map((e) => QuizQuestion.fromJson(e as Map<String, dynamic>))
            .toList(),
        videos: (j['videos'] as List)
            .map((e) => SkillVideoResource.fromJson(e as Map<String, dynamic>))
            .toList(),
        projects: (j['projects'] as List)
            .map((e) => SkillProject.fromJson(e as Map<String, dynamic>))
            .toList(),
        flashcards: (j['flashcards'] as List)
            .map((e) => FlashcardItem.fromJson(e as Map<String, dynamic>))
            .toList(),
        defaultVisualizerId:
            (j['defaultVisualizerId'] as String?) ?? 'sum_list',
        isAiGenerated: (j['isAiGenerated'] as bool?) ?? false,
      );
}

class CodeTestCase {
  final String inputLabel;
  final String expectedOutput;
  final bool isHidden;

  const CodeTestCase({
    required this.inputLabel,
    required this.expectedOutput,
    this.isHidden = false,
  });
}

class CodingProblem {
  final String id;
  final String title;
  final String difficulty; // Easy, Medium, Hard
  final String topic;
  final String skillId;
  final int xpReward;
  final List<String> companies;
  final String description;
  final List<String> examples;
  final List<String> constraints;
  final Map<String, String> starterCode;
  final List<String> hints;
  final String optimalApproach;
  final String timeComplexity;
  final String spaceComplexity;
  final List<CodeTestCase> testCases;
  final List<String> solutionKeywords;
  final bool isDaily;

  const CodingProblem({
    required this.id,
    required this.title,
    required this.difficulty,
    required this.topic,
    required this.skillId,
    required this.xpReward,
    required this.companies,
    required this.description,
    required this.examples,
    required this.constraints,
    required this.starterCode,
    required this.hints,
    required this.optimalApproach,
    required this.timeComplexity,
    required this.spaceComplexity,
    required this.testCases,
    required this.solutionKeywords,
    this.isDaily = false,
  });
}

class TraceStep {
  final int lineNumber; // 1-indexed
  final Map<String, String> variables;
  final List<String> stackFrames;
  final List<String> outputLines;
  final String explanation;
  final String phaseTitle;
  final List<String>? arrayValues;
  final int? highlightIndexA;
  final int? highlightIndexB;
  final int? highlightMid;

  const TraceStep({
    required this.lineNumber,
    required this.variables,
    this.stackFrames = const ['<module>'],
    this.outputLines = const [],
    required this.explanation,
    required this.phaseTitle,
    this.arrayValues,
    this.highlightIndexA,
    this.highlightIndexB,
    this.highlightMid,
  });
}

class VisualizerPreset {
  final String id;
  final String title;
  final String subtitle;
  final String language;
  final String code;
  final List<TraceStep> steps;

  const VisualizerPreset({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.language,
    required this.code,
    required this.steps,
  });
}

class ChatMessage {
  final String id;
  final bool isUser;
  final String content;
  final DateTime timestamp;
  final String? modeTag;
  final String? skillContext;
  final List<MapEntry<String, String>> referenceLinks;

  const ChatMessage({
    required this.id,
    required this.isUser,
    required this.content,
    required this.timestamp,
    this.modeTag,
    this.skillContext,
    this.referenceLinks = const [],
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'isUser': isUser,
        'content': content,
        'timestamp': timestamp.toIso8601String(),
        'modeTag': modeTag,
        'skillContext': skillContext,
        'referenceLinks': referenceLinks
            .map((e) => {'label': e.key, 'url': e.value})
            .toList(),
      };

  factory ChatMessage.fromJson(Map<String, dynamic> j) => ChatMessage(
        id: j['id'] as String,
        isUser: j['isUser'] as bool,
        content: j['content'] as String,
        timestamp: DateTime.tryParse(j['timestamp'] as String) ?? DateTime.now(),
        modeTag: j['modeTag'] as String?,
        skillContext: j['skillContext'] as String?,
        referenceLinks: ((j['referenceLinks'] as List?) ?? [])
            .map((e) {
              final m = e as Map<String, dynamic>;
              return MapEntry(
                (m['label'] as String?) ?? 'Source',
                (m['url'] as String?) ?? '',
              );
            })
            .where((e) => e.value.isNotEmpty)
            .toList(),
      );
}

class DailyTaskItem {
  final String id;
  final String title;
  final String subtitle;
  final int xp;
  final int minutes;
  final String targetTab; // home, learn, code, tutor

  const DailyTaskItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.xp,
    required this.minutes,
    required this.targetTab,
  });
}
