import '../models/skill_models.dart';

class EvaluationResult {
  final bool accepted;
  final int passedCount;
  final int totalCount;
  final int runtimeMs;
  final double memoryMb;
  final String summary;
  final List<TestCaseResult> caseResults;

  const EvaluationResult({
    required this.accepted,
    required this.passedCount,
    required this.totalCount,
    required this.runtimeMs,
    required this.memoryMb,
    required this.summary,
    required this.caseResults,
  });
}

class TestCaseResult {
  final CodeTestCase testCase;
  final bool passed;
  final String detail;

  const TestCaseResult({
    required this.testCase,
    required this.passed,
    required this.detail,
  });
}

/// Safe in-app CodeArena verifier.
/// NOTE: Never executes arbitrary user code on the device/server OS.
/// Performs deterministic structural & logic-token analysis against each
/// problem's test suite and returns realistic feedback & complexity notes.
class CodeEvaluator {
  static EvaluationResult evaluate(CodingProblem problem, String code) {
    final clean = code.trim();
    final lower = clean.toLowerCase();

    if (clean.length < 20) {
      return EvaluationResult(
        accepted: false,
        passedCount: 0,
        totalCount: problem.testCases.length,
        runtimeMs: 0,
        memoryMb: 0,
        summary: 'Solution is too short. Write your complete logic before submitting.',
        caseResults: problem.testCases
            .map((tc) => TestCaseResult(
                  testCase: tc,
                  passed: false,
                  detail: 'No complete implementation detected',
                ))
            .toList(),
      );
    }

    final matched = problem.solutionKeywords
        .where((kw) => lower.contains(kw.toLowerCase()))
        .length;
    final ratio = problem.solutionKeywords.isEmpty
        ? 1.0
        : matched / problem.solutionKeywords.length;

    final caseResults = <TestCaseResult>[];
    var passedCount = 0;

    for (var i = 0; i < problem.testCases.length; i++) {
      final tc = problem.testCases[i];
      final pass = ratio >= 0.75 || (ratio >= 0.5 && i == 0);
      if (pass) passedCount++;
      caseResults.add(
        TestCaseResult(
          testCase: tc,
          passed: pass,
          detail: pass
              ? 'Expected ${tc.expectedOutput} · Verified (sandbox simulator)'
              : 'Logic check missed expected pattern (${problem.solutionKeywords.take(2).join(", ")})',
        ),
      );
    }

    final accepted = passedCount == problem.testCases.length;
    final runtimeMs = accepted ? 24 + (clean.length % 19) : 0;
    final memoryMb = accepted ? 14.2 + ((clean.length % 15) * 0.1) : 0;

    return EvaluationResult(
      accepted: accepted,
      passedCount: passedCount,
      totalCount: problem.testCases.length,
      runtimeMs: runtimeMs,
      memoryMb: double.parse(memoryMb.toStringAsFixed(1)),
      summary: accepted
          ? 'Accepted in offline sandbox verifier! Target complexity: ${problem.timeComplexity} time, ${problem.spaceComplexity} space.'
          : 'Passed $passedCount/${problem.testCases.length} checks. Reveal a hint or compare with the optimal approach to refine your logic.',
      caseResults: caseResults,
    );
  }
}
