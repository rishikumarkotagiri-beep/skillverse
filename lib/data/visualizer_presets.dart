import '../models/skill_models.dart';

class VisualizerPresets {
  static const List<VisualizerPreset> presets = [
    VisualizerPreset(
      id: 'sum_list',
      title: 'Loop & Accumulator',
      subtitle: 'Python list iteration step-by-step',
      language: 'python',
      code: '''numbers = [10, 20, 30]
total = 0

for n in numbers:
    total += n

print(total)''',
      steps: [
        TraceStep(
          lineNumber: 1,
          variables: {'numbers': '[10, 20, 30]'},
          arrayValues: ['10', '20', '30'],
          phaseTitle: 'Initialize list',
          explanation: 'Create a list object holding three integers: 10, 20, and 30.',
        ),
        TraceStep(
          lineNumber: 2,
          variables: {'numbers': '[10, 20, 30]', 'total': '0'},
          arrayValues: ['10', '20', '30'],
          phaseTitle: 'Initialize accumulator',
          explanation: 'Start total at 0 before the loop begins adding elements.',
        ),
        TraceStep(
          lineNumber: 4,
          variables: {'numbers': '[10, 20, 30]', 'total': '0', 'n': '10'},
          arrayValues: ['10', '20', '30'],
          highlightIndexA: 0,
          phaseTitle: 'Iteration 1 — bind n',
          explanation: 'The for-loop picks index 0 and assigns n = 10.',
        ),
        TraceStep(
          lineNumber: 5,
          variables: {'numbers': '[10, 20, 30]', 'total': '10', 'n': '10'},
          arrayValues: ['10', '20', '30'],
          highlightIndexA: 0,
          phaseTitle: 'Iteration 1 — accumulate',
          explanation: 'total becomes 0 + 10 = 10.',
        ),
        TraceStep(
          lineNumber: 4,
          variables: {'numbers': '[10, 20, 30]', 'total': '10', 'n': '20'},
          arrayValues: ['10', '20', '30'],
          highlightIndexA: 1,
          phaseTitle: 'Iteration 2 — bind n',
          explanation: 'The for-loop moves to index 1 and assigns n = 20.',
        ),
        TraceStep(
          lineNumber: 5,
          variables: {'numbers': '[10, 20, 30]', 'total': '30', 'n': '20'},
          arrayValues: ['10', '20', '30'],
          highlightIndexA: 1,
          phaseTitle: 'Iteration 2 — accumulate',
          explanation: 'total becomes 10 + 20 = 30.',
        ),
        TraceStep(
          lineNumber: 4,
          variables: {'numbers': '[10, 20, 30]', 'total': '30', 'n': '30'},
          arrayValues: ['10', '20', '30'],
          highlightIndexA: 2,
          phaseTitle: 'Iteration 3 — bind n',
          explanation: 'The for-loop picks the final element at index 2: n = 30.',
        ),
        TraceStep(
          lineNumber: 5,
          variables: {'numbers': '[10, 20, 30]', 'total': '60', 'n': '30'},
          arrayValues: ['10', '20', '30'],
          highlightIndexA: 2,
          phaseTitle: 'Iteration 3 — accumulate',
          explanation: 'total becomes 30 + 30 = 60.',
        ),
        TraceStep(
          lineNumber: 7,
          variables: {'numbers': '[10, 20, 30]', 'total': '60', 'n': '30'},
          arrayValues: ['10', '20', '30'],
          outputLines: ['60'],
          phaseTitle: 'Print final result',
          explanation: 'Loop finishes! print(total) outputs 60 to the console.',
        ),
      ],
    ),
    VisualizerPreset(
      id: 'binary_search',
      title: 'Binary Search',
      subtitle: 'Watch low, mid & high converge in O(log n)',
      language: 'python',
      code: '''nums = [2, 5, 8, 12, 16, 23, 38]
target = 23
low, high = 0, len(nums) - 1

while low <= high:
    mid = (low + high) // 2
    if nums[mid] == target:
        print("Found at", mid)
        break
    elif nums[mid] < target:
        low = mid + 1
    else:
        high = mid - 1''',
      steps: [
        TraceStep(
          lineNumber: 3,
          variables: {'target': '23', 'low': '0', 'high': '6'},
          arrayValues: ['2', '5', '8', '12', '16', '23', '38'],
          highlightIndexA: 0,
          highlightIndexB: 6,
          phaseTitle: 'Set initial window',
          explanation: 'Search spans the entire sorted array from index 0 to 6.',
        ),
        TraceStep(
          lineNumber: 6,
          variables: {'target': '23', 'low': '0', 'high': '6', 'mid': '3'},
          arrayValues: ['2', '5', '8', '12', '16', '23', '38'],
          highlightIndexA: 0,
          highlightIndexB: 6,
          highlightMid: 3,
          phaseTitle: 'Check midpoint 3',
          explanation: 'mid = (0 + 6) // 2 = 3. nums[3] is 12, which is smaller than 23.',
        ),
        TraceStep(
          lineNumber: 11,
          variables: {'target': '23', 'low': '4', 'high': '6', 'mid': '3'},
          arrayValues: ['2', '5', '8', '12', '16', '23', '38'],
          highlightIndexA: 4,
          highlightIndexB: 6,
          phaseTitle: 'Discard left half',
          explanation: 'Since 12 < 23, advance low to mid + 1 (4). Half the array is gone!',
        ),
        TraceStep(
          lineNumber: 6,
          variables: {'target': '23', 'low': '4', 'high': '6', 'mid': '5'},
          arrayValues: ['2', '5', '8', '12', '16', '23', '38'],
          highlightIndexA: 4,
          highlightIndexB: 6,
          highlightMid: 5,
          phaseTitle: 'Check midpoint 5',
          explanation: 'mid = (4 + 6) // 2 = 5. nums[5] is 23 — EXACT MATCH!',
        ),
        TraceStep(
          lineNumber: 8,
          variables: {'target': '23', 'low': '4', 'high': '6', 'mid': '5'},
          arrayValues: ['2', '5', '8', '12', '16', '23', '38'],
          highlightMid: 5,
          outputLines: ['Found at 5'],
          phaseTitle: 'Target found!',
          explanation: 'Found 23 in just 2 comparisons instead of scanning all 7 items.',
        ),
      ],
    ),
    VisualizerPreset(
      id: 'recursion_stack',
      title: 'Recursion Call Stack',
      subtitle: 'Watch frames push and unwind: factorial(4)',
      language: 'python',
      code: '''def factorial(n):
    if n <= 1:
        return 1
    return n * factorial(n - 1)

result = factorial(4)
print(result)''',
      steps: [
        TraceStep(
          lineNumber: 6,
          variables: {'n': '4'},
          stackFrames: ['<module>', 'factorial(4)'],
          phaseTitle: 'Push factorial(4)',
          explanation: 'Main invokes factorial(4). Needs 4 * factorial(3).',
        ),
        TraceStep(
          lineNumber: 4,
          variables: {'n': '3'},
          stackFrames: ['<module>', 'factorial(4)', 'factorial(3)'],
          phaseTitle: 'Push factorial(3)',
          explanation: 'Pauses factorial(4) on stack; calls factorial(3).',
        ),
        TraceStep(
          lineNumber: 4,
          variables: {'n': '2'},
          stackFrames: ['<module>', 'factorial(4)', 'factorial(3)', 'factorial(2)'],
          phaseTitle: 'Push factorial(2)',
          explanation: 'Pauses factorial(3) on stack; calls factorial(2).',
        ),
        TraceStep(
          lineNumber: 3,
          variables: {'n': '1'},
          stackFrames: ['<module>', 'factorial(4)', 'factorial(3)', 'factorial(2)', 'factorial(1)'],
          phaseTitle: 'Base case reached!',
          explanation: 'n <= 1 is True! factorial(1) returns 1 and begins unwinding.',
        ),
        TraceStep(
          lineNumber: 4,
          variables: {'n': '2', 'return': '2 * 1 = 2'},
          stackFrames: ['<module>', 'factorial(4)', 'factorial(3)', 'factorial(2)'],
          phaseTitle: 'Unwind → 2',
          explanation: 'factorial(2) multiplies 2 * 1 and returns 2.',
        ),
        TraceStep(
          lineNumber: 4,
          variables: {'n': '3', 'return': '3 * 2 = 6'},
          stackFrames: ['<module>', 'factorial(4)', 'factorial(3)'],
          phaseTitle: 'Unwind → 6',
          explanation: 'factorial(3) multiplies 3 * 2 and returns 6.',
        ),
        TraceStep(
          lineNumber: 7,
          variables: {'result': '24'},
          stackFrames: ['<module>'],
          outputLines: ['24'],
          phaseTitle: 'Complete!',
          explanation: 'factorial(4) returns 4 * 6 = 24. Stack clears cleanly.',
        ),
      ],
    ),
    VisualizerPreset(
      id: 'two_sum_map',
      title: 'Two Sum Hash Map',
      subtitle: 'O(n) complement lookup trace',
      language: 'python',
      code: '''nums = [2, 7, 11, 15]
target = 9
seen = {}

for i, n in enumerate(nums):
    comp = target - n
    if comp in seen:
        print([seen[comp], i])
        break
    seen[n] = i''',
      steps: [
        TraceStep(
          lineNumber: 3,
          variables: {'target': '9', 'seen': '{}'},
          arrayValues: ['2', '7', '11', '15'],
          phaseTitle: 'Prepare hash map',
          explanation: 'Empty dictionary seen will map value → index for O(1) lookup.',
        ),
        TraceStep(
          lineNumber: 6,
          variables: {'i': '0', 'n': '2', 'comp': '7', 'seen': '{}'},
          arrayValues: ['2', '7', '11', '15'],
          highlightIndexA: 0,
          phaseTitle: 'Check index 0 (2)',
          explanation: 'Need complement 9 - 2 = 7. Not in seen yet.',
        ),
        TraceStep(
          lineNumber: 10,
          variables: {'i': '0', 'n': '2', 'seen': '{2: 0}'},
          arrayValues: ['2', '7', '11', '15'],
          highlightIndexA: 0,
          phaseTitle: 'Store {2: 0}',
          explanation: 'Remember that value 2 lives at index 0.',
        ),
        TraceStep(
          lineNumber: 8,
          variables: {'i': '1', 'n': '7', 'comp': '2', 'seen': '{2: 0}'},
          arrayValues: ['2', '7', '11', '15'],
          highlightIndexA: 0,
          highlightIndexB: 1,
          outputLines: ['[0, 1]'],
          phaseTitle: 'Complement hit!',
          explanation: 'For n=7, complement 2 IS in seen at index 0! Print [0, 1].',
        ),
      ],
    ),
    VisualizerPreset(
      id: 'sql_pipeline',
      title: 'SQL Execution Pipeline',
      subtitle: 'Logical row filtering from FROM to ORDER BY',
      language: 'sql',
      code: '''SELECT track, COUNT(*) AS total
FROM learners
WHERE active = 1
GROUP BY track
HAVING COUNT(*) >= 2
ORDER BY total DESC;''',
      steps: [
        TraceStep(
          lineNumber: 2,
          variables: {'stage': 'FROM learners', 'rows': '6 rows'},
          arrayValues: ['Py✓', 'Py✓', 'SQL✓', 'AI✗', 'SQL✓', 'Py✗'],
          phaseTitle: '1. Load base table',
          explanation: 'SQL reads all 6 rows from learners before checking SELECT.',
        ),
        TraceStep(
          lineNumber: 3,
          variables: {'stage': 'WHERE active = 1', 'rows': '4 rows'},
          arrayValues: ['Py✓', 'Py✓', 'SQL✓', 'SQL✓'],
          phaseTitle: '2. Filter rows',
          explanation: 'Inactive rows (AI✗, Py✗) are dropped right away.',
        ),
        TraceStep(
          lineNumber: 4,
          variables: {'stage': 'GROUP BY track', 'groups': '{Py:2, SQL:2}'},
          arrayValues: ['Py: 2', 'SQL: 2'],
          phaseTitle: '3. Group buckets',
          explanation: 'Matching rows aggregate into one bucket per track.',
        ),
        TraceStep(
          lineNumber: 5,
          variables: {'stage': 'HAVING COUNT(*) >= 2', 'kept': '2 groups'},
          arrayValues: ['Py: 2', 'SQL: 2'],
          phaseTitle: '4. Filter groups',
          explanation: 'Both groups have at least 2 active learners, so both pass.',
        ),
        TraceStep(
          lineNumber: 1,
          variables: {'stage': 'SELECT + ORDER BY'},
          arrayValues: ['Py: 2', 'SQL: 2'],
          outputLines: ['Py  | 2', 'SQL | 2'],
          phaseTitle: '5. Project & sort output',
          explanation: 'Finally, SELECT projects columns and ORDER BY sorts them.',
        ),
      ],
    ),
  ];

  static VisualizerPreset byId(String id) {
    return presets.firstWhere(
      (p) => p.id == id,
      orElse: () => presets.first,
    );
  }
}
