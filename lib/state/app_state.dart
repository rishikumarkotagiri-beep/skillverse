import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/code_arena_data.dart';
import '../data/seed_catalog.dart';
import '../models/skill_models.dart';
import '../services/skill_generator.dart';
import '../services/tutor_engine.dart';

class AppState extends ChangeNotifier {
  static const _storageKey = 'skillverse_state_v2';

  bool _isDarkMode = true;
  bool _isLoading = true;
  bool _onboarded = false;
  String _userName = 'Learner';
  String _learnerTrack = 'College & Career';
  String _careerGoal = 'Software & AI Engineer';
  int _dailyGoalMinutes = 30;
  int _todayMinutes = 0;
  int _streakDays = 1;
  int _xp = 0;
  String _apiProvider = 'gemini';
  String _apiKey = '';
  String _activeSkillId = 'python';
  String _tutorContextSkillId = 'python';
  bool _tutorBusy = false;
  bool _buildingSkill = false;

  // Real activity minutes [Mon..Sun] — starts clean at zero!
  List<int> _weeklyMinutes = [0, 0, 0, 0, 0, 0, 0];

  final Set<String> _completedLessons = {};
  final Set<String> _bookmarkedLessons = {};
  final Set<String> _solvedProblems = {};
  final Set<String> _completedProjects = {};
  final Set<String> _completedDailyTasks = {};
  final Map<String, int> _bestQuizScores = {};
  final Set<String> _weakTopics = {};
  final Map<String, int> _flashcardMastery = {};
  final List<SkillWorkspaceData> _customSkills = [];
  final List<ChatMessage> _chatMessages = [];
  final Map<String, bool> _featureFlags = {
    'Live Wikipedia Curriculum': true,
    'Live Dev.to Tutorials': true,
    'Live Code Sandbox (Wandbox)': true,
    'Live Trivia Quizzes': true,
    'Visual Code Explainer': true,
    'Free AI Tutor (No Key)': true,
  };

  int _currentTabIndex = 0;

  static const List<DailyTaskItem> dailyTasks = [
    DailyTaskItem(
      id: 'dt_1',
      title: 'Read 1 lesson or live Dev.to tutorial',
      subtitle: '10–15 min · +40 XP',
      xp: 40,
      minutes: 15,
      targetTab: 'learn',
    ),
    DailyTaskItem(
      id: 'dt_2',
      title: 'Run real code in CodeArena Playground',
      subtitle: 'Python / JS / Java / C++ · +50 XP',
      xp: 50,
      minutes: 15,
      targetTab: 'code',
    ),
    DailyTaskItem(
      id: 'dt_3',
      title: 'Ask the AI Tutor any real doubt',
      subtitle: 'No API key required · +30 XP',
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
      id: 'welcome_v2',
      isUser: false,
      skillContext: 'Any Subject',
      modeTag: 'Live AI · No Key Needed',
      timestamp: DateTime.now(),
      content:
          'Ask me **literally anything** — coding, Python, DSA, SQL, Physics, History, Math, interviews, or errors.\n\n'
          'I use **live AI & real web knowledge** (Wikipedia, Stack Overflow, DuckDuckGo & Dictionary) directly out of the box — **no API key needed!**',
    ));
  }

  // Getters
  bool get isDarkMode => _isDarkMode;
  bool get isLoading => _isLoading;
  bool get onboarded => _onboarded;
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
  bool get buildingSkill => _buildingSkill;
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
        ..._customSkills,
        ...SeedCatalog.skills,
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
        _onboarded = (m['onboarded'] as bool?) ?? false;
        _userName = (m['userName'] as String?) ?? 'Learner';
        _learnerTrack = (m['learnerTrack'] as String?) ?? 'College & Career';
        _careerGoal = (m['careerGoal'] as String?) ?? 'Software & AI Engineer';
        _dailyGoalMinutes = (m['dailyGoalMinutes'] as int?) ?? 30;
        _todayMinutes = (m['todayMinutes'] as int?) ?? 0;
        _streakDays = (m['streakDays'] as int?) ?? 1;
        _xp = (m['xp'] as int?) ?? 0;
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
      // Keep clean default state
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
      // Ignore storage errors in tests
    }
  }

  String exportJson() {
    return jsonEncode({
      'isDarkMode': _isDarkMode,
      'onboarded': _onboarded,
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

  void setTab(int index) {
    if (_currentTabIndex == index) return;
    _currentTabIndex = index;
    notifyListeners();
  }

  void completeOnboarding({
    required String name,
    required String goal,
    required String track,
  }) {
    _onboarded = true;
    if (name.trim().isNotEmpty) _userName = name.trim();
    if (goal.trim().isNotEmpty) _careerGoal = goal.trim();
    _learnerTrack = track;
    notifyListeners();
    _save();
  }

  void dismissOnboarding() {
    _onboarded = true;
    notifyListeners();
    _save();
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

  /// Dynamically builds a REAL workspace from live Wikipedia + Dev.to content!
  Future<SkillWorkspaceData> buildLiveSkillWorkspace(String query) async {
    final trimmed = query.trim();
    final lower = trimmed.toLowerCase();

    // Check if user already generated this exact live topic
    for (final s in _customSkills) {
      if (s.title.toLowerCase() == lower ||
          s.id == 'live_${lower.replaceAll(RegExp(r'[^a-z0-9]+'), '_')}') {
        _activeSkillId = s.id;
        notifyListeners();
        _save();
        return s;
      }
    }

    _buildingSkill = true;
    notifyListeners();
    try {
      final generated = await SkillGenerator.generateFromLiveWeb(trimmed);
      _customSkills.removeWhere((s) => s.id == generated.id);
      _customSkills.insert(0, generated);
      _activeSkillId = generated.id;
      _xp += 15;
      _buildingSkill = false;
      notifyListeners();
      _save();
      return generated;
    } catch (_) {
      _buildingSkill = false;
      notifyListeners();
      return findOrGenerateSkill(trimmed);
    }
  }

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

  void recordLiveCodeRun() {
    _xp += 10;
    _todayMinutes += 3;
    _weeklyMinutes[_weeklyMinutes.length - 1] += 3;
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
    final history = _chatMessages
        .where((m) => m.id != 'welcome_v2')
        .toList()
        .reversed
        .take(6)
        .toList()
        .reversed
        .map((m) => {'role': m.isUser ? 'user' : 'assistant', 'content': m.content})
        .toList();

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

    final reply = await TutorEngine.reply(
      prompt: trimmed,
      mode: mode,
      skillTitle: contextSkill.title,
      weakTopics: _weakTopics.toList(),
      xp: _xp,
      streakDays: _streakDays,
      recentHistory: history,
      apiProvider: _apiProvider,
      apiKey: _apiKey,
    );

    _chatMessages.add(ChatMessage(
      id: 'a_${DateTime.now().microsecondsSinceEpoch}',
      isUser: false,
      content: reply.text,
      modeTag: reply.sourceLabel,
      skillContext: contextSkill.title,
      referenceLinks: reply.referenceLinks,
      timestamp: DateTime.now(),
    ));
    _tutorBusy = false;
    _xp += 5;
    _todayMinutes += 2;
    _weeklyMinutes[_weeklyMinutes.length - 1] += 2;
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
