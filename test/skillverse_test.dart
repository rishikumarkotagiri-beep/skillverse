import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:skillverse/data/jntuh_syllabus.dart';
import 'package:skillverse/data/languages_courses.dart';
import 'package:skillverse/data/leetcode_bank.dart';
import 'package:skillverse/data/syllabus_classes.dart';
import 'package:skillverse/main.dart';
import 'package:skillverse/screens/topic_reader_screen.dart';
import 'package:skillverse/services/auth_service.dart';
import 'package:skillverse/services/content_repository.dart';
import 'package:skillverse/state/app_state.dart';
import 'package:skillverse/widgets/concept_diagram.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('ContentRepository loads 310+ coding problems and 600+ deep syllabus topics', () async {
    await ContentRepository.loadAll();
    expect(LeetCodeBank.problems.length, greaterThanOrEqualTo(300));
    expect(ContentRepository.totalDeepTopics, greaterThanOrEqualTo(600));
    // Verify Class 10 quadratic equations chapter has 4 rich subtopics
    final c10 = SyllabusClassesData.tsSchoolClasses.firstWhere((c) => c.id == 'ts_class_10');
    final quad = c10.subjects.first.chapters.firstWhere((c) => c.id == 'ts10_m5');
    expect(ContentRepository.topicsFor(quad).length, 4);
    expect(ContentRepository.topicsFor(quad).first.title, contains('Parabola'));
  });

  test('All diagram keys in syllabus_deep.json & leetcode_300.json are strictly verified (zero concept_flow)', () async {
    final sylRaw = jsonDecode(await rootBundle.loadString('assets/data/syllabus_deep.json')) as Map<String, dynamic>;
    final lcRaw = jsonDecode(await rootBundle.loadString('assets/data/leetcode_300.json')) as List;

    for (final entry in sylRaw.entries) {
      for (final rawTopic in (entry.value as List)) {
        final t = rawTopic as Map<String, dynamic>;
        final dk = t['diagramKey'] as String?;
        expect(dk, isNot('concept_flow'), reason: 'Generic concept_flow banned in ${entry.key}');
        if (dk != null) {
          expect(kVerifiedDiagramKeys.contains(dk), isTrue, reason: 'Unverified diagramKey "$dk" in ${entry.key}');
        }
      }
    }

    for (final rawProb in lcRaw) {
      final p = rawProb as Map<String, dynamic>;
      final dk = p['diagramKey'] as String?;
      expect(dk, isNot('concept_flow'));
      if (dk != null) {
        expect(kVerifiedDiagramKeys.contains(dk), isTrue, reason: 'Unverified LC diagramKey "$dk" on ${p['title']}');
      }
    }

    // Specific anti-regression checks for previously mismatched diagrams
    expect((sylRaw['c31_cn_u1'] as List)[0]['diagramKey'], 'osi_layers');
    expect((sylRaw['c31_cn_u1'] as List)[2]['diagramKey'], isNull); // CIDR subnetting
    expect((sylRaw['c41_cd_u1'] as List)[0]['diagramKey'], 'compiler_phases');
    expect((sylRaw['c22_os_u1'] as List)[0]['diagramKey'], 'cpu_scheduling');
    expect((sylRaw['c22_os_u1'] as List)[1]['diagramKey'], isNull); // Deadlocks
    expect((sylRaw['ts6_m1'] as List)[0]['diagramKey'], 'place_value');
    expect((sylRaw['ts10_p1'] as List)[0]['diagramKey'], 'mirror_concave');
    expect((sylRaw['e11_ph_u2'] as List)[0]['diagramKey'], isNull); // Lasers/Einstein coeff
    expect((sylRaw['e11_ph_u2'] as List)[1]['diagramKey'], 'optical_fiber');
  });

  test('All tracks loaded: TS 6-10, Inter 11-12, JNTUH CSE & ECE 8 sems, 8 languages', () {
    expect(SyllabusClassesData.tsSchoolClasses.length, 5);
    expect(SyllabusClassesData.interClasses.length, 2);
    for (final sem in JntuhSyllabusData.semesters) {
      expect(JntuhSyllabusData.cseSemesters[sem], isNotEmpty);
      expect(JntuhSyllabusData.eceSemesters[sem], isNotEmpty);
    }
    expect(LanguagesCoursesData.courses.length, 8);
  });

  test('AuthService creates account and isolates user data', () async {
    final res = await AuthService.signUp(
      name: 'Rishi',
      email: 'rishi@jntuh.ac.in',
      password: 'password123',
      selectedClass: 'B.Tech CSE (JNTUH)',
      goal: 'Placements',
    );
    expect(res.ok, true);
    await AuthService.saveUserData('rishi@jntuh.ac.in', '{"xp":350}');
    expect(await AuthService.loadUserData('rishi@jntuh.ac.in'), '{"xp":350}');
    expect(await AuthService.loadUserData('other@test.com'), isNull);
  });

  testWidgets('TopicReaderScreen shows analogy, common mistake & copyable formula cards', (tester) async {
    await ContentRepository.loadAll();
    final state = AppState();
    await state.load();
    final c10 = SyllabusClassesData.tsSchoolClasses.firstWhere((c) => c.id == 'ts_class_10');
    final maths = c10.subjects.first;
    final quad = maths.chapters.firstWhere((c) => c.id == 'ts10_m5');
    final topic = ContentRepository.topicsFor(quad).first;

    await tester.pumpWidget(
      MaterialApp(
        home: TopicReaderScreen(
          appState: state,
          subject: maths,
          chapter: quad,
          topic: topic,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));

    final listScrollable = find.byType(Scrollable).first;
    expect(find.text('Simple Analogy & Intuition'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Theory & Concept'), 250, scrollable: listScrollable);
    expect(find.text('Theory & Concept'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Copy'), 250, scrollable: listScrollable);
    expect(find.text('Copy'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Common Mistake to Avoid'), 300, scrollable: listScrollable);
    expect(find.text('Common Mistake to Avoid'), findsOneWidget);
  });

  testWidgets('AppShell renders laptop NavigationRail on wide 1200x800 viewport', (tester) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final state = AppState();
    await state.load();
    await tester.pumpWidget(SkillverseApp(appState: state));
    await tester.pump(const Duration(milliseconds: 200));

    await tester.ensureVisible(find.text('Continue as Guest'));
    await tester.tap(find.text('Continue as Guest'));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('LeetCodeHub displays 310+ tracker, 12-week heatmap & topic mastery', (tester) async {
    final state = AppState();
    await state.load();
    await tester.pumpWidget(SkillverseApp(appState: state));
    await tester.pump(const Duration(milliseconds: 200));

    await tester.ensureVisible(find.text('Continue as Guest'));
    await tester.tap(find.text('Continue as Guest'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('LeetCode'));
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('12-Week Coding Activity Heatmap'), findsOneWidget);
    expect(find.text('Topic Mastery Tracker (tap to filter)'), findsOneWidget);
  });
}
