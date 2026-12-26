import '../models/skill_models.dart';

class SeedCatalog {
  static const List<SkillWorkspaceData> skills = [
    SkillWorkspaceData(
      id: 'python',
      title: 'Python Programming',
      category: 'Programming',
      level: 'Beginner → Advanced',
      tagline: 'Master core syntax, data structures, OOP, and real automation scripts.',
      iconKey: 'code',
      colorValue: 0xFF7C5CFC,
      estimatedHours: 40,
      prerequisites: [],
      defaultVisualizerId: 'sum_list',
      modules: [
        SkillModule(
          id: 'py_m1',
          title: 'Foundations & Data Types',
          description: 'Variables, numeric/string types, input/output, and dynamic typing.',
          lessons: [
            SkillLesson(
              id: 'py_l1',
              title: 'Variables, Memory & Dynamic Types',
              minutes: 15,
              summary: 'Understand how Python names point to objects rather than fixed memory boxes.',
              simpleExplanation:
                  'In Python, think of a variable like a sticky note placed on a value. You can write age = 21 without declaring int first. If you later write age = "twenty-one", Python simply moves the sticky note onto the new string object.',
              deepDive:
                  'Python is dynamically and strongly typed. Names live in a namespace dictionary and bind to heap-allocated PyObject references. Use type(x) to inspect the runtime class and id(x) to inspect identity. Strong typing means "5" + 5 raises a TypeError instead of silently coercing.',
              codeExample: '''name = "Aarav"
score = 92
accuracy = 0.875
is_active = True

print(f"{name}: {score} ({accuracy:.1%})")
print(type(score), type(accuracy))''',
              keyTakeaways: [
                'Variables bind references to objects — no explicit type keyword required.',
                'Python is strongly typed: mixing str and int fails loudly.',
                'f-strings provide clean, fast formatting with inline expressions.',
              ],
              interviewTip: 'Be ready to explain mutable (list, dict, set) vs immutable (int, str, tuple) objects and how variable reassignment differs from in-place mutation.',
            ),
            SkillLesson(
              id: 'py_l2',
              title: 'Control Flow & Loops',
              minutes: 20,
              summary: 'Guide program decisions with if/elif/else, for loops, and while loops.',
              simpleExplanation:
                  'Conditionals let your code choose a path like a traffic signal. Loops repeat an action cleanly without copy-pasting lines — a for loop walks through items in order, while a while loop runs until a condition turns false.',
              deepDive:
                  'Use enumerate(seq) when you need both index and value, and zip(a, b) to walk sequences in parallel. Python loops also support break, continue, and an optional else clause that executes only if no break was hit.',
              codeExample: '''numbers = [10, 20, 30, 40]
total = 0

for idx, n in enumerate(numbers):
    total += n
    print(f"Step {idx}: total = {total}")

print("Final:", total)''',
              keyTakeaways: [
                'Indentation defines scope in Python — use 4 spaces consistently.',
                'Prefer iterating directly over items or using enumerate() over range(len()).',
                'Guard while loops with a guaranteed termination condition.',
              ],
              interviewTip: 'Watch for off-by-one errors in range(start, stop), because stop is always exclusive.',
            ),
          ],
        ),
        SkillModule(
          id: 'py_m2',
          title: 'Functions, Collections & OOP',
          description: 'Write reusable functions, master lists/dicts, and model real systems with classes.',
          lessons: [
            SkillLesson(
              id: 'py_l3',
              title: 'Functions, Parameters & Return Values',
              minutes: 25,
              summary: 'Build clean, testable building blocks with default args and type hints.',
              simpleExplanation:
                  'A function is a mini-machine: you feed inputs in (parameters), it performs a focused job, and hands back an output (return). That way you write logic once and reuse it everywhere.',
              deepDive:
                  'Avoid mutable default arguments (def f(items=[]):) because default objects are evaluated once at function definition time, not per call. Use None as a sentinel instead. Type annotations improve readability and static checks via mypy/pyright.',
              codeExample: '''def calculate_mastery(correct: int, total: int) -> float:
    if total == 0:
        return 0.0
    return round((correct / total) * 100, 1)

print(calculate_mastery(17, 20))  # 85.0''',
              keyTakeaways: [
                'One function should do one clear job.',
                'Use default=None instead of mutable defaults like [] or {}.',
                'Always handle edge cases like zero division or empty inputs.',
              ],
              interviewTip: 'Explain *args (positional tuple) and **kwargs (keyword dict) and why mutable default arguments are a classic Python trap.',
            ),
            SkillLesson(
              id: 'py_l4',
              title: 'Dictionaries, Sets & Comprehensions',
              minutes: 22,
              summary: 'Achieve O(1) lookups and express transformations cleanly.',
              simpleExplanation:
                  'A dictionary works like a phonebook — look up a value instantly by its key instead of scanning a whole list. A set stores unique values with lightning-fast membership checks.',
              deepDive:
                  'Dicts and sets use hash tables, giving average O(1) lookup, insert, and delete. List and dict comprehensions compile tightly in CPython and communicate intent cleanly when kept to 1–2 simple expressions.',
              codeExample: '''scores = [45, 78, 92, 61, 88, 78]
passed = [s for s in scores if s >= 60]
unique_scores = set(passed)

freq = {}
for s in scores:
    freq[s] = freq.get(s, 0) + 1

print(passed, unique_scores, freq)''',
              keyTakeaways: [
                'Use dict.get(key, default) to avoid KeyError.',
                'Use sets for deduplication and fast "x in s" membership checks.',
                'Comprehensions shine for simple map/filter pipelines.',
              ],
              interviewTip: 'Hash tables power solutions to Two Sum, Anagrams, Frequency Counters, and Caching problems.',
            ),
          ],
        ),
        SkillModule(
          id: 'py_m3',
          title: 'Object-Oriented Design',
          description: 'Classes, encapsulation, dataclasses, and clean Pythonic interfaces.',
          lessons: [
            SkillLesson(
              id: 'py_l5',
              title: 'Classes, __init__ & Dataclasses',
              minutes: 28,
              summary: 'Bundle data and behavior cleanly for maintainable applications.',
              simpleExplanation:
                  'A class is a blueprint (like a Learner card template), and an object is a real instance built from that blueprint (like your own profile).',
              deepDive:
                  'Prefer @dataclass for data-heavy models because it auto-generates __init__, __repr__, and __eq__. Keep methods cohesive and rely on composition over deep inheritance hierarchies.',
              codeExample: '''from dataclasses import dataclass

@dataclass
class Learner:
    name: str
    xp: int = 0

    def award(self, points: int) -> None:
        self.xp += points

u = Learner("Rishi")
u.award(150)
print(u)''',
              keyTakeaways: [
                'self refers to the current object instance.',
                'Dataclasses eliminate repetitive boilerplate.',
                'Favor composition ("has-a") over rigid inheritance ("is-a").',
              ],
              interviewTip: 'Know the difference between instance methods, @classmethod, and @staticmethod.',
            ),
          ],
        ),
      ],
      quizzes: [
        QuizQuestion(
          id: 'py_q1',
          topicTag: 'Data Types',
          question: 'Which Python data type is mutable (can be modified in place)?',
          options: ['tuple', 'str', 'list', 'int'],
          correctIndex: 2,
          explanation: 'Lists can be modified in place (append, pop, assign index). Tuples, strings, and ints are immutable.',
          difficulty: 'Easy',
        ),
        QuizQuestion(
          id: 'py_q2',
          topicTag: 'Functions',
          question: 'Why should you avoid `def add(item, items=[]):` in Python?',
          options: [
            'It causes a SyntaxError',
            'The default list is shared across every call',
            'Lists cannot be passed to functions',
            'It makes recursion impossible',
          ],
          correctIndex: 1,
          explanation: 'Default argument values are evaluated once when def runs, so every call without items reuses the exact same list object.',
          difficulty: 'Medium',
        ),
        QuizQuestion(
          id: 'py_q3',
          topicTag: 'Collections',
          question: 'What is the average time complexity of checking `x in my_set`?',
          options: ['O(1)', 'O(log n)', 'O(n)', 'O(n log n)'],
          correctIndex: 0,
          explanation: 'Sets use hash tables internally, enabling constant average-time O(1) membership checks.',
          difficulty: 'Easy',
        ),
        QuizQuestion(
          id: 'py_q4',
          topicTag: 'Control Flow',
          question: 'What values does `range(1, 5)` produce?',
          options: ['1, 2, 3, 4, 5', '0, 1, 2, 3, 4', '1, 2, 3, 4', '2, 3, 4, 5'],
          correctIndex: 2,
          explanation: 'In Python, range(start, stop) includes start (1) and excludes stop (5).',
          difficulty: 'Easy',
        ),
      ],
      videos: [
        SkillVideoResource(
          title: 'Python Full Course for Beginners',
          channel: 'freeCodeCamp',
          duration: '4h 26m',
          url: 'https://www.youtube.com/results?search_query=freecodecamp+python+full+course',
          summary: 'Complete end-to-end walkthrough from variables and loops to classes and projects.',
          chapterNotes: [
            '00:00 — Setup, Variables & Data Types',
            '01:12 — Functions, Return Statements & If Conditions',
            '02:40 — Dictionaries, Loops & Error Handling',
          ],
        ),
        SkillVideoResource(
          title: 'Python Lists, Dicts & Comprehensions Visually',
          channel: 'Corey Schafer',
          duration: '28m',
          url: 'https://www.youtube.com/results?search_query=corey+schafer+python+comprehensions',
          summary: 'Clear mental models for writing concise, Pythonic collection pipelines.',
          chapterNotes: [
            '00:00 — Loop vs Comprehension',
            '11:30 — Filtering with conditions',
            '19:00 — Dictionary & Set comprehensions',
          ],
        ),
      ],
      projects: [
        SkillProject(
          id: 'py_p1',
          title: 'Smart Expense Tracker CLI',
          level: 'Beginner',
          description: 'Track daily spending, group by category using dicts, and persist records to JSON.',
          estimatedTime: '3 hours',
          deliverables: [
            'Add/list/delete expenses with validation',
            'Monthly category summary report',
            'Save and reload data from expenses.json',
          ],
        ),
        SkillProject(
          id: 'py_p2',
          title: 'Automated Quiz & Flashcard Engine',
          level: 'Intermediate',
          description: 'Build a spaced-repetition terminal quiz app that adapts question frequency based on weak areas.',
          estimatedTime: '6 hours',
          deliverables: [
            'Parse question banks from JSON/CSV',
            'Track mastery score per topic tag',
            'Re-queue missed cards automatically',
          ],
        ),
      ],
      flashcards: [
        FlashcardItem(
          id: 'py_f1',
          front: 'What is the difference between `is` and `==` in Python?',
          back: '`==` checks value equality; `is` checks object identity (whether both names point to the exact same object in memory).',
          tag: 'Core',
        ),
        FlashcardItem(
          id: 'py_f2',
          front: 'When should you use `enumerate()`?',
          back: 'Whenever you need both the index and the item while iterating over a sequence cleanly.',
          tag: 'Loops',
        ),
        FlashcardItem(
          id: 'py_f3',
          front: 'Name 3 immutable built-in types.',
          back: 'int, float, str, tuple, bool, frozenset.',
          tag: 'Types',
        ),
      ],
    ),
    SkillWorkspaceData(
      id: 'dsa',
      title: 'Data Structures & Algorithms',
      category: 'Computer Science',
      level: 'Beginner → Hard',
      tagline: 'Think in patterns: arrays, hashing, two pointers, trees, graphs, and DP.',
      iconKey: 'account_tree',
      colorValue: 0xFF38BDF8,
      estimatedHours: 65,
      prerequisites: ['python'],
      defaultVisualizerId: 'binary_search',
      modules: [
        SkillModule(
          id: 'dsa_m1',
          title: 'Complexity & Core Patterns',
          description: 'Master Big-O analysis, hashing, and two-pointer techniques.',
          lessons: [
            SkillLesson(
              id: 'dsa_l1',
              title: 'Big-O Time & Space Intuition',
              minutes: 18,
              summary: 'Predict how your solution scales as input grows from 100 to 1,000,000.',
              simpleExplanation:
                  'Big-O doesn’t measure exact milliseconds — it measures how quickly the work grows when the input doubles. O(1) stays instant, O(log n) cuts work in half each step, O(n) scans once, and O(n²) gets slow fast.',
              deepDive:
                  'Always drop constants and lower-order terms when analyzing worst-case asymptotic bounds. Track both time complexity and auxiliary space complexity (excluding input storage).',
              codeExample: '''# O(log n) Binary Search
def binary_search(arr, target):
    low, high = 0, len(arr) - 1
    while low <= high:
        mid = (low + high) // 2
        if arr[mid] == target:
            return mid
        elif arr[mid] < target:
            low = mid + 1
        else:
            high = mid - 1
    return -1''',
              keyTakeaways: [
                'O(log n) shines on sorted search spaces.',
                'Trading O(n) memory (hash map) often cuts O(n²) down to O(n).',
                'Write down constraints first: n ≤ 10⁵ hints at O(n) or O(n log n).',
              ],
              interviewTip: 'Always state time and space complexity out loud before coding and again after testing edge cases.',
            ),
            SkillLesson(
              id: 'dsa_l2',
              title: 'Sliding Window & Two Pointers',
              minutes: 24,
              summary: 'Solve subarray, string, and sorted-pair problems in a single linear pass.',
              simpleExplanation:
                  'Instead of checking every pair with nested loops, place two fingers on the array and slide them smartly based on the rule. Each element is visited at most twice — instant speedup!',
              deepDive:
                  'Opposite-ends two pointers solve sorted Two Sum, container area, and palindrome checks. Variable sliding windows maintain an invariant with a hash map or counter to find longest/shortest substrings in O(n).',
              codeExample: '''def is_palindrome(s: str) -> bool:
    left, right = 0, len(s) - 1
    while left < right:
        if s[left] != s[right]:
            return False
        left += 1
        right -= 1
    return True''',
              keyTakeaways: [
                'Two pointers shrink O(n²) brute force to O(n) time, O(1) space.',
                'Maintain the window invariant clearly on expand and shrink steps.',
              ],
              interviewTip: 'Ask whether the input is sorted or if elements are non-negative — those clues immediately reveal Two Pointers / Sliding Window.',
            ),
          ],
        ),
        SkillModule(
          id: 'dsa_m2',
          title: 'Stacks, Recursion & Trees',
          description: 'Model nested state, call stacks, and hierarchical traversals.',
          lessons: [
            SkillLesson(
              id: 'dsa_l3',
              title: 'Recursion & Call Stack Mechanics',
              minutes: 25,
              summary: 'Trace recursive frames confidently with clear base cases.',
              simpleExplanation:
                  'Recursion breaks a big problem into a smaller copy of itself until it reaches a tiny answer you know instantly (the base case). Each call waits neatly on a stack of plates until its sub-call returns.',
              deepDive:
                  'Every recursive function needs a base case and strictly shrinking state. Watch stack depth limits (~1000 frames in CPython). Convert overlapping subproblems into memoization or bottom-up DP.',
              codeExample: '''def factorial(n: int) -> int:
    if n <= 1:
        return 1
    return n * factorial(n - 1)

print(factorial(4))  # 24''',
              keyTakeaways: [
                'Base case prevents infinite recursion / StackOverflow.',
                'Visualize each frame on the call stack to debug effortlessly.',
              ],
              interviewTip: 'Draw the recursion tree to spot duplicate subproblems — that’s how you discover Dynamic Programming.',
            ),
          ],
        ),
      ],
      quizzes: [
        QuizQuestion(
          id: 'dsa_q1',
          topicTag: 'Complexity',
          question: 'What is the worst-case time complexity of Binary Search on a sorted array of size n?',
          options: ['O(1)', 'O(log n)', 'O(n)', 'O(n log n)'],
          correctIndex: 1,
          explanation: 'Binary search halves the remaining search interval on every comparison, yielding O(log n).',
        ),
        QuizQuestion(
          id: 'dsa_q2',
          topicTag: 'Stacks',
          question: 'Which data structure is best suited for checking balanced parentheses `({[]})`?',
          options: ['Queue', 'Stack', 'Max Heap', 'Linked List'],
          correctIndex: 1,
          explanation: 'LIFO (Last-In, First-Out) stacks always expose the most recently opened unmatched bracket.',
        ),
        QuizQuestion(
          id: 'dsa_q3',
          topicTag: 'Hashing',
          question: 'How does the optimal Two Sum solution achieve O(n) time?',
          options: [
            'Sorting the array twice',
            'Storing seen values in a hash map to look up complements in O(1)',
            'Using nested for loops',
            'Binary search on an unsorted array',
          ],
          correctIndex: 1,
          explanation: 'For each number x, check if (target - x) is already in the hash map in O(1) average time.',
        ),
      ],
      videos: [
        SkillVideoResource(
          title: 'Big-O & Core Interview Patterns',
          channel: 'NeetCode',
          duration: '36m',
          url: 'https://www.youtube.com/results?search_query=neetcode+dsa+patterns',
          summary: 'Visual breakdown of the 10 patterns that unlock 80% of coding interviews.',
          chapterNotes: [
            '00:00 — Arrays & Hashing',
            '12:15 — Two Pointers & Sliding Window',
            '24:00 — Stacks, Trees & BFS/DFS',
          ],
        ),
      ],
      projects: [
        SkillProject(
          id: 'dsa_p1',
          title: 'Interactive Pathfinding Visualizer',
          level: 'Intermediate',
          description: 'Build a grid simulator comparing BFS, DFS, and Dijkstra shortest paths.',
          estimatedTime: '8 hours',
          deliverables: ['Grid editor with walls', 'Animated frontier exploration', 'Step count comparison'],
        ),
      ],
      flashcards: [
        FlashcardItem(
          id: 'dsa_f1',
          front: 'BFS vs DFS: which guarantees shortest path in an unweighted graph?',
          back: 'BFS (Breadth-First Search), because it explores nodes layer by layer in distance order.',
          tag: 'Graphs',
        ),
        FlashcardItem(
          id: 'dsa_f2',
          front: 'Two conditions required for Dynamic Programming?',
          back: '1) Overlapping subproblems, 2) Optimal substructure.',
          tag: 'DP',
        ),
      ],
    ),
    SkillWorkspaceData(
      id: 'sql',
      title: 'SQL & Databases',
      category: 'Data & Backend',
      level: 'Beginner → Advanced',
      tagline: 'Query relational data, master joins, aggregations, indexing, and window functions.',
      iconKey: 'storage',
      colorValue: 0xFF10B981,
      estimatedHours: 28,
      prerequisites: [],
      defaultVisualizerId: 'sql_pipeline',
      modules: [
        SkillModule(
          id: 'sql_m1',
          title: 'Queries, Filters & Joins',
          description: 'Read, join, filter, and group data like a data engineer.',
          lessons: [
            SkillLesson(
              id: 'sql_l1',
              title: 'SQL Logical Execution Order',
              minutes: 16,
              summary: 'Stop getting tripped up by WHERE vs HAVING — learn the exact order SQL runs.',
              simpleExplanation:
                  'Even though you write SELECT first, SQL actually starts with FROM (picking the table), filters rows with WHERE, bundles them with GROUP BY, filters groups with HAVING, then picks columns with SELECT and sorts with ORDER BY.',
              deepDive:
                  'Understanding logical execution explains why column aliases declared in SELECT cannot be referenced in WHERE (which runs earlier), and why aggregate functions belong in HAVING, not WHERE.',
              codeExample: '''SELECT track, COUNT(*) AS learners
FROM enrollments
WHERE active = 1
GROUP BY track
HAVING COUNT(*) >= 10
ORDER BY learners DESC;''',
              codeLanguage: 'sql',
              keyTakeaways: [
                'Execution order: FROM → WHERE → GROUP BY → HAVING → SELECT → ORDER BY → LIMIT.',
                'WHERE filters individual rows; HAVING filters aggregated groups.',
              ],
              interviewTip: 'This exact question appears in almost every SQL screening interview!',
            ),
            SkillLesson(
              id: 'sql_l2',
              title: 'INNER, LEFT & Self Joins',
              minutes: 22,
              summary: 'Combine normalized tables cleanly without accidentally dropping rows.',
              simpleExplanation:
                  'INNER JOIN keeps only matches found in both tables. LEFT JOIN keeps every row from the left table and fills unmatched right columns with NULL.',
              deepDive:
                  'Watch for unintended fan-out (Cartesian duplication) on one-to-many joins before calling SUM or COUNT. Filter the right table in the ON clause when preserving NULL rows in a LEFT JOIN.',
              codeExample: '''SELECT u.name, COUNT(s.id) AS solved_count
FROM users u
LEFT JOIN submissions s
  ON u.id = s.user_id AND s.status = 'Accepted'
GROUP BY u.id, u.name;''',
              codeLanguage: 'sql',
              keyTakeaways: [
                'Filter right-side tables inside ON to preserve unmatched LEFT JOIN rows.',
                'Always verify join cardinality (1:1, 1:N, M:N) before aggregating.',
              ],
              interviewTip: 'Know how to find users with ZERO activity using LEFT JOIN ... WHERE right.id IS NULL.',
            ),
          ],
        ),
      ],
      quizzes: [
        QuizQuestion(
          id: 'sql_q1',
          topicTag: 'Execution Order',
          question: 'Which clause filters groups created by GROUP BY?',
          options: ['WHERE', 'ORDER BY', 'HAVING', 'DISTINCT'],
          correctIndex: 2,
          explanation: 'HAVING runs after GROUP BY and filters aggregated groups, whereas WHERE filters raw rows beforehand.',
        ),
        QuizQuestion(
          id: 'sql_q2',
          topicTag: 'Joins',
          question: 'Which join returns all rows from the left table even when there is no match on the right?',
          options: ['INNER JOIN', 'LEFT JOIN', 'CROSS JOIN', 'NATURAL JOIN'],
          correctIndex: 1,
          explanation: 'LEFT JOIN preserves every row from the left table and returns NULLs for missing right-table matches.',
        ),
      ],
      videos: [
        SkillVideoResource(
          title: 'SQL Joins & Window Functions Crash Course',
          channel: 'Alex The Analyst',
          duration: '42m',
          url: 'https://www.youtube.com/results?search_query=sql+joins+window+functions+tutorial',
          summary: 'Practical hands-on queries using real analytics schemas.',
          chapterNotes: [
            '00:00 — INNER vs LEFT vs FULL OUTER JOIN',
            '19:00 — GROUP BY & HAVING patterns',
            '29:00 — ROW_NUMBER, RANK, LAG & LEAD',
          ],
        ),
      ],
      projects: [
        SkillProject(
          id: 'sql_p1',
          title: 'E-Commerce Analytics Schema & Queries',
          level: 'Beginner',
          description: 'Design normalized tables and write 12 KPI queries including retention cohorts.',
          estimatedTime: '4 hours',
          deliverables: ['ER diagram', 'DDL + seed script', 'Revenue & churn SQL dashboard queries'],
        ),
      ],
      flashcards: [
        FlashcardItem(
          id: 'sql_f1',
          front: 'Difference between RANK() and DENSE_RANK()?',
          back: 'On ties (e.g., 1, 1), RANK() skips to 3 while DENSE_RANK() continues cleanly to 2.',
          tag: 'Window',
        ),
      ],
    ),
    SkillWorkspaceData(
      id: 'ai_ml',
      title: 'AI & Machine Learning',
      category: 'AI & Data',
      level: 'Beginner → Advanced',
      tagline: 'Learn ML intuition, features, evaluation metrics, neural nets, and practical pipelines.',
      iconKey: 'psychology',
      colorValue: 0xFFEC4899,
      estimatedHours: 52,
      prerequisites: ['python', 'sql'],
      defaultVisualizerId: 'sum_list',
      modules: [
        SkillModule(
          id: 'ai_m1',
          title: 'Core ML Intuition',
          description: 'Supervised vs unsupervised learning, overfitting, and real evaluation metrics.',
          lessons: [
            SkillLesson(
              id: 'ai_l1',
              title: 'How Models Learn: Loss & Gradient Descent',
              minutes: 20,
              summary: 'Understand how algorithms improve predictions step by step.',
              simpleExplanation:
                  'Imagine walking down a foggy hill to find the lowest valley. You feel which direction slopes downward (the gradient) and take a small step (learning rate). That’s how ML models shrink prediction error!',
              deepDive:
                  'Training minimizes a loss function (MSE for regression, cross-entropy for classification) via iterative parameter updates θ ← θ - η∇L(θ). Split data into train/validation/test sets to detect overfitting early.',
              codeExample: '''# Tiny 1D gradient descent step
w = 0.0
lr = 0.1
for step in range(5):
    grad = 2 * (w - 4.0)  # d/dw of (w - 4)^2
    w = w - lr * grad
    print(f"step {step}: w = {w:.2f}")''',
              keyTakeaways: [
                'Overfitting happens when a model memorizes training noise instead of generalizing.',
                'Never evaluate accuracy on data the model trained on.',
                'For imbalanced classes, inspect Precision, Recall & F1 — not raw accuracy.',
              ],
              interviewTip: 'Be ready to explain the bias-variance tradeoff and why precision matters more than recall in spam filters (or vice versa in cancer screening).',
            ),
          ],
        ),
      ],
      quizzes: [
        QuizQuestion(
          id: 'ai_q1',
          topicTag: 'Evaluation',
          question: 'Why is raw accuracy misleading on a 99% negative fraud dataset?',
          options: [
            'Models cannot predict negative labels',
            'Predicting "not fraud" for every row still scores 99% accuracy while catching 0 fraud',
            'Accuracy only works for regression',
            'Precision is always 100%',
          ],
          correctIndex: 1,
          explanation: 'On imbalanced classes, Recall, Precision, F1, and PR-AUC reflect real detection quality far better than accuracy.',
        ),
      ],
      videos: [
        SkillVideoResource(
          title: 'Neural Networks & Gradient Descent Visually',
          channel: '3Blue1Brown',
          duration: '40m',
          url: 'https://www.youtube.com/results?search_query=3blue1brown+neural+networks',
          summary: 'Unmatched visual intuition for weights, activations, and backpropagation.',
          chapterNotes: [
            '00:00 — Layers & Weights',
            '18:00 — Cost Function landscape',
            '28:00 — Backpropagation intuitively',
          ],
        ),
      ],
      projects: [
        SkillProject(
          id: 'ai_p1',
          title: 'Student Score Predictor Pipeline',
          level: 'Beginner',
          description: 'Train a scikit-learn regression model with cross-validation and feature importance plots.',
          estimatedTime: '5 hours',
          deliverables: ['Clean train/test pipeline', 'Baseline vs tuned model metrics', 'Inference script'],
        ),
      ],
      flashcards: [
        FlashcardItem(
          id: 'ai_f1',
          front: 'What is overfitting?',
          back: 'When a model learns noise specific to training data, producing very low train error but high validation/test error.',
          tag: 'Fundamentals',
        ),
      ],
    ),
    SkillWorkspaceData(
      id: 'genai',
      title: 'GenAI & Agentic AI',
      category: 'AI & Data',
      level: 'Intermediate → Advanced',
      tagline: 'Prompt engineering, RAG pipelines, tool calling, evals, and autonomous multi-agent systems.',
      iconKey: 'auto_awesome',
      colorValue: 0xFFF59E0B,
      estimatedHours: 36,
      prerequisites: ['python', 'ai_ml'],
      defaultVisualizerId: 'recursion_stack',
      modules: [
        SkillModule(
          id: 'gen_m1',
          title: 'LLMs, RAG & Tool-Using Agents',
          description: 'Ground LLMs on real documents and build reliable agent loops.',
          lessons: [
            SkillLesson(
              id: 'gen_l1',
              title: 'RAG & Grounded Reasoning',
              minutes: 20,
              summary: 'Stop hallucinations by retrieving real evidence before generating answers.',
              simpleExplanation:
                  'Instead of asking an AI to answer from memory alone, RAG is like letting it take an open-book exam: first search your notes for the exact right paragraphs, then synthesize the answer citing those facts.',
              deepDive:
                  'A production RAG pipeline chunks documents with overlap, embeds chunks into a vector store, combines dense vector similarity with BM25 keyword search (hybrid retrieval), optionally reranks top-k candidates, and checks groundedness with evals.',
              codeExample: '''def build_rag_prompt(question: str, chunks: list[str]) -> str:
    context = "\\n---\\n".join(chunks)
    return f"""Answer strictly using the context below.
Context:
{context}

Question: {question}"""''',
              keyTakeaways: [
                'Chunk size + overlap strongly impact retrieval recall.',
                'Hybrid search (vector + keyword) beats pure vector search for exact identifiers.',
                'Always measure retrieval precision and answer faithfulness.',
              ],
              interviewTip: 'Explain how you debug a bad RAG answer: separate retrieval failures (wrong chunk) from generation failures (ignored chunk).',
            ),
          ],
        ),
      ],
      quizzes: [
        QuizQuestion(
          id: 'gen_q1',
          topicTag: 'RAG',
          question: 'What is the primary purpose of Retrieval-Augmented Generation (RAG)?',
          options: [
            'To make model weights smaller',
            'To ground answers in up-to-date, verifiable external context',
            'To replace databases entirely',
            'To eliminate tokens',
          ],
          correctIndex: 1,
          explanation: 'RAG retrieves relevant external documents at query time so the LLM answers accurately with current private/domain data.',
        ),
      ],
      videos: [
        SkillVideoResource(
          title: 'Building Reliable AI Agents & RAG',
          channel: 'DeepLearning.AI',
          duration: '34m',
          url: 'https://www.youtube.com/results?search_query=rag+agentic+ai+architecture+tutorial',
          summary: 'From single prompts to stateful tool-calling agent graphs with guardrails.',
          chapterNotes: [
            '00:00 — Tool calling basics',
            '14:00 — Hybrid RAG retrieval',
            '24:00 — Evaluation & guardrails',
          ],
        ),
      ],
      projects: [
        SkillProject(
          id: 'gen_p1',
          title: 'Document Study Copilot (PDF → Flashcards)',
          level: 'Intermediate',
          description: 'Ingest course notes, chunk & index them, and generate grounded summaries and quizzes.',
          estimatedTime: '6 hours',
          deliverables: ['Chunker + retriever', 'Grounded Q&A with citations', 'Automated quiz JSON exporter'],
        ),
      ],
      flashcards: [
        FlashcardItem(
          id: 'gen_f1',
          front: 'What makes an LLM workflow "agentic"?',
          back: 'It runs in a feedback loop: reasoning, choosing tools/actions, observing results, and adapting until the goal is achieved.',
          tag: 'Agents',
        ),
      ],
    ),
    SkillWorkspaceData(
      id: 'playwright',
      title: 'Playwright & Automation QA',
      category: 'Testing & DevOps',
      level: 'Beginner → Advanced',
      tagline: 'Automate reliable end-to-end web & API tests with zero flakiness.',
      iconKey: 'bug_report',
      colorValue: 0xFF22C55E,
      estimatedHours: 24,
      prerequisites: ['python'],
      defaultVisualizerId: 'sum_list',
      modules: [
        SkillModule(
          id: 'pw_m1',
          title: 'Reliable Locators & Auto-Waiting',
          description: 'Write tests that match how real users interact with your app.',
          lessons: [
            SkillLesson(
              id: 'pw_l1',
              title: 'Role Locators & Flake-Free Assertions',
              minutes: 18,
              summary: 'Stop using brittle XPaths and hardcoded sleep(5).',
              simpleExplanation:
                  'Playwright finds elements the way a user or screen reader does — by button name, label, or role. It also waits automatically until the element is visible and ready before clicking.',
              deepDive:
                  'Prefer getByRole, getByLabel, and getByTestId over CSS chains. Use web-first assertions like expect(locator).toBeVisible() which retry until timeout instead of failing instantly on async updates.',
              codeExample: '''# Python Playwright example
page.get_by_label("Email").fill("learner@skillverse.app")
page.get_by_role("button", name="Start Learning").click()
expect(page.get_by_text("Welcome back")).to_be_visible()''',
              keyTakeaways: [
                'Never add arbitrary sleep() calls — rely on web-first assertions.',
                'Role-based locators stay resilient during UI redesigns.',
                'Trace Viewer lets you time-travel debug failed CI tests.',
              ],
              interviewTip: 'Explain how Playwright isolates browser contexts for fast parallel execution without shared cookies.',
            ),
          ],
        ),
      ],
      quizzes: [
        QuizQuestion(
          id: 'pw_q1',
          topicTag: 'Locators',
          question: 'Which locator strategy is recommended first in Playwright for resilience?',
          options: [
            'Deep XPath //div[3]/span[2]',
            'get_by_role / get_by_label',
            'Hardcoded pixel coordinates',
            'Inline style selectors',
          ],
          correctIndex: 1,
          explanation: 'User-facing role and label locators stay stable through refactors and verify accessibility at the same time.',
        ),
      ],
      videos: [
        SkillVideoResource(
          title: 'Playwright End-to-End Testing Crash Course',
          channel: 'Playwright Official',
          duration: '30m',
          url: 'https://www.youtube.com/results?search_query=playwright+official+crash+course',
          summary: 'Setup, codegen, locators, fixtures, and CI trace debugging.',
          chapterNotes: ['00:00 — First test', '11:00 — Auto-waiting', '21:00 — Trace Viewer'],
        ),
      ],
      projects: [
        SkillProject(
          id: 'pw_p1',
          title: 'Login + Checkout E2E Test Suite',
          level: 'Intermediate',
          description: 'Build Page Object Model tests running across Chromium & mobile viewport in CI.',
          estimatedTime: '5 hours',
          deliverables: ['POM classes', 'API mock fixture', 'GitHub Actions report artifact'],
        ),
      ],
      flashcards: [
        FlashcardItem(
          id: 'pw_f1',
          front: 'Why are web-first assertions better than manual checks?',
          back: 'They automatically retry until the condition holds or timeout expires, eliminating race-condition flakiness.',
          tag: 'Best Practices',
        ),
      ],
    ),
    SkillWorkspaceData(
      id: 'java_js',
      title: 'JavaScript & React',
      category: 'Web Development',
      level: 'Beginner → Advanced',
      tagline: 'Build crisp, reactive UIs with modern ES2025 JavaScript, components, and state.',
      iconKey: 'web',
      colorValue: 0xFF60A5FA,
      estimatedHours: 45,
      prerequisites: [],
      defaultVisualizerId: 'two_sum_map',
      modules: [
        SkillModule(
          id: 'js_m1',
          title: 'Modern JS & React State',
          description: 'Async/await, immutable updates, hooks, and component architecture.',
          lessons: [
            SkillLesson(
              id: 'js_l1',
              title: 'Closures, Promises & async/await',
              minutes: 20,
              summary: 'Understand asynchronous JavaScript without callback hell.',
              simpleExplanation:
                  'A Promise is like a food-order buzzer: you keep doing other tasks, and it rings when your data arrives (or fails). async/await lets you write that flow like calm, top-to-bottom code.',
              deepDive:
                  'Always handle rejections with try/catch or explicit error boundaries. Use Promise.all() to run independent network requests concurrently instead of sequentially awaiting inside a loop.',
              codeExample: '''async function loadSkill(id) {
  try {
    const res = await fetch(`/api/skills/\${id}`);
    if (!res.ok) throw new Error("Failed");
    return await res.json();
  } catch (err) {
    return { error: err.message };
  }
}''',
              codeLanguage: 'javascript',
              keyTakeaways: [
                'Use Promise.all() for parallel independent fetches.',
                'React state updates must be immutable (return new arrays/objects).',
              ],
              interviewTip: 'Be ready to trace the JavaScript Event Loop order: call stack → microtasks (Promises) → macrotasks (setTimeout).',
            ),
          ],
        ),
      ],
      quizzes: [
        QuizQuestion(
          id: 'js_q1',
          topicTag: 'Event Loop',
          question: 'Which runs FIRST after the synchronous call stack clears?',
          options: ['setTimeout(..., 0)', 'Promise.then() microtask', 'Next animation frame', 'Network I/O'],
          correctIndex: 1,
          explanation: 'Microtasks (like resolved Promise callbacks) always drain before the next macrotask like setTimeout.',
        ),
      ],
      videos: [
        SkillVideoResource(
          title: 'React + Modern JavaScript Explained Visually',
          channel: 'Fireship / Web Dev',
          duration: '25m',
          url: 'https://www.youtube.com/results?search_query=react+hooks+async+await+tutorial',
          summary: 'Fast-paced refresher on components, hooks, rendering, and async flows.',
          chapterNotes: ['00:00 — State & Props', '10:00 — useEffect pitfalls', '18:00 — Async patterns'],
        ),
      ],
      projects: [
        SkillProject(
          id: 'js_p1',
          title: 'Habit & Study Streak Dashboard',
          level: 'Beginner',
          description: 'Interactive tracker with localStorage persistence, charts, and dark mode.',
          estimatedTime: '4 hours',
          deliverables: ['Responsive grid layout', 'Filterable cards', 'Persistent completion state'],
        ),
      ],
      flashcards: [
        FlashcardItem(
          id: 'js_f1',
          front: 'Why should React lists have stable `key` props?',
          back: 'Keys help React match items across renders during reconciliation so it updates the right DOM nodes efficiently.',
          tag: 'React',
        ),
      ],
    ),
    SkillWorkspaceData(
      id: 'physics',
      title: 'Physics — Laws of Motion',
      category: 'School & Science',
      level: 'Class 9–12 / JEE',
      tagline: 'Understand forces, Newton’s laws, free-body diagrams, and real-world mechanics visually.',
      iconKey: 'science',
      colorValue: 0xFFA855F7,
      estimatedHours: 18,
      prerequisites: [],
      defaultVisualizerId: 'sum_list',
      modules: [
        SkillModule(
          id: 'ph_m1',
          title: 'Newton’s Three Laws',
          description: 'Intuition, free-body diagrams, and problem-solving steps.',
          lessons: [
            SkillLesson(
              id: 'ph_l1',
              title: 'Newton’s Third Law: Action & Reaction',
              minutes: 14,
              summary: 'Why equal and opposite forces do NOT cancel each other out!',
              simpleExplanation:
                  'When you push a wall, the wall pushes back on your hand with the exact same force in the opposite direction. They never cancel out because they act on TWO DIFFERENT objects — one on the wall, one on your hand!',
              deepDive:
                  'Formally: F_AB = -F_BA. Action-reaction pairs always share the same nature (both gravitational, both contact/normal, etc.) and act simultaneously on distinct bodies. Draw separate free-body diagrams (FBDs) for each object to avoid classic exam traps.',
              codeExample: '''# Force calculator (F = m * a)
mass_kg = 5.0
accel_ms2 = 3.2
force_n = mass_kg * accel_ms2
reaction_n = -force_n
print(f"Action: {force_n} N, Reaction: {reaction_n} N")''',
              keyTakeaways: [
                'Action and reaction act on DIFFERENT bodies, so they never cancel in one FBD.',
                'Equal force causes greater acceleration on the smaller mass (a = F/m).',
              ],
              interviewTip: 'Classic exam trap: A book’s weight (Earth pulling book) and normal force (table pushing book) are NOT an action-reaction pair — both act on the book!',
            ),
          ],
        ),
      ],
      quizzes: [
        QuizQuestion(
          id: 'ph_q1',
          topicTag: 'Third Law',
          question: 'Why don’t action and reaction forces cancel each other out?',
          options: [
            'One is always slightly larger',
            'They act on two different objects',
            'Gravity cancels reaction force',
            'They happen at different times',
          ],
          correctIndex: 1,
          explanation: 'Forces can only cancel when acting on the SAME object. Action acts on object B while reaction acts on object A.',
        ),
      ],
      videos: [
        SkillVideoResource(
          title: 'Newton’s Laws Visually Explained',
          channel: 'Khan Academy',
          duration: '18m',
          url: 'https://www.youtube.com/results?search_query=khan+academy+newtons+third+law',
          summary: 'Crystal-clear animations of free-body diagrams and force pairs.',
          chapterNotes: ['00:00 — Inertia', '06:00 — F = ma', '12:00 — Action-Reaction pairs'],
        ),
      ],
      projects: [
        SkillProject(
          id: 'ph_p1',
          title: 'Projectile & Force Mini-Lab',
          level: 'Beginner',
          description: 'Model force, mass, and acceleration scenarios in Python and plot velocity vs time.',
          estimatedTime: '2 hours',
          deliverables: ['3 solved FBD diagrams', 'Simple motion simulation script'],
        ),
      ],
      flashcards: [
        FlashcardItem(
          id: 'ph_f1',
          front: 'What is the action-reaction pair to Earth pulling an apple down?',
          back: 'The apple pulling the Earth upward with an equal gravitational force!',
          tag: 'Mechanics',
        ),
      ],
    ),
  ];

  static const List<String> categories = [
    'All',
    'Programming',
    'Computer Science',
    'Data & Backend',
    'AI & Data',
    'Testing & DevOps',
    'Web Development',
    'School & Science',
  ];

  static const List<String> popularSearchChips = [
    'Python',
    'DSA',
    'SQL',
    'AI & ML',
    'GenAI',
    'Playwright',
    'JavaScript',
    'Physics',
    'System Design',
    'Kubernetes',
    'Java',
    'Cybersecurity',
  ];
}
