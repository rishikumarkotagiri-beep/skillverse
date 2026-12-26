import 'dart:convert';
import 'package:material_ui/material_ui.dart';

import '../data/leetcode_bank.dart';
import '../data/seed_catalog.dart';
import '../data/syllabus_classes.dart';
import '../models/skill_models.dart';
import '../models/syllabus_models.dart';
import '../services/auth_service.dart';
import '../services/content_repository.dart';
import '../services/skill_generator.dart';
import '../services/tutor_engine.dart';

class AppState extends ChangeNotifier {
  UserAccount? _currentUser;
  bool _isLoading = true;
  bool _isDarkMode = true;
  String _userName = 'Learner';
  String _selectedClass = 'Class 10';
  String _learnerTrack = 'College & Career';
  String _careerGoal = 'Board Excellence & Coding';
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
  String? _lastTopicTitle;

  List<int> _weeklyMinutes = [0, 0, 0, 0, 0, 0, 0];

  final Set<String> _completedLessons = {};
  final Set<String> _completedTopics = {};
  final Set<String> _bookmarkedLessons = {};
  final Set<String> _solvedProblems = {}; // Legacy CodeArena
  final Set<String> _solvedLeetCode = {}; // v3 LeetCode bank IDs
  final List<CodeSubmission> _submissions = [];
  final Set<String> _completedProjects = {};
  final Set<String> _completedDailyTasks = {};
  final Map<String, int> _bestQuizScores = {};
  final Set<String> _weakTopics = {};
  final Map<String, int> _flashcardMastery = {};
  final List<SkillWorkspaceData> _customSkills = [];
  final List<ChatMessage> _chatMessages = [];
  final Map<String, bool> _featureFlags = {
    'Class 6–12 Full Syllabus': true,
    'Vector Concept Diagrams': true,
    'LeetCode Cloud Sandbox (Wandbox)': true,
    'Free AI Tutor (No API Key)': true,
    'Multi-Account Saved Data': true,
    'Live Trivia Quizzes': true,
  };

  int _currentTabIndex = 0;

