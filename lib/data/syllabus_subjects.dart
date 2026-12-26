import '../models/syllabus_models.dart';

/// Complete Subject-wise Technical & Computer Science Syllabus
/// (DSA, Python, SQL, AI & ML, Web/JS, Playwright QA) with full theory,
/// vector diagrams, formulas, examples, and quizzes.
class SyllabusSubjectsData {
  static const List<SyllabusSubject> subjects = [
    SyllabusSubject(
      id: 'sub_dsa',
      name: 'Data Structures & Algorithms',
      className: 'CS & Interview Prep',
      iconKey: 'account_tree',
      colorValue: 0xFF38BDF8,
      description: 'Master Big-O, Arrays, Hashing, Linked Lists, Stacks, Queues, Trees & DP.',
      chapters: [
        SyllabusChapter(
          id: 'sub_dsa_ch1',
          number: 1,
          title: 'Big-O Complexity & Arrays',
          overview: 'Analyze scalability and master indexed contiguous storage.',
          topics: [
            SyllabusTopic(
              id: 'sub_dsa_t1',
              title: 'Time & Space Complexity Curves',
              summary: 'Compare O(1), O(log n), O(n), O(n log n) & O(n²) visually.',
              theoryParagraphs: [
                'Big-O describes the worst-case growth rate of operations as input size n grows toward infinity.',
                'Always drop constants and lower-order terms: 3n² + 50n + 8 simplifies cleanly to O(n²).',
                'For n ≤ 10⁵ in coding interviews, an O(n) or O(n log n) algorithm is required — O(n²) will time out.',
              ],
              keyPoints: [
                'O(1): Hash lookup, array index access.',
                'O(log n): Binary search on sorted space.',
                'O(n): Single loop / two pointers / sliding window.',
                'O(n²): Nested loops comparing every pair.',
              ],
              formulaBox: 'Fastest → Slowest:\nO(1) < O(log n) < O(n) < O(n log n) < O(n²) < O(2ⁿ)',
              workedExample: 'Trading O(n) extra memory for a Hash Map turns Two Sum from O(n²) nested loops into O(n) time.',
              diagramKey: 'bigo_curves',
              diagramCaption: 'Growth curves comparing O(1), O(log n), O(n), and O(n²) as n grows.',
              wikiLookupTitle: 'Big O notation',
            ),
            SyllabusTopic(
              id: 'sub_dsa_t2',
              title: 'Hash Tables — Constant Time Lookup',
              summary: 'How hash functions turn keys into instant bucket lookups.',
              theoryParagraphs: [
                'A hash table maps keys through a hash function into fixed array buckets, enabling average O(1) insert, lookup, and delete.',
                'Collisions occur when two keys land in the same bucket; implementations handle them via chaining (linked lists) or open addressing.',
              ],
              keyPoints: [
                'Power tool for frequency counts, anagrams, duplicates & caching.',
                'Use dict/set in Python, Map/Set in JavaScript, HashMap in Java.',
              ],
              formulaBox: 'index = hash(key) % bucket_count\nAverage Lookup = O(1), Worst = O(n)',
              workedExample: 'In Two Sum, store {value: index} so checking (target - num) takes O(1) time.',
              diagramKey: 'hash_table',
              diagramCaption: 'Hash map buckets linking keys directly to stored values in O(1).',
              wikiLookupTitle: 'Hash table',
            ),
          ],
          quiz: [
            SyllabusQuizItem(
              question: 'Which complexity grows FASTEST (worst performance) for large n?',
              options: ['O(log n)', 'O(n)', 'O(n log n)', 'O(n²)'],
              correctIndex: 3,
              explanation: 'Quadratic O(n²) explodes much faster than O(n log n) as n grows.',
            ),
          ],
        ),
        SyllabusChapter(
          id: 'sub_dsa_ch2',
          number: 2,
          title: 'Linked Lists, Stacks & Queues',
          overview: 'Pointer-based nodes, LIFO vs FIFO structures, and interview patterns.',
          topics: [
            SyllabusTopic(
              id: 'sub_dsa_t3',
              title: 'Singly Linked Lists & Fast/Slow Pointers',
              summary: 'Traverse, reverse, and detect cycles using next pointers.',
              theoryParagraphs: [
                'A linked list stores nodes scattered in memory; each node holds data and a reference to the next node.',
                'Inserting at head is O(1), while searching by index takes O(n) sequential traversal.',
                'Floyd’s tortoise-and-hare technique uses slow (+1) and fast (+2) pointers to detect cycles in O(1) space.',
              ],
              keyPoints: [
                'Always save `next_node = curr.next` before reversing a pointer!',
                'Use a dummy sentinel head node to simplify edge cases.',
              ],
              formulaBox: 'Reverse step:\nnxt = curr.next\ncurr.next = prev\nprev = curr; curr = nxt',
              workedExample: 'Detecting a cycle: if slow and fast ever point to the same node, a loop exists.',
              diagramKey: 'linked_list',
              diagramCaption: 'Nodes chained with next pointers ending at NULL.',
              wikiLookupTitle: 'Linked list',
            ),
            SyllabusTopic(
              id: 'sub_dsa_t4',
              title: 'Stack (LIFO) vs Queue (FIFO)',
              summary: 'Know when to pick last-in-first-out vs first-in-first-out.',
              theoryParagraphs: [
                'A Stack pushes and pops from the same top end (Last-In, First-Out) — ideal for undo history, call stacks, DFS, and matching brackets.',
                'A Queue enqueues at the rear and dequeues from the front (First-In, First-Out) — ideal for BFS level-order traversal and task scheduling.',
              ],
              keyPoints: [
                'Python: use list for stack, collections.deque for O(1) queue popleft().',
                'DFS uses Stack/Recursion; BFS uses Queue.',
              ],
              formulaBox: 'Stack: push/pop O(1) [LIFO]\nQueue: enqueue/dequeue O(1) [FIFO]',
              workedExample: 'Validating "({[]})" pushes openers and pops when each closing bracket matches top.',
              diagramKey: 'stack_queue',
              diagramCaption: 'Side-by-side comparison of Stack (LIFO) and Queue (FIFO).',
              wikiLookupTitle: 'Stack (abstract data type)',
            ),
          ],
        ),
        SyllabusChapter(
          id: 'sub_dsa_ch3',
          number: 3,
          title: 'Binary Trees & Traversals',
          overview: 'Hierarchical nodes, BST ordering, DFS (inorder/preorder/postorder) & BFS.',
          topics: [
            SyllabusTopic(
              id: 'sub_dsa_t5',
              title: 'Binary Search Tree (BST) Fundamentals',
              summary: 'Maintain left < root < right invariant for O(log n) balanced search.',
              theoryParagraphs: [
                'In a Binary Search Tree, every node in the left subtree is strictly smaller than the root, and every node in the right subtree is larger.',
                'Inorder traversal (Left → Root → Right) of a valid BST always visits keys in sorted ascending order.',
              ],
              keyPoints: [
                'Height of balanced BST is O(log n); skewed BST degrades to O(n).',
                'Recursion simplifies almost every tree problem: handle `if not node: return`.',
              ],
              formulaBox: 'Balanced Search: O(log n)\nInorder DFS: Left → Root → Right (Sorted!)',
              workedExample: 'Inverting a tree swaps node.left and node.right recursively at every node.',
              diagramKey: 'binary_tree',
              diagramCaption: 'Balanced Binary Search Tree showing root (8), subtrees, and leaf ordering.',
              wikiLookupTitle: 'Binary search tree',
            ),
          ],
        ),
      ],
    ),
    SyllabusSubject(
      id: 'sub_python',
      name: 'Python Mastery',
      className: 'Programming',
      iconKey: 'code',
      colorValue: 0xFF7C5CFC,
      description: 'Core syntax, data types, functions, OOP, comprehensions & automation.',
      chapters: [
        SyllabusChapter(
          id: 'sub_py_ch1',
          number: 1,
          title: 'Python Core & Collections',
          overview: 'Dynamic typing, lists, dicts, sets, tuples, and Pythonic idioms.',
          topics: [
            SyllabusTopic(
              id: 'sub_py_t1',
              title: 'Mutable vs Immutable Types & Memory',
              summary: 'Avoid subtle aliasing and default-argument bugs in interviews.',
              theoryParagraphs: [
                'Immutable types (int, float, str, tuple, bool) cannot change after creation — modifying them creates a brand-new object.',
                'Mutable types (list, dict, set) modify in place, meaning two variables pointing to the same list both observe mutations.',
              ],
              keyPoints: [
                'Never write `def f(x=[]):` — use `def f(x=None):` instead.',
                'Use `==` for value equality, `is` only for `None` or identity.',
              ],
              formulaBox: 'a = [1, 2]; b = a  → SAME object\nb = a.copy()      → NEW object',
              workedExample: 'Using `freq[c] = freq.get(c, 0) + 1` builds character counters safely in one line.',
              diagramKey: 'array_memory',
              diagramCaption: 'List elements stored sequentially with O(1) index access.',
              wikiLookupTitle: 'Python (programming language)',
            ),
          ],
        ),
      ],
    ),
    SyllabusSubject(
      id: 'sub_sql',
      name: 'SQL & Databases',
      className: 'Backend & Data',
      iconKey: 'storage',
      colorValue: 0xFF10B981,
      description: 'Queries, joins, aggregations, window functions, indexing & ACID.',
      chapters: [
        SyllabusChapter(
          id: 'sub_sql_ch1',
          number: 1,
          title: 'Joins, Aggregations & Window Functions',
          overview: 'Combine relational tables cleanly and analyze ranked cohorts.',
          topics: [
            SyllabusTopic(
              id: 'sub_sql_t1',
              title: 'Logical Execution Pipeline & Joins',
              summary: 'Write bug-free analytical SQL on the first try.',
              theoryParagraphs: [
                'SQL executes clauses in logical sequence: FROM/JOIN → WHERE → GROUP BY → HAVING → SELECT → DISTINCT → ORDER BY → LIMIT.',
                'INNER JOIN returns only matched pairs; LEFT JOIN keeps all left rows and pads unmatched right columns with NULL.',
              ],
              keyPoints: [
                'Filter right-side tables in ON (not WHERE) to preserve unmatched LEFT JOIN rows.',
                'RANK() leaves gaps after ties; DENSE_RANK() does not.',
              ],
              formulaBox: 'FROM → WHERE → GROUP BY → HAVING → SELECT → ORDER BY',
              workedExample: 'Find users with 0 orders:\nSELECT u.name FROM users u LEFT JOIN orders o ON u.id=o.uid WHERE o.id IS NULL;',
              diagramKey: 'sql_pipeline',
              diagramCaption: 'True execution order of SQL query stages.',
              wikiLookupTitle: 'Join (SQL)',
            ),
          ],
        ),
      ],
    ),
    SyllabusSubject(
      id: 'sub_ai',
      name: 'AI, ML & GenAI',
      className: 'Artificial Intelligence',
      iconKey: 'auto_awesome',
      colorValue: 0xFFEC4899,
      description: 'ML intuition, gradient descent, transformers, RAG pipelines & AI agents.',
      chapters: [
        SyllabusChapter(
          id: 'sub_ai_ch1',
          number: 1,
          title: 'LLMs, RAG & Agent Architecture',
          overview: 'Ground language models with real retrieval and tool-calling feedback loops.',
          topics: [
            SyllabusTopic(
              id: 'sub_ai_t1',
              title: 'How RAG Eliminates Hallucinations',
              summary: 'Combine search/retrieval with LLM synthesis for trustworthy answers.',
              theoryParagraphs: [
                'Large Language Models predict probable next tokens from training memory — they can invent outdated or inaccurate facts when asked about private data.',
                'Retrieval-Augmented Generation (RAG) indexes your documents into chunks, retrieves the most relevant passages at query time, and instructs the LLM to answer strictly from that evidence.',
              ],
              keyPoints: [
                'Hybrid search (vector + keyword BM25) beats pure vector search for exact terms.',
                'Debug RAG in two parts: retrieval recall vs generation faithfulness.',
              ],
              formulaBox: 'Query → Retrieve Top-K Chunks → Grounded Prompt → Verified Answer',
              workedExample: 'An AI study tutor pulls the exact textbook paragraph first, then explains it simply with citations.',
              diagramKey: 'rag_pipeline',
              diagramCaption: 'RAG pipeline flow from question to retrieved evidence to grounded answer.',
              wikiLookupTitle: 'Retrieval-augmented generation',
            ),
          ],
        ),
      ],
    ),
  ];
}
