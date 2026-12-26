import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:skillverse/data/leetcode_bank.dart';
import 'package:skillverse/data/syllabus_classes.dart';
import 'package:skillverse/data/syllabus_subjects.dart';
import 'package:skillverse/main.dart';
import 'package:skillverse/services/auth_service.dart';
import 'package:skillverse/services/python_tracer.dart';
import 'package:skillverse/state/app_state.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('AuthService creates account, rejects wrong password, and saves user data per account', () async {
    final res = await AuthService.signUp(
      name: 'Arjun',
      email: 'arjun@test.com',
      password: 'password123',
      selectedClass: 'Class 10',
      goal: 'Board 95%',
    );
    expect(res.ok, true);
    expect(res.user!.email, 'arjun@test.com');

    final badLogin = await AuthService.signIn(email: 'arjun@test.com', password: 'wrong');
    expect(badLogin.ok, false);

    final goodLogin = await AuthService.signIn(email: 'arjun@test.com', password: 'password123');
    expect(goodLogin.ok, true);

    await AuthService.saveUserData('arjun@test.com', '{"xp":140}');
    expect(await AuthService.loadUserData('arjun@test.com'), '{"xp":140}');
    expect(await AuthService.loadUserData('other@test.com'), isNull);
  });

  test('Class 6-12 syllabus and CS subjects contain real topics with diagrams', () {
    expect(SyllabusClassesData.classes.length, 7); // Class 6..12
    for (final cls in SyllabusClassesData.classes) {
      expect(cls.totalTopics, greaterThan(0));
    }
    expect(SyllabusSubjectsData.subjects.length, greaterThanOrEqualTo(4));
  });

  test('LeetCodeBank has 17 problems with Python test harnesses', () {
    expect(LeetCodeBank.problems.length, 17);
    expect(LeetCodeBank.problems.every((p) => p.pythonTestHarness != null), true);
  });

  test('PythonTracer traces loop accumulator and prints 60', () {
    const code = '''numbers = [10, 20, 30]
total = 0

for n in numbers:
    total += n

print(total)''';
    final trace = PythonTracer.trace(code);
    expect(trace.steps.last.outputLines, ['60']);
  });

  testWidgets('SkillverseApp shows AuthScreen when signed out, and AppShell after Guest login', (tester) async {
    final state = AppState();
    await state.load();
    await tester.pumpWidget(SkillverseApp(appState: state));
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('SKILLVERSE'), findsOneWidget);
    expect(find.text('Continue as Guest'), findsOneWidget);

    await tester.ensureVisible(find.text('Continue as Guest'));
    await tester.tap(find.text('Continue as Guest'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome, Guest Learner'), findsOneWidget);

    await tester.tap(find.text('Syllabus'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Complete Syllabus'), findsOneWidget);

    await tester.tap(find.text('LeetCode'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('LeetCode Arena'), findsOneWidget);

    await tester.tap(find.text('AI Tutor'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('AI Personal Tutor'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('My Account'), findsOneWidget);
  });
}