  static const List<DailyTaskItem> dailyTasks = [
    DailyTaskItem(
      id: 'dt_1',
      title: 'Read 1 Syllabus Topic with Diagram',
      subtitle: 'Theory + visuals · +40 XP',
      xp: 40,
      minutes: 15,
      targetTab: 'learn',
    ),
    DailyTaskItem(
      id: 'dt_2',
      title: 'Solve 1 LeetCode Problem',
      subtitle: 'Real Wandbox tests · +50 XP',
      xp: 50,
      minutes: 20,
      targetTab: 'code',
    ),
    DailyTaskItem(
      id: 'dt_3',
      title: 'Ask AI Tutor a Doubt',
      subtitle: 'Free & live · +25 XP',
      xp: 25,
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
      id: 'welcome_v3',
      isUser: false,
      skillContext: 'Any Subject',
      modeTag: 'Live AI · No Key Needed',
      timestamp: DateTime.now(),
      content:
          'Ask me **any doubt** from Class 6–12 Maths, Physics, Chemistry, Biology, or LeetCode / Python / SQL / DSA.\n\n'
          'I answer live using **Pollinations AI + Wikipedia + Stack Overflow + DuckDuckGo** — no API key needed!',
    ));
  }

  // Getters
  UserAccount? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  bool get isDarkMode => _isDarkMode;
  bool get isLoading => _isLoading;
  String get userName => _currentUser?.name ?? _userName;
  String get userEmail => _currentUser?.email ?? '';
  String get selectedClass => _selectedClass;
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
  String? get lastTopicTitle => _lastTopicTitle;
  int get currentTabIndex => _currentTabIndex;

  List<int> get weeklyMinutes => List.unmodifiable(_weeklyMinutes);
  Set<String> get completedLessons => Set.unmodifiable(_completedLessons);
  Set<String> get completedTopics => Set.unmodifiable(_completedTopics);
  Set<String> get bookmarkedLessons => Set.unmodifiable(_bookmarkedLessons);
  Set<String> get solvedProblems => Set.unmodifiable(_solvedProblems);
  Set<String> get solvedLeetCode => Set.unmodifiable(_solvedLeetCode);
  List<CodeSubmission> get submissions => List.unmodifiable(_submissions);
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

  SkillWorkspaceData getSkill(String id) =>
      allSkills.firstWhere((s) => s.id == id, orElse: () => SeedCatalog.skills.first);

  SkillWorkspaceData get activeSkill => getSkill(_activeSkillId);
  SkillWorkspaceData get tutorContextSkill => getSkill(_tutorContextSkillId);

  int get totalLessonsCount => allSkills.fold(0, (sum, s) => sum + s.totalLessons);

  int get leetCodeEasySolved => LeetCodeBank.problems
      .where((p) => p.difficulty == 'Easy' && _solvedLeetCode.contains(p.id))
      .length;
  int get leetCodeMediumSolved => LeetCodeBank.problems
      .where((p) => p.difficulty == 'Medium' && _solvedLeetCode.contains(p.id))
      .length;
  int get leetCodeHardSolved => LeetCodeBank.problems
      .where((p) => p.difficulty == 'Hard' && _solvedLeetCode.contains(p.id))
      .length;

  int get totalSyllabusTopics =>
      SyllabusClassesData.classes.fold(0, (sum, c) => sum + ContentRepository.topicCountForClass(c));

  double classProgress(SyllabusClass cls) {
    final total = ContentRepository.topicCountForClass(cls);
    if (total == 0) return 0;
    final done = cls.subjects
        .expand((s) => s.chapters)
        .expand((ch) => ContentRepository.topicsFor(ch))
        .where((t) => _completedTopics.contains(t.id))
        .length;
    return (done / total).clamp(0.0, 1.0);
  }

  double subjectProgress(SyllabusSubject sub) {
    final total = ContentRepository.topicCountForSubject(sub);
    if (total == 0) return 0;
    final done = sub.chapters
        .expand((ch) => ContentRepository.topicsFor(ch))
        .where((t) => _completedTopics.contains(t.id))
        .length;
    return (done / total).clamp(0.0, 1.0);
  }

  int subjectCompletedTopics(SyllabusSubject sub) => sub.chapters
      .expand((ch) => ContentRepository.topicsFor(ch))
      .where((t) => _completedTopics.contains(t.id))
      .length;

  double skillCompletion(String skillId) {
    final skill = getSkill(skillId);
    final total = skill.totalLessons;
    if (total == 0) return 0;
    final done = skill.allLessons.where((l) => _completedLessons.contains(l.id)).length;
    return (done / total).clamp(0.0, 1.0);
  }

  int skillCompletedLessons(String skillId) =>
      getSkill(skillId).allLessons.where((l) => _completedLessons.contains(l.id)).length;

  int skillMasteryPercent(String skillId) {
    final lessonPct = (skillCompletion(skillId) * 60).round();
    final quizPct = ((_bestQuizScores[skillId] ?? 0) * 0.4).round();
    return (lessonPct + quizPct).clamp(0, 100);
  }

  int get careerReadinessScore {
    final totalT = totalSyllabusTopics;
    final topicScore = totalT == 0 ? 0 : ((_completedTopics.length / totalT) * 40).round();
    final lcScore = ((_solvedLeetCode.length / LeetCodeBank.problems.length) * 40).round();
    final quizAvg = _bestQuizScores.isEmpty
        ? 0
        : _bestQuizScores.values.reduce((a, b) => a + b) / _bestQuizScores.length;
    final quizScore = (quizAvg * 0.2).round();
    return (topicScore + lcScore + quizScore).clamp(0, 100);
  }

  // Auth lifecycle
  Future<void> load() async {
    try {
      await ContentRepository.loadAll();
      final active = await AuthService.getActiveUser();
      if (active != null) {
        await attachUser(active);
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> attachUser(UserAccount user) async {
    _currentUser = user;
    _userName = user.name;
    _selectedClass = user.selectedClass;
    _careerGoal = user.goal;
    _resetInMemoryProgress();

    final raw = await AuthService.loadUserData(user.email);
    if (raw != null && raw.isNotEmpty) {
      _hydrateFromJson(raw);
    }
    _currentTabIndex = 0;
    notifyListeners();
    await _save();
  }

  Future<void> signOut() async {
    await _save();
    await AuthService.signOut();
    _currentUser = null;
    _resetInMemoryProgress();
    _currentTabIndex = 0;
    notifyListeners();
  }

  void _resetInMemoryProgress() {
    _xp = 0;
    _todayMinutes = 0;
    _streakDays = 1;
    _weeklyMinutes = [0, 0, 0, 0, 0, 0, 0];
    _lastTopicTitle = null;
    _completedLessons.clear();
    _completedTopics.clear();
    _bookmarkedLessons.clear();
    _solvedProblems.clear();
    _solvedLeetCode.clear();
    _submissions.clear();
    _completedProjects.clear();
    _completedDailyTasks.clear();
    _bestQuizScores.clear();
    _weakTopics.clear();
    _flashcardMastery.clear();
    _customSkills.clear();
    _chatMessages.clear();
    _seedWelcomeChat();
  }

  void _hydrateFromJson(String raw) {
    try {
      final m = jsonDecode(raw) as Map<String, dynamic>;
      _isDarkMode = (m['isDarkMode'] as bool?) ?? true;
      _selectedClass = (m['selectedClass'] as String?) ?? _selectedClass;
      _learnerTrack = (m['learnerTrack'] as String?) ?? _learnerTrack;
      _careerGoal = (m['careerGoal'] as String?) ?? _careerGoal;
      _dailyGoalMinutes = (m['dailyGoalMinutes'] as int?) ?? 30;
      _todayMinutes = (m['todayMinutes'] as int?) ?? 0;
      _streakDays = (m['streakDays'] as int?) ?? 1;
      _xp = (m['xp'] as int?) ?? 0;
      _apiProvider = (m['apiProvider'] as String?) ?? 'gemini';
      _apiKey = (m['apiKey'] as String?) ?? '';
      _lastTopicTitle = m['lastTopicTitle'] as String?;

      if (m['weeklyMinutes'] is List) {
        _weeklyMinutes = (m['weeklyMinutes'] as List).map((e) => (e as num).toInt()).toList();
      }
      _replaceSet(_completedLessons, m['completedLessons']);
      _replaceSet(_completedTopics, m['completedTopics']);
      _replaceSet(_bookmarkedLessons, m['bookmarkedLessons']);
      _replaceSet(_solvedProblems, m['solvedProblems']);
      _replaceSet(_solvedLeetCode, m['solvedLeetCode']);
      _replaceSet(_completedProjects, m['completedProjects']);
      _replaceSet(_completedDailyTasks, m['completedDailyTasks']);
      _replaceSet(_weakTopics, m['weakTopics']);

      if (m['submissions'] is List) {
        _submissions
          ..clear()
          ..addAll((m['submissions'] as List)
              .map((e) => CodeSubmission.fromJson(e as Map<String, dynamic>)));
      }
      if (m['bestQuizScores'] is Map) {
        _bestQuizScores
          ..clear()
          ..addAll((m['bestQuizScores'] as Map)
              .map((k, v) => MapEntry(k.toString(), (v as num).toInt())));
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
    } catch (_) {}
  }

  void _replaceSet(Set<String> target, dynamic raw) {
    if (raw is List) {
      target
        ..clear()
        ..addAll(raw.map((e) => e.toString()));
    }
  }

  Future<void> _save() async {
    final user = _currentUser;
    if (user == null) return;
    await AuthService.saveUserData(user.email, exportJson());
  }

  String exportJson() {
    return jsonEncode({
      'userEmail': _currentUser?.email,
      'userName': userName,
      'isDarkMode': _isDarkMode,
      'selectedClass': _selectedClass,
      'learnerTrack': _learnerTrack,
      'careerGoal': _careerGoal,
      'dailyGoalMinutes': _dailyGoalMinutes,
      'todayMinutes': _todayMinutes,
      'streakDays': _streakDays,
      'xp': _xp,
      'apiProvider': _apiProvider,
      'apiKey': _apiKey,
      'lastTopicTitle': _lastTopicTitle,
      'weeklyMinutes': _weeklyMinutes,
      'completedLessons': _completedLessons.toList(),
      'completedTopics': _completedTopics.toList(),
      'bookmarkedLessons': _bookmarkedLessons.toList(),
      'solvedProblems': _solvedProblems.toList(),
      'solvedLeetCode': _solvedLeetCode.toList(),
      'submissions': _submissions.take(60).map((e) => e.toJson()).toList(),
      'completedProjects': _completedProjects.toList(),
      'completedDailyTasks': _completedDailyTasks.toList(),
      'weakTopics': _weakTopics.toList(),
      'bestQuizScores': _bestQuizScores,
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

  void setSelectedClass(String cls) {
    _selectedClass = cls;
    if (_currentUser != null) {
      final updated = UserAccount(
        email: _currentUser!.email,
        name: _currentUser!.name,
        selectedClass: cls,
        goal: _currentUser!.goal,
        passwordHash: _currentUser!.passwordHash,
        salt: _currentUser!.salt,
        isGuest: _currentUser!.isGuest,
        createdAt: _currentUser!.createdAt,
      );
      _currentUser = updated;
      AuthService.updateAccountMeta(updated);
    }
    notifyListeners();
    _save();
  }

  void toggleTopicCompleted(SyllabusTopic topic) {
    _lastTopicTitle = topic.title;
    if (_completedTopics.contains(topic.id)) {
      _completedTopics.remove(topic.id);
    } else {
      _completedTopics.add(topic.id);
      _xp += 40;
      _todayMinutes += topic.minutes;
      _weeklyMinutes[_weeklyMinutes.length - 1] += topic.minutes;
    }
    notifyListeners();
    _save();
  }

  void recordLeetCodeSubmission(CodeSubmission sub, int xpReward) {
    _submissions.insert(0, sub);
    if (sub.accepted && !_solvedLeetCode.contains(sub.problemId)) {
      _solvedLeetCode.add(sub.problemId);
      _xp += xpReward;
      _todayMinutes += 15;
      _weeklyMinutes[_weeklyMinutes.length - 1] += 15;
    }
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
    if (userName != null && userName.trim().isNotEmpty) _userName = userName.trim();
    if (learnerTrack != null) _learnerTrack = learnerTrack;
    if (careerGoal != null && careerGoal.trim().isNotEmpty) _careerGoal = careerGoal.trim();
    if (dailyGoalMinutes != null) _dailyGoalMinutes = dailyGoalMinutes.clamp(15, 180);
    if (_currentUser != null) {
      final updated = UserAccount(
        email: _currentUser!.email,
        name: _userName,
        selectedClass: _selectedClass,
        goal: _careerGoal,
        passwordHash: _currentUser!.passwordHash,
        salt: _currentUser!.salt,
        isGuest: _currentUser!.isGuest,
        createdAt: _currentUser!.createdAt,
      );
      _currentUser = updated;
      AuthService.updateAccountMeta(updated);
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

  Future<SkillWorkspaceData> buildLiveSkillWorkspace(String query) async {
    final trimmed = query.trim();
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
    final generated = SkillGenerator.generateForTopic(query.trim());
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
    if (scorePercent > prev) _bestQuizScores[skillId] = scorePercent;
    _weakTopics.addAll(missedTopics);
    _weakTopics.removeAll(masteredTopics);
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

  Future<void> sendTutorMessage(String text, {String mode = 'Explain Simply'}) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || _tutorBusy) return;
    final ctxSkill = tutorContextSkill;
    final history = _chatMessages
        .where((m) => m.id != 'welcome_v3')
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
      skillContext: ctxSkill.title,
      timestamp: DateTime.now(),
    ));
    _tutorBusy = true;
    notifyListeners();

    final reply = await TutorEngine.reply(
      prompt: trimmed,
      mode: mode,
      skillTitle: _selectedClass,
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
      skillContext: ctxSkill.title,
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
    _resetInMemoryProgress();
    notifyListeners();
    await _save();
  }
}
