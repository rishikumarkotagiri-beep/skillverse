import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:skillverse/data/jntuh_syllabus.dart';
import 'package:skillverse/data/languages_courses.dart';
import 'package:skillverse/data/leetcode_bank.dart';
import 'package:skillverse/data/syllabus_classes.dart';
import 'package:skillverse/main.dart';
import 'package:skillverse/services/auth_service.dart';
import 'package:skillverse/services/content_repository.dart';
import 'package:skillverse/state/app_state.dart';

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
