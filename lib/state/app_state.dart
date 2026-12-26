import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/code_arena_data.dart';
import '../data/seed_catalog.dart';
import '../models/skill_models.dart';
import '../services/skill_generator.dart';
import '../services/tutor_engine.dart';

class AppState extends ChangeNotifier {
  static const _storageKey = 'skillverse_state_v1';

  bool _isDarkMode = true;
  bool _isLoading = true;
  String _userName = 'Rishi';
  String _learnerTrack = 'College & Career';
  String _careerGoal = 'AI & Full-Stack Engineer';
  int _dailyGoalMinutes = 45;
  int _todayMinutes = 25;
  int _streakDays = 7;
  int _xp = 420;
  String _apiProvider = 'gemini';
  String _apiKey = '';
  String _activeSkillId = 'python';
  String _tutorContextSkillId = 'python';
  bool _tutorBusy = false;

  // Weekly activity minutes [Mon..Sun]
  List<int> _weeklyMinutes = [32, 48, 25, 55, 40, 35, 25];

  final Set<String> _completedLessons = {'py_l1', 'py_l2', 'sql_l1'};
  final Set<String> _bookmarkedLessons = {'py_l3'};
  final Set<String> _solvedProblems = {'binary_search_p'};
  final Set<String> _completedProjects = {};
  final Set<String> _completedDailyTasks = {'dt_1'};
  final Map<String, int> _bestQuizScores = {'python': 84, 'sql': 100};
  final Set<String> _weakTopics = {'Data Types'};
  final Map<String, int> _flashcardMastery = {};
  final List<SkillWorkspaceData> _customSkills = [];
  final List<ChatMessage> _chatMessages = [];
  final Map<String, bool> _featureFlags = {
    'Visual Code Explainer': true,
    'Adaptive Quizzes': true,
    'Mock Interview Room': true,
    'Spaced Repetition': true,
    'AI Skill Generator': true,
    '3D Concept Explorer (Beta)': false,
  };

  // Navigation callback index
  int _currentTabIndex = 0;

  static const List<DailyTaskItem> dailyTasks = [
    DailyTaskItem(
      id: 'dt_1',
      title: 'Review 1 Python or SQL lesson',
      subtitle: '15 min · +40 XP',
      xp: 40,
      minutes: 15,
      targetTab: 'learn',
    ),
    DailyTaskItem(
      id: 'dt_2',
      title: 'Solve the Daily CodeArena challenge',
      subtitle: 'Two Sum · +50 XP',
      xp: 50,
      minutes: 15,
      targetTab: 'code',
    ),
    DailyTaskItem(
      id: 'dt_3',
      title: 'Ask AI Tutor to test your weak area',
      subtitle: 'Active recall · +30 XP',
      xp: 30,
      minutes: 10,
      targetTab: 'tutor',
    ),
  ];

  AppState() {
    _seedWelcomeChat();
  }

  void _seedWelcomeChat() {
    if (_chatMessages.isNotEmpty) return;
    _chatMessages.add(ChatMessage(
      id: 'welcome_1',
      isUser: false,
      skillContext: 'Python Programming',
      modeTag: 'Welcome',
      timestamp: DateTime.now(),
      content:
          'Welcome back to **SKILLVERSE**, **$_userName**! 👋\n\n'
          'I’m your **AI Personal Tutor**. I remember your completed lessons, quiz scores, and weak topics so I can teach step-by-step instead of just dumping answers.\n\n'
          'Try asking:\n'
          '• *"Explain Newton’s third law simply"*\n'
          '• *"Walk me through Two Sum with a hash map"*\n'
          '• *"Quiz me on my weak areas"*',
    ));
  }

  // Getters
  bool get isDarkMode => _isDarkMode;
  bool get isLoading => _isLoading;
  String get userName => _userName;
  String get learnerTrack => _learnerTrack;
  String get careerGoal => _careerGoal;
  int get dailyGoalMinutes => _dailyGoalMinutes;
  int get todayMinutes => _todayMinutes;
  int get streakDays => _streakDays;
  int get xp => _xp;
  int get level => (_xp ~/ 250) + 1;
  double get levelProgress => (_xp % 250) / 250.0;
  String get apiProvider => _apiProvider;
  String get apiKey => _apiKey;
  bool get hasLiveApiKey => _apiKey.trim().isNotEmpty;
  String get activeSkillId => _activeSkillId;
  String get tutorContextSkillId => _tutorContextSkillId;
  bool get tutorBusy => _tutorBusy;
  int get currentTabIndex => _currentTabIndex;
  List<int> get weeklyMinutes => List.unmodifiable(_weeklyMinutes);
  Set<String> get completedLessons => Set.unmodifiable(_completedLessons);
  Set<String> get bookmarkedLessons => Set.unmodifiable(_bookmarkedLessons);
  Set<String> get solvedProblems => Set.unmodifiable(_solvedProblems);
  Set<String> get completedProjects => Set.unmodifiable(_completedProjects);
  Set<String> get completedDailyTasks => Set.unmodifiable(_completedDailyTasks);
  Map<String, int> get bestQuizScores => Map.unmodifiable(_bestQuizScores);
  Set<String> get weakTopics => Set.unmodifiable(_weakTopics);
  List<ChatMessage> get chatMessages => List.unmodifiable(_chatMessages);
  Map<String, bool> get featureFlags => Map.unmodifiable(_featureFlags);

