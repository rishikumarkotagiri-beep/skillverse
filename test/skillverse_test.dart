import 'package:flutter_test/flutter_test.dart';
import 'package:skillverse/data/code_arena_data.dart';
import 'package:skillverse/main.dart';
import 'package:skillverse/services/code_evaluator.dart';
import 'package:skillverse/services/python_tracer.dart';
import 'package:skillverse/services/skill_generator.dart';
import 'package:skillverse/state/app_state.dart';

void main() {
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

  test('SkillGenerator creates complete workspace for any searched topic', () {
    final skill = SkillGenerator.generateForTopic('Kubernetes');
    expect(skill.isAiGenerated, true);
    expect(skill.title, 'Kubernetes');
    expect(skill.category, 'Testing & DevOps');
    expect(skill.modules.isNotEmpty, true);
    expect(skill.quizzes.isNotEmpty, true);
    expect(skill.projects.isNotEmpty, true);
    expect(skill.flashcards.isNotEmpty, true);
  });

  test('CodeEvaluator verifies Two Sum starter solution and rejects short code', () {
    final twoSum = CodeArenaData.problems.first;
    final ok = CodeEvaluator.evaluate(twoSum, twoSum.starterCode['Python']!);
    expect(ok.accepted, true);
    expect(ok.passedCount, twoSum.testCases.length);

    final bad = CodeEvaluator.evaluate(twoSum, 'pass');
    expect(bad.accepted, false);
  });

  testWidgets('SkillverseApp renders dashboard and switches bottom tabs', (tester) async {
    final state = AppState();
    await tester.pumpWidget(SkillverseApp(appState: state));
    await tester.pumpAndSettle();

    expect(find.text('SKILLVERSE'), findsOneWidget);
    expect(find.text('What do you want to master?'), findsOneWidget);

    await tester.tap(find.text('Learn'));
    await tester.pumpAndSettle();
    expect(find.text('Course Universe'), findsOneWidget);

    await tester.tap(find.text('Code'));
    await tester.pumpAndSettle();
    expect(find.text('CodeArena & Visualizer'), findsOneWidget);

    await tester.tap(find.text('AI Tutor'));
    await tester.pumpAndSettle();
    expect(find.text('AI Personal Tutor'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Profile & Growth'), findsOneWidget);
  });
}
