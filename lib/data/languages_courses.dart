import '../models/syllabus_models.dart';

/// Complete Programming Languages & Engineering Courses Hub:
/// C, C++, Python, Java, JavaScript/TypeScript, SQL, DSA & AI/ML.
class LanguagesCoursesData {
  static SyllabusChapter _ch(
    String id,
    int num,
    String title,
    String overview,
    String theory,
    String code, {
    String diagram = 'concept_flow',
    String? tip,
    List<String> points = const [],
    List<SyllabusQuizItem> quiz = const [],
  }) {
    return SyllabusChapter(
      id: id,
      number: num,
      title: title,
      overview: overview,
      topics: [
        SyllabusTopic(
          id: '${id}_t1',
          title: title,
          minutes: 12,
          summary: overview,
          theoryParagraphs: theory.split('\n\n'),
          formulaBox: code,
          keyPoints: points.isNotEmpty ? points : [overview],
          diagramKey: diagram,
          diagramCaption: title,
          wikiLookupTitle: title,
          examTip: tip ?? 'Type and run this code in the LeetCode → Playground tab to build muscle memory!',
        ),
      ],
      quiz: quiz,
    );
  }

  static final List<SyllabusSubject> courses = [
    // ==================== C ====================
    SyllabusSubject(
      id: 'lang_c',
      name: 'C Programming',
      className: 'Core Systems Language',
      iconKey: 'code',
      colorValue: 0xFF60A5FA,
      description: 'Variables, loops, pointers, arrays, structs, dynamic memory & file handling.',
      chapters: [
        _ch('lc_c1', 1, 'Syntax, Types & Control Flow', 'printf/scanf, int/float/char, if-else, switch & loops.',
          'C is a fast, compiled procedural language created by Dennis Ritchie — the foundation of Linux, OS kernels, and JNTUH PPS (CS103ES).\n\nEvery C program starts execution inside `int main()`.',
          '#include <stdio.h>\nint main() {\n  int n = 5, sum = 0;\n  for (int i = 1; i <= n; i++) sum += i;\n  printf("Sum = %d\\n", sum);\n  return 0;\n}',
          diagram: 'array_memory',
          quiz: [const SyllabusQuizItem(question: 'Which format specifier prints an integer in C?', options: ['%s', '%d', '%c', '%f'], correctIndex: 1, explanation: '%d prints signed decimal integers.')]),
        _ch('lc_c2', 2, 'Pointers, Arrays & Strings', 'Memory addresses (&), dereference (*), pointer arithmetic & null-terminated strings.',
          'A pointer holds the exact memory address of another variable. Strings in C are character arrays ending with `\\0`.',
          'int x = 42;\nint *p = &x;\nprintf("%d\\n", *p); // 42',
          diagram: 'linked_list',
          tip: 'Never dereference an uninitialized or freed pointer (dangling pointer)!'),
        _ch('lc_c3', 3, 'Structs, Dynamic Memory & Files', 'struct, union, malloc/calloc/free & fopen/fclose.',
          'Use `malloc(size)` to allocate heap memory at runtime and ALWAYS pair every allocation with `free(ptr)` to prevent memory leaks.',
          'int *arr = (int*)malloc(5 * sizeof(int));\n// ... use arr ...\nfree(arr);'),
      ],
    ),

    // ==================== C++ ====================
    SyllabusSubject(
      id: 'lang_cpp',
      name: 'C++ & STL',
      className: 'OOP & Competitive Programming',
      iconKey: 'code',
      colorValue: 0xFF38BDF8,
      description: 'Classes, inheritance, polymorphism, references, STL vectors/maps & templates.',
      chapters: [
        _ch('lcpp_1', 1, 'OOP: Classes, Constructors & Inheritance', 'Encapsulation, abstraction, inheritance & virtual functions.',
          'C++ builds object-oriented design and zero-cost abstractions right on top of C.\n\nUse `virtual` methods for runtime polymorphism through base-class pointers.',
          'class Learner {\npublic:\n  string name;\n  int xp = 0;\n  void add(int p) { xp += p; }\n};'),
        _ch('lcpp_2', 2, 'STL Containers (vector, map, unordered_map, set)', 'Master C++ competitive programming power tools.',
          '`vector` gives dynamic O(1) amortized push_back. `unordered_map` provides average O(1) hash lookup, while `map` keeps keys sorted in O(log n).',
          'vector<int> v = {3, 1, 2};\nsort(v.begin(), v.end());\nunordered_map<int,int> freq;',
          diagram: 'hash_table'),
      ],
    ),

    // ==================== PYTHON ====================
    SyllabusSubject(
      id: 'lang_python',
      name: 'Python Mastery',
      className: 'Beginner → AI / Automation',
      iconKey: 'code',
      colorValue: 0xFF7C5CFC,
      description: 'Syntax, lists/dicts/sets, functions, OOP, decorators, async & data libraries.',
      chapters: [
        _ch('lpy_1', 1, 'Variables, Collections & Comprehensions', 'Lists, tuples, dicts, sets & clean Pythonic comprehensions.',
          'Python is dynamically yet strongly typed. Lists & dicts are mutable; tuples & strings are immutable.',
          'nums = [1, 2, 3, 4]\nsquares = [x*x for x in nums if x % 2 == 0]\nprint(squares)  # [4, 16]',
          diagram: 'array_memory'),
        _ch('lpy_2', 2, 'Functions, Decorators & OOP', 'Type hints, *args/**kwargs, @dataclass & clean classes.',
          'Avoid mutable default arguments (`def f(x=[]):`) because defaults evaluate once at definition time.',
          'def greet(name: str, msg: str = "Hi") -> str:\n    return f"{msg}, {name}!"'),
        _ch('lpy_3', 3, 'Exceptions, Files & JSON APIs', 'try/except/finally, with open(...) & json module.',
          'Always use context managers (`with open(...) as f:`) so files close automatically even if exceptions fire.',
          'import json\ndata = json.loads(\'{"ok": true}\')\nprint(data["ok"])'),
      ],
    ),

    // ==================== JAVA ====================
    SyllabusSubject(
      id: 'lang_java',
      name: 'Java & OOP',
      className: 'Enterprise & JNTUH 2-1',
      iconKey: 'code',
      colorValue: 0xFFF59E0B,
      description: 'JVM, OOP principles, Interfaces, Collections, Exceptions, Streams & Threads.',
      chapters: [
        _ch('ljava_1', 1, 'JVM, JDK & Four Pillars of OOP', 'Encapsulation, Inheritance, Polymorphism & Abstraction.',
          'Java compiles source `.java` files into platform-independent bytecode `.class` executed by the JVM ("Write Once, Run Anywhere").',
          'public class Main {\n  public static void main(String[] args) {\n    System.out.println("Hello SKILLVERSE");\n  }\n}'),
        _ch('ljava_2', 2, 'Java Collections Framework', 'ArrayList, LinkedList, HashMap, HashSet, PriorityQueue & Deque.',
          'Use `HashMap` for O(1) lookup, `ArrayList` for fast random reads, and `ArrayDeque` instead of legacy `Stack`.',
          'Map<String, Integer> map = new HashMap<>();\nmap.put("DSA", 95);',
          diagram: 'hash_table'),
        _ch('ljava_3', 3, 'Multithreading & Streams API', 'Runnable, ExecutorService, synchronized & lambda pipelines.',
          'Java Streams let you write declarative filter/map/reduce transformations cleanly on collections.',
          'list.stream().filter(x -> x > 10).map(x -> x * 2).toList();'),
      ],
    ),

    // ==================== JS / TS ====================
    SyllabusSubject(
      id: 'lang_js',
      name: 'JavaScript & TypeScript',
      className: 'Web & React / Node.js',
      iconKey: 'web',
      colorValue: 0xFF38BDF8,
      description: 'ES6+, Closures, Promises, Event Loop, async/await & React state.',
      chapters: [
        _ch('ljs_1', 1, 'Event Loop, Promises & async/await', 'Call stack, microtasks vs macrotasks & concurrent Promise.all.',
          'JavaScript runs on a single thread using an Event Loop. Resolved Promise callbacks (microtasks) drain before `setTimeout` (macrotasks).',
          'const data = await Promise.all([fetch(u1), fetch(u2)]);',
          diagram: 'stack_queue'),
      ],
    ),

    // ==================== SQL ====================
    SyllabusSubject(
      id: 'lang_sql',
      name: 'SQL & Relational DB',
      className: 'Backend & Data Engineering',
      iconKey: 'storage',
      colorValue: 0xFF10B981,
      description: 'SELECT, Joins, GROUP BY/HAVING, CTEs, Window Functions & Normalization.',
      chapters: [
        _ch('lsql_1', 1, 'Execution Pipeline, Joins & Window Functions', 'FROM → WHERE → GROUP BY → HAVING → SELECT → ORDER BY.',
          'Understand logical execution order to never confuse WHERE (row filter) with HAVING (group filter).',
          'SELECT dept, COUNT(*)\nFROM emp WHERE active=1\nGROUP BY dept HAVING COUNT(*) >= 3;',
          diagram: 'sql_pipeline'),
      ],
    ),

    // ==================== DSA ====================
    SyllabusSubject(
      id: 'lang_dsa',
      name: 'DSA Complete Track',
      className: 'Placements & LeetCode',
      iconKey: 'account_tree',
      colorValue: 0xFFA855F7,
      description: 'Big-O, Arrays, Hashing, Linked Lists, Stacks/Queues, Trees, Graphs & DP.',
      chapters: [
        _ch('ldsa_1', 1, 'Big-O Growth & Core Interview Patterns', 'Two Pointers, Sliding Window, Binary Search, BFS/DFS & DP.',
          'Recognize the pattern before writing code: sorted → Binary Search / Two Pointers; pair/frequency → Hash Map; nested → Stack; shortest unweighted path → BFS.',
          'O(1) < O(log n) < O(n) < O(n log n) < O(n²) < O(2ⁿ)',
          diagram: 'bigo_curves'),
        _ch('ldsa_2', 2, 'Trees & Binary Search Trees', 'Inorder, Preorder, Postorder DFS & Level-order BFS.',
          'Inorder traversal of a valid BST yields sorted keys. Height of a balanced BST is O(log n).',
          'def inorder(node):\n  if not node: return\n  inorder(node.left)\n  print(node.val)\n  inorder(node.right)',
          diagram: 'binary_tree'),
      ],
    ),

    // ==================== AI / ML ====================
    SyllabusSubject(
      id: 'lang_ai',
      name: 'AI, ML & GenAI',
      className: 'Modern Engineering',
      iconKey: 'auto_awesome',
      colorValue: 0xFFEC4899,
      description: 'Regression, Gradient Descent, Neural Nets, Transformers, RAG & Agents.',
      chapters: [
        _ch('lai_1', 1, 'Machine Learning & Gradient Descent', 'Train/Val/Test split, overfitting & evaluation metrics.',
          'Models learn by adjusting weights opposite to the gradient of loss: w ← w − η∇L.',
          'w = w - lr * grad',
          diagram: 'bigo_curves'),
        _ch('lai_2', 2, 'RAG & Agentic AI Systems', 'Embeddings, hybrid search, tool calling & evals.',
          'Ground LLM outputs on retrieved verified evidence to prevent hallucinations.',
          'Prompt = System + Retrieved Chunks + User Question',
          diagram: 'concept_flow'),
      ],
    ),
  ];
}