  List<SkillWorkspaceData> get allSkills => [
        ...SeedCatalog.skills,
        ..._customSkills,
      ];

  List<SkillWorkspaceData> get customSkills => List.unmodifiable(_customSkills);

  SkillWorkspaceData getSkill(String id) {
    return allSkills.firstWhere(
      (s) => s.id == id,
      orElse: () => SeedCatalog.skills.first,
    );
  }

  SkillWorkspaceData get activeSkill => getSkill(_activeSkillId);
  SkillWorkspaceData get tutorContextSkill => getSkill(_tutorContextSkillId);

  int get totalLessonsCount =>
      allSkills.fold(0, (sum, s) => sum + s.totalLessons);

  double get overallCompletion {
    final total = totalLessonsCount;
    if (total == 0) return 0;
    return (_completedLessons.length / total).clamp(0.0, 1.0);
  }

  double skillCompletion(String skillId) {
    final skill = getSkill(skillId);
    final total = skill.totalLessons;
    if (total == 0) return 0;
    final done = skill.allLessons
        .where((l) => _completedLessons.contains(l.id))
        .length;
    return (done / total).clamp(0.0, 1.0);
  }

  int skillCompletedLessons(String skillId) {
    final skill = getSkill(skillId);
    return skill.allLessons
        .where((l) => _completedLessons.contains(l.id))
        .length;
  }

  int skillMasteryPercent(String skillId) {
    final lessonPct = (skillCompletion(skillId) * 60).round();
    final quizPct = ((_bestQuizScores[skillId] ?? 0) * 0.4).round();
    return (lessonPct + quizPct).clamp(0, 100);
  }

