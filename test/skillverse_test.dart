import 'package:flutter_test/flutter_test.dart';
import 'package:skillverse/data/code_arena_data.dart';
import 'package:skillverse/main.dart';
import 'package:skillverse/services/code_evaluator.dart';
import 'package:skillverse/services/live_code_runner.dart';
import 'package:skillverse/services/python_tracer.dart';
import 'package:skillverse/services/skill_generator.dart';
import 'package:skillverse/state/app_state.dart';

void main() {
  test('AppState v2 starts completely clean with zero fake progress', () {
    final state = AppState();
    expect(state.xp, 0);
    expect(state.completedLessons, isEmpty);
    expect(state.solvedProblems, isEmpty);
    expect(state.todayMinutes, 0);
    expect(state.onboarded, false);
  });

  test('LiveCodeRunner supports Python, JavaScript, Java, and C++', () {
    expect(LiveCodeRunner.compilers.keys, containsAll(['Python', 'JavaScript', 'Java', 'C++']));
  });

  test('PythonTracer traces loop accumulator and prints 60', () {
    const code = '''numbers = [10, 20, 30]
total = 0

for n in numbers:
    total += n

print(total)''';
    final trace = PythonTracer.trace(code);
    expect(trace.steps.isNotEmpty, true);
    expect(trace.steps.last.outputLines, ['60']);
    expect(trace.steps.last.variables['total'], '60');
  });

  test('SkillGenerator offline fallback creates valid structure', () {
    final skill = SkillGenerator.generateForTopic('Kubernetes');
    expect(skill.isAiGenerated, true);
    expect(skill.title, 'Kubernetes');
    expect(skill.modules.isNotEmpty, true);
  });

  test('CodeEvaluator verifies Two Sum starter solution and rejects short code', () {
    final twoSum = CodeArenaData.problems.first;
    final ok = CodeEvaluator.evaluate(twoSum, twoSum.starterCode['Python']!);
    expect(ok.accepted, true);
    expect(CodeEvaluator.evaluate(twoSum, 'pass').accepted, false);
  });

  testWidgets('SkillverseApp renders v2 live dashboard and switches all 5 tabs', (tester) async {
    final state = AppState();
    await tester.pumpWidget(SkillverseApp(appState: state));
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('SKILLVERSE LIVE'), findsOneWidget);
    expect(find.text('Learn ANYTHING Live'), findsOneWidget);

    await tester.tap(find.text('Learn'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Course Universe'), findsOneWidget);

    await tester.tap(find.text('Code'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('CodeArena & Live Sandbox'), findsOneWidget);

    await tester.tap(find.text('AI Tutor'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('AI Personal Tutor'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Profile & Growth'), findsOneWidget);
  });
}
