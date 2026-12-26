class UserAccount {
  final String email;
  final String name;
  final String selectedClass; // e.g. 'Class 10', 'Class 12', 'College / Career'
  final String goal;
  final String passwordHash;
  final String salt;
  final bool isGuest;
  final DateTime createdAt;

  const UserAccount({
    required this.email,
    required this.name,
    required this.selectedClass,
    required this.goal,
    required this.passwordHash,
    required this.salt,
    this.isGuest = false,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'email': email,
        'name': name,
        'selectedClass': selectedClass,
        'goal': goal,
        'passwordHash': passwordHash,
        'salt': salt,
        'isGuest': isGuest,
        'createdAt': createdAt.toIso8601String(),
      };

  factory UserAccount.fromJson(Map<String, dynamic> j) => UserAccount(
        email: j['email'] as String,
        name: j['name'] as String,
        selectedClass: (j['selectedClass'] as String?) ?? 'Class 10',
        goal: (j['goal'] as String?) ?? 'Master Core Subjects & Coding',
        passwordHash: (j['passwordHash'] as String?) ?? '',
        salt: (j['salt'] as String?) ?? '',
        isGuest: (j['isGuest'] as bool?) ?? false,
        createdAt: DateTime.tryParse((j['createdAt'] as String?) ?? '') ?? DateTime.now(),
      );
}

class SyllabusTopic {
  final String id;
  final String title;
  final int minutes;
  final String summary;
  final List<String> theoryParagraphs;
  final List<String> keyPoints;
  final String? analogy;
  final String? commonMistake;
  final String? formulaBox;
  final String? workedExample;
  final String? examTip;
  final String? diagramKey; // null when no exact verified diagram applies
  final String? diagramCaption;
  final String? wikiLookupTitle; // optional live Wikipedia image/photo lookup

  const SyllabusTopic({
    required this.id,
    required this.title,
    this.minutes = 10,
    required this.summary,
    required this.theoryParagraphs,
    required this.keyPoints,
    this.analogy,
    this.commonMistake,
    this.formulaBox,
    this.workedExample,
    this.examTip,
    this.diagramKey,
    this.diagramCaption,
    this.wikiLookupTitle,
  });
}

class SyllabusQuizItem {
  final String question;
  final List<String> options;
  final int correctIndex;
  final String explanation;

  const SyllabusQuizItem({
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });
}

class SyllabusChapter {
  final String id;
  final int number;
  final String title;
  final String overview;
  final List<SyllabusTopic> topics;
  final List<SyllabusQuizItem> quiz;

  const SyllabusChapter({
    required this.id,
    required this.number,
    required this.title,
    required this.overview,
    required this.topics,
    this.quiz = const [],
  });
}

class SyllabusSubject {
  final String id;
  final String name;
  final String className; // e.g. 'Class 10' or 'Programming & Tech'
  final String iconKey;
  final int colorValue;
  final String description;
  final List<SyllabusChapter> chapters;

  const SyllabusSubject({
    required this.id,
    required this.name,
    required this.className,
    required this.iconKey,
    required this.colorValue,
    required this.description,
    required this.chapters,
  });

  int get totalTopics =>
      chapters.fold(0, (sum, c) => sum + c.topics.length);
}

class SyllabusClass {
  final String id;
  final String label; // e.g. 'Class 6' ... 'Class 12'
  final String board; // e.g. 'NCERT / CBSE'
  final String tagline;
  final int colorValue;
  final List<SyllabusSubject> subjects;

  const SyllabusClass({
    required this.id,
    required this.label,
    required this.board,
    required this.tagline,
    required this.colorValue,
    required this.subjects,
  });

  int get totalTopics =>
      subjects.fold(0, (sum, s) => sum + s.totalTopics);
}

class LeetCodeProblem {
  final int number;
  final String id;
  final String title;
  final String difficulty; // Easy, Medium, Hard
  final List<String> topics;
  final List<String> companies;
  final String acceptanceRate;
  final String description;
  final List<String> examples;
  final List<String> constraints;
  final Map<String, String> starterCode;
  final Map<String, String> solutionCode;
  final String? pythonTestHarness;
  final String? jsTestHarness;
  final List<String> hints;
  final String editorial;
  final String timeComplexity;
  final String spaceComplexity;
  final String? diagramKey;
  final int xpReward;

  const LeetCodeProblem({
    required this.number,
    required this.id,
    required this.title,
    required this.difficulty,
    required this.topics,
    required this.companies,
    required this.acceptanceRate,
    required this.description,
    required this.examples,
    required this.constraints,
    required this.starterCode,
    required this.solutionCode,
    this.pythonTestHarness,
    this.jsTestHarness,
    required this.hints,
    required this.editorial,
    required this.timeComplexity,
    required this.spaceComplexity,
    this.diagramKey,
    required this.xpReward,
  });
}

class CodeSubmission {
  final String id;
  final String problemId;
  final String problemTitle;
  final String language;
  final String status; // Accepted, Wrong Answer, Runtime Error, Compiler Error, Offline Check
  final int runtimeMs;
  final String code;
  final String output;
  final DateTime timestamp;

  const CodeSubmission({
    required this.id,
    required this.problemId,
    required this.problemTitle,
    required this.language,
    required this.status,
    required this.runtimeMs,
    required this.code,
    required this.output,
    required this.timestamp,
  });

  bool get accepted => status == 'Accepted';

  Map<String, dynamic> toJson() => {
        'id': id,
        'problemId': problemId,
        'problemTitle': problemTitle,
        'language': language,
        'status': status,
        'runtimeMs': runtimeMs,
        'code': code,
        'output': output,
        'timestamp': timestamp.toIso8601String(),
      };

  factory CodeSubmission.fromJson(Map<String, dynamic> j) => CodeSubmission(
        id: j['id'] as String,
        problemId: j['problemId'] as String,
        problemTitle: j['problemTitle'] as String,
        language: j['language'] as String,
        status: j['status'] as String,
        runtimeMs: (j['runtimeMs'] as num?)?.toInt() ?? 0,
        code: (j['code'] as String?) ?? '',
        output: (j['output'] as String?) ?? '',
        timestamp: DateTime.tryParse((j['timestamp'] as String?) ?? '') ?? DateTime.now(),
      );
}