  int get careerReadinessScore {
    final lessonScore = (overallCompletion * 45).round();
    final codeScore =
        ((_solvedProblems.length / CodeArenaData.problems.length) * 35).round();
    final quizAvg = _bestQuizScores.isEmpty
        ? 0
        : _bestQuizScores.values.reduce((a, b) => a + b) /
            _bestQuizScores.length;
    final quizScore = (quizAvg * 0.2).round();
    return (lessonScore + codeScore + quizScore).clamp(0, 100);
  }

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw != null && raw.isNotEmpty) {
        final m = jsonDecode(raw) as Map<String, dynamic>;
        _isDarkMode = (m['isDarkMode'] as bool?) ?? true;
        _userName = (m['userName'] as String?) ?? 'Rishi';
        _learnerTrack = (m['learnerTrack'] as String?) ?? 'College & Career';
        _careerGoal = (m['careerGoal'] as String?) ?? 'AI & Full-Stack Engineer';
        _dailyGoalMinutes = (m['dailyGoalMinutes'] as int?) ?? 45;
        _todayMinutes = (m['todayMinutes'] as int?) ?? 25;
        _streakDays = (m['streakDays'] as int?) ?? 7;
        _xp = (m['xp'] as int?) ?? 420;
        _apiProvider = (m['apiProvider'] as String?) ?? 'gemini';
        _apiKey = (m['apiKey'] as String?) ?? '';
        _activeSkillId = (m['activeSkillId'] as String?) ?? 'python';
        _tutorContextSkillId = (m['tutorContextSkillId'] as String?) ?? 'python';

        if (m['weeklyMinutes'] is List) {
          _weeklyMinutes = (m['weeklyMinutes'] as List)
              .map((e) => (e as num).toInt())
              .toList();
        }
        _replaceSet(_completedLessons, m['completedLessons']);
        _replaceSet(_bookmarkedLessons, m['bookmarkedLessons']);
        _replaceSet(_solvedProblems, m['solvedProblems']);
        _replaceSet(_completedProjects, m['completedProjects']);
        _replaceSet(_completedDailyTasks, m['completedDailyTasks']);
        _replaceSet(_weakTopics, m['weakTopics']);

        if (m['bestQuizScores'] is Map) {
          _bestQuizScores
            ..clear()
            ..addAll((m['bestQuizScores'] as Map)
                .map((k, v) => MapEntry(k.toString(), (v as num).toInt())));
        }
        if (m['flashcardMastery'] is Map) {
          _flashcardMastery
            ..clear()
            ..addAll((m['flashcardMastery'] as Map)
                .map((k, v) => MapEntry(k.toString(), (v as num).toInt())));
        }
        if (m['featureFlags'] is Map) {
          (m['featureFlags'] as Map).forEach((k, v) {
            _featureFlags[k.toString()] = v == true;
          });
        }
        if (m['customSkills'] is List) {
          _customSkills
            ..clear()
            ..addAll((m['customSkills'] as List)
                .map((e) => SkillWorkspaceData.fromJson(e as Map<String, dynamic>)));
        }
        if (m['chatMessages'] is List && (m['chatMessages'] as List).isNotEmpty) {
          _chatMessages
            ..clear()
            ..addAll((m['chatMessages'] as List)
                .map((e) => ChatMessage.fromJson(e as Map<String, dynamic>)));
        }
      }
    } catch (_) {
      // Keep clean default state if stored payload is malformed
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void _replaceSet(Set<String> target, dynamic raw) {
    if (raw is List) {
      target
        ..clear()
        ..addAll(raw.map((e) => e.toString()));
    }
  }

  Future<void> _save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_storageKey, exportJson());
    } catch (_) {
      // Ignore storage errors silently in ephemeral test contexts
    }
  }

  String exportJson() {
    return jsonEncode({
      'isDarkMode': _isDarkMode,
      'userName': _userName,
      'learnerTrack': _learnerTrack,
      'careerGoal': _careerGoal,
      'dailyGoalMinutes': _dailyGoalMinutes,
      'todayMinutes': _todayMinutes,
      'streakDays': _streakDays,
      'xp': _xp,
      'apiProvider': _apiProvider,
      'apiKey': _apiKey,
      'activeSkillId': _activeSkillId,
      'tutorContextSkillId': _tutorContextSkillId,
      'weeklyMinutes': _weeklyMinutes,
      'completedLessons': _completedLessons.toList(),
      'bookmarkedLessons': _bookmarkedLessons.toList(),
      'solvedProblems': _solvedProblems.toList(),
      'completedProjects': _completedProjects.toList(),
      'completedDailyTasks': _completedDailyTasks.toList(),
      'weakTopics': _weakTopics.toList(),
      'bestQuizScores': _bestQuizScores,
      'flashcardMastery': _flashcardMastery,
      'featureFlags': _featureFlags,
      'customSkills': _customSkills.map((s) => s.toJson()).toList(),
      'chatMessages': _chatMessages.take(40).map((m) => m.toJson()).toList(),
    });
  }

  // Mutations
  void setTab(int index) {
    if (_currentTabIndex == index) return;
    _currentTabIndex = index;
    notifyListeners();
  }

  void toggleTheme() {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
    _save();
  }

  void updateProfile({
    String? userName,
    String? learnerTrack,
    String? careerGoal,
    int? dailyGoalMinutes,
  }) {
    if (userName != null && userName.trim().isNotEmpty) {
      _userName = userName.trim();
    }
    if (learnerTrack != null) _learnerTrack = learnerTrack;
    if (careerGoal != null && careerGoal.trim().isNotEmpty) {
      _careerGoal = careerGoal.trim();
    }
    if (dailyGoalMinutes != null) {
      _dailyGoalMinutes = dailyGoalMinutes.clamp(15, 180);
    }
    notifyListeners();
    _save();
  }

  void updateAiSettings({required String provider, required String apiKey}) {
    _apiProvider = provider;
    _apiKey = apiKey.trim();
    notifyListeners();
    _save();
  }

  void toggleFeatureFlag(String key, bool value) {
    _featureFlags[key] = value;
    notifyListeners();
    _save();
  }

  void setActiveSkill(String skillId) {
    _activeSkillId = skillId;
    notifyListeners();
    _save();
  }

  void setTutorContextSkill(String skillId) {
    _tutorContextSkillId = skillId;
    notifyListeners();
    _save();
  }

  /// Searches existing catalog or dynamically creates an AI-generated skill workspace.
  SkillWorkspaceData findOrGenerateSkill(String query) {
    final trimmed = query.trim();
    final lower = trimmed.toLowerCase();
    for (final s in allSkills) {
      if (s.title.toLowerCase().contains(lower) ||
          s.id.toLowerCase() == lower ||
          (lower == 'dsa' && s.id == 'dsa') ||
          (lower == 'ml' && s.id == 'ai_ml') ||
          (lower == 'react' && s.id == 'java_js') ||
          (lower == 'js' && s.id == 'java_js')) {
        _activeSkillId = s.id;
        notifyListeners();
        _save();
        return s;
      }
    }
    final generated = SkillGenerator.generateForTopic(trimmed);
    _customSkills.insert(0, generated);
    _activeSkillId = generated.id;
    _xp += 20;
    notifyListeners();
    _save();
    return generated;
  }

  void toggleLessonCompleted(String skillId, String lessonId, int minutes) {
    _activeSkillId = skillId;
    if (_completedLessons.contains(lessonId)) {
      _completedLessons.remove(lessonId);
    } else {
      _completedLessons.add(lessonId);
      _xp += 35;
      _todayMinutes += minutes;
      _weeklyMinutes[_weeklyMinutes.length - 1] += minutes;
    }
    notifyListeners();
    _save();
  }

  void toggleBookmarkLesson(String lessonId) {
    if (_bookmarkedLessons.contains(lessonId)) {
      _bookmarkedLessons.remove(lessonId);
    } else {
      _bookmarkedLessons.add(lessonId);
    }
    notifyListeners();
    _save();
  }

  void toggleProjectCompleted(String projectId) {
    if (_completedProjects.contains(projectId)) {
      _completedProjects.remove(projectId);
    } else {
      _completedProjects.add(projectId);
      _xp += 120;
      _todayMinutes += 30;
    }
    notifyListeners();
    _save();
  }

  void toggleDailyTask(DailyTaskItem task) {
    if (_completedDailyTasks.contains(task.id)) {
      _completedDailyTasks.remove(task.id);
    } else {
      _completedDailyTasks.add(task.id);
      _xp += task.xp;
      _todayMinutes += task.minutes;
      _weeklyMinutes[_weeklyMinutes.length - 1] += task.minutes;
    }
    notifyListeners();
    _save();
  }

  void recordQuizResult({
    required String skillId,
    required int scorePercent,
    required List<String> missedTopics,
    required List<String> masteredTopics,
  }) {
    final prev = _bestQuizScores[skillId] ?? 0;
    if (scorePercent > prev) {
      _bestQuizScores[skillId] = scorePercent;
    }
    for (final t in missedTopics) {
      _weakTopics.add(t);
    }
    for (final t in masteredTopics) {
      _weakTopics.remove(t);
    }
    _xp += 40 + (scorePercent ~/ 2);
    _todayMinutes += 10;
    _weeklyMinutes[_weeklyMinutes.length - 1] += 10;
    notifyListeners();
    _save();
  }

  void rateFlashcard(String cardId, int confidence) {
    _flashcardMastery[cardId] = confidence;
    _xp += 10;
    notifyListeners();
    _save();
  }

  void markProblemSolved(CodingProblem problem) {
    if (!_solvedProblems.contains(problem.id)) {
      _solvedProblems.add(problem.id);
      _xp += problem.xpReward;
      _todayMinutes += 15;
      _weeklyMinutes[_weeklyMinutes.length - 1] += 15;
      notifyListeners();
      _save();
    }
  }

  Future<void> sendTutorMessage(String text, {String mode = 'Explain Simply'}) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || _tutorBusy) return;

    final contextSkill = tutorContextSkill;
    _chatMessages.add(ChatMessage(
      id: 'u_${DateTime.now().microsecondsSinceEpoch}',
      isUser: true,
      content: trimmed,
      modeTag: mode,
      skillContext: contextSkill.title,
      timestamp: DateTime.now(),
    ));
    _tutorBusy = true;
    notifyListeners();

    final response = await TutorEngine.reply(
      prompt: trimmed,
      mode: mode,
      skillTitle: contextSkill.title,
      weakTopics: _weakTopics.toList(),
      xp: _xp,
      streakDays: _streakDays,
      apiProvider: _apiProvider,
      apiKey: _apiKey,
    );

    _chatMessages.add(ChatMessage(
      id: 'a_${DateTime.now().microsecondsSinceEpoch}',
      isUser: false,
      content: response,
      modeTag: hasLiveApiKey ? '$mode · Live AI' : mode,
      skillContext: contextSkill.title,
      timestamp: DateTime.now(),
    ));
    _tutorBusy = false;
    _xp += 5;
    notifyListeners();
    _save();
  }

  void clearChat() {
    _chatMessages.clear();
    _seedWelcomeChat();
    notifyListeners();
    _save();
  }

  Future<void> resetAllProgress() async {
    _xp = 0;
    _todayMinutes = 0;
    _streakDays = 1;
    _weeklyMinutes = [0, 0, 0, 0, 0, 0, 0];
    _completedLessons.clear();
    _bookmarkedLessons.clear();
    _solvedProblems.clear();
    _completedProjects.clear();
    _completedDailyTasks.clear();
    _bestQuizScores.clear();
    _weakTopics.clear();
    _flashcardMastery.clear();
    _customSkills.clear();
    clearChat();
    await _save();
  }
}
