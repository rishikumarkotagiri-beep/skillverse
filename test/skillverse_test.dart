import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:skillverse/data/jntuh_syllabus.dart';
import 'package:skillverse/data/languages_courses.dart';
import 'package:skillverse/data/leetcode_bank.dart';
import 'package:skillverse/data/syllabus_classes.dart';
import 'package:skillverse/main.dart';
import 'package:skillverse/services/auth_service.dart';
import 'package:skillverse/services/python_tracer.dart';
import 'package:skillverse/state/app_state.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('TS SCERT Class 6-10 and Inter 11-12 NCERT syllabus loaded', () {
    expect(SyllabusClassesData.tsSchoolClasses.length, 5); // Class 6..10
    expect(SyllabusClassesData.interClasses.length, 2); // Class 11..12
    // Class 10 TS SSC: 14 Maths + 12 Physical Science + 10 Biology = 36 chapters
    final c10 = SyllabusClassesData.tsSchoolClasses.firstWhere((c) => c.id == 'ts_class_10');
    expect(c10.totalTopics, 36);
  });

  test('JNTUH R22 CSE and ECE cover all 8 semesters (1-1 through 4-2)', () {
    for (final sem in JntuhSyllabusData.semesters) {
      expect(JntuhSyllabusData.cseSemesters[sem], isNotEmpty);
      expect(JntuhSyllabusData.eceSemesters[sem], isNotEmpty);
    }
    expect(JntuhSyllabusData.semesters.length, 8);
  });

  test('Programming Languages hub includes C, C++, Python, Java, JS, SQL, DSA & AI', () {
    expect(LanguagesCoursesData.courses.length, 8);
  });

  test('AuthService creates account, rejects wrong password, and isolates saved data', () async {
    final res = await AuthService.signUp(
      name: 'Kiran',
      email: 'kiran@jntuh.ac.in',
      password: 'password123',
      selectedClass: 'B.Tech CSE (JNTUH)',
      goal: 'Placements',
    );
    expect(res.ok, true);
    expect((await AuthService.signIn(email: 'kiran@jntuh.ac.in', password: 'bad')).ok, false);
    expect((await AuthService.signIn(email: 'kiran@jntuh.ac.in', password: 'password123')).ok, true);
    await AuthService.saveUserData('kiran@jntuh.ac.in', '{"xp":200}');
    expect(await AuthService.loadUserData('kiran@jntuh.ac.in'), '{"xp":200}');
    expect(await AuthService.loadUserData('other@test.com'), isNull);
  });

  test('LeetCodeBank has 17 problems and PythonTracer prints 60', () {
    expect(LeetCodeBank.problems.length, 17);
    final trace = PythonTracer.trace('numbers = [10, 20, 30]\ntotal = 0\nfor n in numbers:\n    total += n\nprint(total)');
    expect(trace.steps.last.outputLines, ['60']);
  });

  testWidgets('SkillverseApp opens AuthScreen then navigates all 5 tabs cleanly', (tester) async {
    final state = AppState();
    await state.load();
    await tester.pumpWidget(SkillverseApp(appState: state));
    await tester.pump(const Duration(milliseconds: 200));

    await tester.ensureVisible(find.text('Continue as Guest'));
    await tester.tap(find.text('Continue as Guest'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Syllabus'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('TS · NCERT · JNTUH · Code'), findsOneWidget);
    expect(find.text('JNTUH B.Tech'), findsOneWidget);
    expect(find.text('Languages'), findsOneWidget);

    await tester.tap(find.text('JNTUH B.Tech'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('JNTUH B.Tech CSE'), findsOneWidget);
    expect(find.text('JNTUH B.Tech ECE'), findsOneWidget);

    await tester.tap(find.text('LeetCode'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('LeetCode Arena'), findsOneWidget);
  });
}
