import '../models/syllabus_models.dart';

/// Complete JNTUH R22 B.Tech Syllabus for BOTH CSE and ECE
/// covering ALL 4 Years / 8 Semesters: 1-1, 1-2, 2-1, 2-2, 3-1, 3-2, 4-1, 4-2.
class JntuhSyllabusData {
  static SyllabusChapter _unit(
    String id,
    int num,
    String title,
    String overview,
    String theory, {
    String? formula,
    String? example,
    String diagram = 'concept_flow',
    String? wiki,
    String? tip,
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
          formulaBox: formula,
          workedExample: example,
          diagramKey: diagram,
          diagramCaption: title,
          wikiLookupTitle: wiki ?? title,
          keyPoints: [overview],
          examTip: tip ?? 'High-priority JNTUH semester exam unit — draw neat diagrams & box final formulas.',
        ),
      ],
    );
  }

  static SyllabusSubject _sub(
    String id,
    String code,
    String name,
    String sem,
    int color,
    String icon,
    String desc,
    List<SyllabusChapter> units,
  ) {
    return SyllabusSubject(
      id: id,
      name: '$code · $name',
      className: 'JNTUH $sem',
      iconKey: icon,
      colorValue: color,
      description: desc,
      chapters: units,
    );
  }

  static const List<String> semesters = ['1-1', '1-2', '2-1', '2-2', '3-1', '3-2', '4-1', '4-2'];

  // ==================== JNTUH R22 B.Tech CSE ====================
  static final Map<String, List<SyllabusSubject>> cseSemesters = {
    '1-1': [
      _sub('cse_11_m1', 'MA101BS', 'Matrices & Calculus', 'CSE 1-1', 0xFF38BDF8, 'calculate',
          'Rank, eigenvalues, Cayley-Hamilton, mean value theorems & multivariable calculus.', [
        _unit('c11_m1_u1', 1, 'Matrices & Linear Systems', 'Echelon form, rank, Gauss elimination & consistency.',
            'Reduce matrix A to row-echelon form. Rank = number of non-zero rows. System AX=B is consistent iff Rank(A) = Rank([A|B]).',
            formula: 'Consistent: ρ(A) = ρ([A|B]) | Unique if ρ = n', diagram: 'array_memory'),
        _unit('c11_m1_u2', 2, 'Eigenvalues & Cayley-Hamilton', 'Characteristic polynomial |A−λI|=0 & diagonalization.',
            'Every square matrix satisfies its own characteristic equation. Use Cayley-Hamilton to find A⁻¹ and high powers Aⁿ easily.',
            formula: '|A − λI| = 0  |  Σλᵢ = trace(A)  |  Πλᵢ = det(A)'),
        _unit('c11_m1_u3', 3, 'Calculus & Partial Derivatives', 'Rolle’s, Lagrange’s MVT, Jacobians & maxima/minima.',
            'Partial derivatives hold other variables constant while differentiating with respect to one variable.',
            formula: 'J = ∂(u,v)/∂(x,y)  |  Extreme: rt − s² > 0'),
      ]),
      _sub('cse_11_chem', 'CH102BS', 'Engineering Chemistry', 'CSE 1-1', 0xFF10B981, 'science',
          'Molecular structure, water treatment, electrochemistry, batteries, polymers & fuels.', [
        _unit('c11_ch_u1', 1, 'Water Hardness & Treatment', 'Temporary/permanent hardness, EDTA, zeolite & RO.',
            'Hardness is caused by dissolved Ca²⁺ and Mg²⁺ salts. Ion-exchange resins & Reverse Osmosis soften water for boilers.',
            formula: 'Hardness expressed in ppm of CaCO₃ equivalent', diagram: 'ph_scale'),
        _unit('c11_ch_u2', 2, 'Batteries, Corrosion & Fuels', 'Li-ion battery, electrochemical corrosion & octane/cetane.',
            'Lithium-ion batteries deliver high energy density with intercalation electrodes. Corrosion is prevented via galvanizing and cathodic protection.'),
      ]),
      _sub('cse_11_pps', 'CS103ES', 'Programming for Problem Solving (C)', 'CSE 1-1', 0xFF7C5CFC, 'code',
          'Algorithms, flowcharts, C syntax, arrays, pointers, functions, structs & files.', [
        _unit('c11_pps_u1', 1, 'C Basics, Loops & Functions', 'Data types, operators, recursion & parameter passing.',
            'Call-by-value copies arguments; call-by-reference passes pointers so functions modify original variables.',
            formula: 'int fact(int n){ return n<=1 ? 1 : n*fact(n-1); }', diagram: 'concept_flow'),
        _unit('c11_pps_u2', 2, 'Pointers, Arrays, Structs & Files', 'Dynamic memory malloc/free, strings & file I/O.',
            'Pointers store memory addresses; always check malloc() != NULL and call free() when done.',
            formula: 'int *p = (int*)malloc(n * sizeof(int));', diagram: 'array_memory'),
      ]),
      _sub('cse_11_bee', 'EE104ES', 'Basic Electrical Engineering', 'CSE 1-1', 0xFFF59E0B, 'science',
          'DC circuits, KCL/KVL, Thevenin/Norton, AC phasors, transformers & machines.', [
        _unit('c11_bee_u1', 1, 'DC Circuits & Theorems', 'Ohm’s law, KCL/KVL, Superposition & Thevenin.',
            'Thevenin’s theorem replaces any linear two-terminal network with a single voltage source V_th in series with R_th.',
            formula: 'V = IR | P = VI | I_L = V_th / (R_th + R_L)', diagram: 'ohms_law'),
      ]),
    ],
    '1-2': [
      _sub('cse_12_ode', 'MA201BS', 'ODE & Vector Calculus', 'CSE 1-2', 0xFF38BDF8, 'calculate',
          'First/higher-order ODEs, vector differentiation, Green/Stokes/Gauss theorems.', [
        _unit('c12_ode_u1', 1, 'Higher Order Linear ODEs', 'Complementary function (CF) + Particular Integral (PI).',
            'Solve f(D)y = Q(x) by finding auxiliary equation roots for CF and operator rule for PI.',
            formula: 'y = CF + PI'),
        _unit('c12_ode_u2', 2, 'Gradient, Divergence, Curl & Theorems', 'Green, Gauss Divergence & Stokes theorems.',
            'Gradient points along steepest ascent; divergence measures outward flux; curl measures local rotation.',
            formula: '∬ F·n dS = ∭ (∇·F) dV  (Gauss)'),
      ]),
      _sub('cse_12_phy', 'PH202BS', 'Applied Physics', 'CSE 1-2', 0xFFA855F7, 'science',
          'Quantum mechanics, semiconductors, dielectrics, nanotechnology & lasers/fiber optics.', [
        _unit('c12_ph_u1', 1, 'Quantum Mechanics & Energy Bands', 'Schrodinger equation, particle in a box & Bloch theorem.',
            'Electrons occupy quantized energy bands separated by band gap E_g defining conductors, semiconductors, and insulators.',
            formula: 'Δx·Δp ≥ ħ/2 | Eₙ = n²h²/(8mL²)', diagram: 'atom_bohr'),
        _unit('c12_ph_u2', 2, 'Lasers & Optical Fibers', 'Population inversion, total internal reflection & numerical aperture.',
            'Optical fibers trap light by Total Internal Reflection when incidence angle exceeds critical angle.',
            formula: 'NA = √(n₁² − n₂²)', diagram: 'wave'),
      ]),
      _sub('cse_12_edc', 'EC205ES', 'Electronic Devices & Circuits', 'CSE 1-2', 0xFFEC4899, 'science',
          'PN diode, rectifiers, Zener regulator, BJT CE/CB/CC & MOSFET basics.', [
        _unit('c12_edc_u1', 1, 'Diodes, Rectifiers & Transistors', 'Forward/reverse bias, ripple factor & BJT biasing.',
            'A PN diode conducts in forward bias (~0.7V Si). Full-wave bridge rectifiers double ripple frequency vs half-wave.',
            formula: 'I_C = β·I_B  |  I_E = I_B + I_C', diagram: 'ohms_law'),
      ]),
      _sub('cse_12_py', 'CS206ES', 'Python Programming Lab', 'CSE 1-2', 0xFF7C5CFC, 'code',
          'Python scripting, collections, functions, OOP, files & libraries.', [
        _unit('c12_py_u1', 1, 'Python Scripting & Data Structures', 'Lists, dicts, comprehensions, exceptions & modules.',
            'Master clean Pythonic idioms for scripting, APIs, and ML preparation.',
            formula: '[x*x for x in range(10) if x%2==0]', diagram: 'array_memory'),
      ]),
    ],
    '2-1': [
      _sub('cse_21_de', 'CS301PC', 'Digital Electronics', 'CSE 2-1', 0xFFF59E0B, 'science',
          'Number systems, Boolean algebra, K-Maps, combinational & sequential circuits.', [
        _unit('c21_de_u1', 1, 'Boolean Algebra & K-Maps', 'De Morgan’s laws, SOP/POS & Karnaugh map minimization.',
            'Group adjacent 1s in powers of 2 (1, 2, 4, 8) on K-Maps to derive minimal gate expressions.',
            formula: '(A+B)\' = A\'·B\'  |  (A·B)\' = A\'+B\''),
        _unit('c21_de_u2', 2, 'Flip-Flops, Counters & Registers', 'SR, JK, D, T flip-flops & synchronous/ripple counters.',
            'Sequential circuits depend on present inputs AND previous stored state via clocked flip-flops.',
            diagram: 'stack_queue'),
      ]),
      _sub('cse_21_ds', 'CS302PC', 'Data Structures', 'CSE 2-1', 0xFF38BDF8, 'account_tree',
          'Stacks, queues, linked lists, trees, BST, AVL, heaps, graphs, sorting & hashing.', [
        _unit('c21_ds_u1', 1, 'Linear DS & Hashing', 'Linked lists, stacks, queues, infix→postfix & collision resolution.',
            'Stack evaluates postfix expressions in O(n). Hash tables achieve average O(1) search.',
            diagram: 'linked_list'),
        _unit('c21_ds_u2', 2, 'Trees, AVL, Heaps & Graphs', 'BST traversals, rotations, BFS/DFS, Dijkstra & MST.',
            'AVL trees maintain |balance factor| ≤ 1 via LL, RR, LR, RL rotations guaranteeing O(log n) height.',
            diagram: 'binary_tree'),
      ]),
      _sub('cse_21_coa', 'CS304PC', 'Computer Organization & Architecture', 'CSE 2-1', 0xFFA855F7, 'storage',
          'CPU registers, instruction cycle, pipelining, cache mapping & I/O DMA.', [
        _unit('c21_coa_u1', 1, 'Pipelining & Cache Memory', 'RISC vs CISC, hazards, direct/associative/set-associative cache.',
            'Pipelining overlaps fetch/decode/execute stages to raise instruction throughput near 1 IPC.',
            formula: 'AMAT = Hit Time + Miss Rate × Miss Penalty', diagram: 'array_memory'),
      ]),
      _sub('cse_21_java', 'CS305PC', 'OOP Through Java', 'CSE 2-1', 0xFFEC4899, 'code',
          'Classes, inheritance, interfaces, exceptions, multithreading & JDBC/Swing.', [
        _unit('c21_java_u1', 1, 'OOP, Exceptions & Threads', 'Abstract classes vs interfaces, try/catch/finally & Runnable.',
            'Polymorphism enables dynamic method dispatch at runtime; synchronized blocks prevent thread race conditions.',
            diagram: 'concept_flow'),
      ]),
      _sub('cse_21_cosm', 'MA303BS', 'Computer Oriented Statistical Methods', 'CSE 2-1', 0xFF10B981, 'calculate',
          'Probability, Bayes theorem, Binomial/Poisson/Normal, hypothesis testing & Markov chains.', [
        _unit('c21_cosm_u1', 1, 'Distributions & Hypothesis Testing', 'Normal Z-score, t-test, chi-square & Markov transition matrices.',
            'Use Bayes theorem to update posterior probability P(A|B) given new observed evidence.',
            formula: 'P(A|B) = P(B|A)P(A) / P(B)'),
      ]),
    ],
    '2-2': [
      _sub('cse_22_dm', 'CS401PC', 'Discrete Mathematics', 'CSE 2-2', 0xFF38BDF8, 'calculate',
          'Propositional logic, relations, posets, combinatorics, recurrences & graph theory.', [
        _unit('c22_dm_u1', 1, 'Logic, Sets & Graph Theory', 'Truth tables, equivalence relations, planar graphs & Euler formula.',
            'For any connected planar graph, Euler’s formula links vertices, edges & regions: V − E + R = 2.',
            formula: 'V − E + R = 2  |  Σ deg(v) = 2|E|', diagram: 'binary_tree'),
      ]),
      _sub('cse_22_os', 'CS402PC', 'Operating Systems', 'CSE 2-2', 0xFF7C5CFC, 'storage',
          'Processes, CPU scheduling, synchronization, deadlocks, paging & file systems.', [
        _unit('c22_os_u1', 1, 'CPU Scheduling & Deadlocks', 'FCFS, SJF, Round Robin, semaphores & Banker’s algorithm.',
            'Deadlock requires ALL 4 Coffman conditions: Mutual Exclusion, Hold & Wait, No Preemption, Circular Wait.',
            formula: 'Turnaround = Completion − Arrival | Wait = TAT − Burst', diagram: 'stack_queue'),
        _unit('c22_os_u2', 2, 'Memory Management & Paging', 'Virtual memory, TLB, page faults, LRU & Belady’s anomaly.',
            'Paging eliminates external fragmentation by mapping fixed-size virtual pages onto physical frames.',
            formula: 'EAT = h(c+m) + (1−h)(c+2m)'),
      ]),
      _sub('cse_22_dbms', 'CS403PC', 'Database Management Systems', 'CSE 2-2', 0xFF10B981, 'storage',
          'ER model, relational algebra, SQL, normalization (1NF–BCNF), ACID & B+ trees.', [
        _unit('c22_db_u1', 1, 'SQL & Normalization (1NF→BCNF)', 'Functional dependencies, lossless joins & dependency preservation.',
            'BCNF eliminates redundancy caused by non-superkey determinants: for every X→Y, X must be a superkey.',
            formula: 'ACID: Atomicity · Consistency · Isolation · Durability', diagram: 'sql_pipeline'),
      ]),
      _sub('cse_22_se', 'CS404PC', 'Software Engineering', 'CSE 2-2', 0xFFF59E0B, 'concept_flow',
          'SDLC, Agile/Scrum, SRS, UML diagrams, testing strategies & COCOMO.', [
        _unit('c22_se_u1', 1, 'SDLC Models & Testing', 'Waterfall vs Agile, black-box vs white-box & cyclomatic complexity.',
            'Cyclomatic complexity measures independent paths in a control flow graph.',
            formula: 'V(G) = E − N + 2P'),
      ]),
    ],
    '3-1': [
      _sub('cse_31_daa', 'CS501PC', 'Design & Analysis of Algorithms', 'CSE 3-1', 0xFF38BDF8, 'account_tree',
          'Asymptotic analysis, Divide & Conquer, Greedy, DP, Backtracking & NP-Completeness.', [
        _unit('c31_daa_u1', 1, 'Divide & Conquer, Greedy & DP', 'Master Theorem, Merge/Quick Sort, Dijkstra, Knapsack & LCS.',
            'Use Greedy when greedy-choice property holds (Kruskal, Prim, Huffman). Use DP for overlapping subproblems (0/1 Knapsack, Floyd-Warshall).',
            formula: 'T(n) = aT(n/b) + f(n) (Master Theorem)', diagram: 'bigo_curves'),
      ]),
      _sub('cse_31_cn', 'CS502PC', 'Computer Networks', 'CSE 3-1', 0xFF10B981, 'web',
          'OSI vs TCP/IP, framing, CRC, IP subnetting, TCP congestion, HTTP & DNS.', [
        _unit('c31_cn_u1', 1, 'OSI Layers, Subnetting & TCP/UDP', '3-way handshake (SYN, SYN-ACK, ACK), CIDR & routing.',
            'TCP guarantees reliable ordered delivery with flow/congestion control; UDP offers low-overhead best-effort delivery.',
            formula: 'Usable hosts = 2^(32 − prefix) − 2', diagram: 'sql_pipeline'),
      ]),
      _sub('cse_31_devops', 'CS503PC', 'DevOps & Cloud Basics', 'CSE 3-1', 0xFF7C5CFC, 'bug_report',
          'Git workflows, CI/CD pipelines, Docker containers, Kubernetes & automated testing.', [
        _unit('c31_do_u1', 1, 'CI/CD, Docker & Monitoring', 'Build → Test → Containerize → Deploy → Observe.',
            'Docker packages code + runtime + dependencies into reproducible lightweight containers sharing the host OS kernel.',
            diagram: 'concept_flow'),
      ]),
    ],
    '3-2': [
      _sub('cse_32_ml', 'CS601PC', 'Machine Learning', 'CSE 3-2', 0xFFEC4899, 'auto_awesome',
          'Supervised/unsupervised ML, decision trees, SVM, neural nets, bias-variance & metrics.', [
        _unit('c32_ml_u1', 1, 'Regression, Classification & Evaluation', 'Gradient descent, logistic regression, SVM & ROC-AUC.',
            'Never evaluate solely on accuracy for imbalanced data — measure Precision, Recall, F1 & PR-AUC.',
            formula: 'F1 = 2·(P·R)/(P+R)', diagram: 'bigo_curves'),
      ]),
      _sub('cse_32_flat', 'CS602PC', 'Formal Languages & Automata Theory', 'CSE 3-2', 0xFFA855F7, 'account_tree',
          'DFA, NFA, Regular Expressions, CFG, PDA & Turing Machines.', [
        _unit('c32_fl_u1', 1, 'Finite Automata & Pumping Lemma', 'Chomsky hierarchy: Regular ⊂ CFG ⊂ CSG ⊂ RE.',
            'Every NFA has an equivalent DFA via subset construction. Use Pumping Lemma to prove languages are non-regular.',
            diagram: 'binary_tree'),
      ]),
      _sub('cse_32_ai', 'CS603PC', 'Artificial Intelligence', 'CSE 3-2', 0xFFF59E0B, 'psychology',
          'A* search, alpha-beta pruning, knowledge representation, Bayesian nets & planning.', [
        _unit('c32_ai_u1', 1, 'Informed Search & Adversarial Games', 'BFS/DFS vs A* f(n)=g(n)+h(n) and Minimax.',
            'A* guarantees optimal shortest path when heuristic h(n) is admissible (never overestimates true cost).',
            formula: 'f(n) = g(n) + h(n)'),
      ]),
    ],
    '4-1': [
      _sub('cse_41_cns', 'CS701PC', 'Cryptography & Network Security', 'CSE 4-1', 0xFFEF4444, 'science',
          'AES/DES, RSA, Diffie-Hellman, SHA hashing, digital signatures & TLS/SSL.', [
        _unit('c41_cns_u1', 1, 'Symmetric vs Asymmetric Crypto', 'Public/private keys, RSA math & TLS handshake.',
            'RSA security relies on difficulty of factoring huge semi-primes n = p × q.',
            formula: 'c = mᵉ mod n  |  m = cᵈ mod n'),
      ]),
      _sub('cse_41_cd', 'CS702PC', 'Compiler Design', 'CSE 4-1', 0xFF38BDF8, 'code',
          'Lexical analysis, LL(1)/LR parsers, syntax-directed translation, TAC & optimization.', [
        _unit('c41_cd_u1', 1, 'Phases of a Compiler', 'Lex → Parse → Semantic → IR → Optimize → CodeGen.',
            'Lexical analyzer emits tokens; parser builds AST and checks grammar rules.',
            diagram: 'sql_pipeline'),
      ]),
      _sub('cse_41_p1', 'CS703PR', 'Major Project Stage I', 'CSE 4-1', 0xFF22C55E, 'auto_awesome',
          'Literature survey, problem formulation, system architecture & working prototype.', [
        _unit('c41_p1_u1', 1, 'Architecture & Literature Review', 'Define problem, baseline metrics, UML/ER design & MVP.',
            'Deliver reproducible Git repo, architecture diagram, and initial benchmark evaluation.'),
      ]),
    ],
    '4-2': [
      _sub('cse_42_proj', 'CS801PR', 'Major Project Stage II & Viva', 'CSE 4-2', 0xFF7C5CFC, 'auto_awesome',
          'Full implementation, testing, deployment, technical report & defense viva.', [
        _unit('c42_p2_u1', 1, 'Production Deployment & Defense', 'Automated testing, cloud hosting, performance profiling & thesis.',
            'Prepare crisp answers on trade-offs, scalability, security, and real measured test results.'),
      ]),
      _sub('cse_42_el', 'CS802PE', 'Open / Professional Electives', 'CSE 4-2', 0xFF10B981, 'web',
          'Big Data Analytics, Cloud Computing, Blockchain, Generative AI & Edge IoT.', [
        _unit('c42_el_u1', 1, 'Cloud & Distributed Systems Overview', 'CAP theorem, horizontal scaling, load balancing & caching.',
            'CAP theorem: during a network partition (P), choose Consistency (C) or Availability (A).',
            diagram: 'concept_flow'),
      ]),
    ],
  };

  // ==================== JNTUH R22 B.Tech ECE ====================
  static final Map<String, List<SyllabusSubject>> eceSemesters = {
    '1-1': [
      _sub('ece_11_m1', 'MA101BS', 'Matrices & Calculus', 'ECE 1-1', 0xFF38BDF8, 'calculate',
          'Rank, eigenvalues, Cayley-Hamilton & multivariable calculus.', [
        _unit('e11_m1_u1', 1, 'Matrices, Rank & Eigenvalues', 'Echelon form, Cayley-Hamilton & quadratic forms.',
            'Reduce to echelon form to find rank and test linear system consistency.',
            formula: '|A − λI| = 0', diagram: 'array_memory'),
      ]),
      _sub('ece_11_phy', 'PH102BS', 'Applied Physics', 'ECE 1-1', 0xFFA855F7, 'science',
          'Quantum mechanics, semiconductors, LED/solar cells, nanotechnology & lasers/optical fibers.', [
        _unit('e11_ph_u1', 1, 'Semiconductors & P-N Devices', 'Intrinsic/extrinsic, Hall effect, PN/Zener diodes & BJT.',
            'Hall effect measures carrier concentration and identifies whether a semiconductor is p-type or n-type.',
            formula: 'V_H = (I·B) / (n·q·t)', diagram: 'atom_bohr'),
        _unit('e11_ph_u2', 2, 'Lasers & Optical Fibers', 'Einstein coefficients, TIR, acceptance angle & fiber losses.',
            'Light propagates inside glass fibers through Total Internal Reflection (core n₁ > cladding n₂).',
            formula: 'NA = √(n₁² − n₂²)', diagram: 'wave'),
      ]),
      _sub('ece_11_c', 'EC103ES', 'C Programming for Engineers', 'ECE 1-1', 0xFF7C5CFC, 'code',
          'Control flow, functions, arrays, pointers, structures & embedded-ready C.', [
        _unit('e11_c_u1', 1, 'C Fundamentals & Pointers', 'Operators, recursion, pointers & dynamic allocation.',
            'Bitwise operators (&, |, ^, <<, >>) are essential for ECE register manipulation.',
            formula: 'REG |= (1 << BIT);  // Set bit'),
      ]),
    ],
    '1-2': [
      _sub('ece_12_ode', 'MA201BS', 'ODE & Vector Calculus', 'ECE 1-2', 0xFF38BDF8, 'calculate',
          'Linear ODEs, gradient, divergence, curl, Stokes & Gauss theorems.', [
        _unit('e12_ode_u1', 1, 'Vector Calculus & Integral Theorems', 'Essential math foundation for Maxwell’s equations.',
            'Gauss theorem converts closed surface flux into volume divergence integral — directly used in Electromagnetics.',
            formula: '∮ E·dA = Q_enc / ε₀'),
      ]),
      _sub('ece_12_chem', 'CH202BS', 'Engineering Chemistry', 'ECE 1-2', 0xFF10B981, 'science',
          'Electrochemistry, batteries, polymers, water treatment & smart materials.', [
        _unit('e12_ch_u1', 1, 'Batteries & Electronic Materials', 'Li-ion cells, conducting polymers & water hardness.',
            'Conducting polymers (polyaniline, polypyrrole) power flexible sensors & OLED electronics.', diagram: 'ph_scale'),
      ]),
      _sub('ece_12_na', 'EC205ES', 'Network Analysis & Synthesis', 'ECE 1-2', 0xFFF59E0B, 'science',
          'RLC circuits, resonance, Laplace transforms, two-port Z/Y/ABCD parameters.', [
        _unit('e12_na_u1', 1, 'Resonance & Two-Port Networks', 'Series/parallel resonance, Q-factor, Z/Y/h/ABCD parameters.',
            'At series RLC resonance, inductive & capacitive reactances cancel (X_L = X_C) giving minimum impedance Z = R.',
            formula: 'f₀ = 1 / (2π√(LC))', diagram: 'ohms_law'),
      ]),
    ],
    '2-1': [
      _sub('ece_21_ac', 'EC301PC', 'Analog Circuits', 'ECE 2-1', 0xFFEC4899, 'science',
          'BJT/MOSFET amplifiers, frequency response, feedback & oscillators.', [
        _unit('e21_ac_u1', 1, 'Feedback Amplifiers & Oscillators', 'Negative feedback stability, Barkhausen criterion & Wien/RC oscillators.',
            'Sustained sinusoidal oscillations require loop gain magnitude |Aβ| = 1 and total phase shift 0° or 360°.',
            formula: 'A_f = A / (1 + Aβ)  |  |Aβ| = 1', diagram: 'wave'),
      ]),
      _sub('ece_21_dsd', 'EC302PC', 'Digital System Design', 'ECE 2-1', 0xFFF59E0B, 'code',
          'K-Maps, MUX/Decoders, flip-flops, FSMs & Verilog HDL.', [
        _unit('e21_dsd_u1', 1, 'Combinational & Sequential FSMs', 'Mealy vs Moore machines, counters & Verilog modeling.',
            'Mealy output depends on state + input; Moore output depends only on present state.',
            diagram: 'stack_queue'),
      ]),
      _sub('ece_21_ss', 'EC303PC', 'Signals and Systems', 'ECE 2-1', 0xFF38BDF8, 'calculate',
          'LTI systems, convolution, Fourier, Laplace & Z-Transforms.', [
        _unit('e21_ss_u1', 1, 'LTI Systems & Transform Analysis', 'Impulse response, convolution, Nyquist sampling & ROC.',
            'Sampling theorem: avoid aliasing by sampling at frequency f_s ≥ 2 × f_max (Nyquist rate).',
            formula: 'y(t) = x(t) * h(t)  |  f_s ≥ 2f_max', diagram: 'wave'),
      ]),
      _sub('ece_21_ptsp', 'EC304PC', 'Probability Theory & Stochastic Processes', 'ECE 2-1', 0xFF10B981, 'calculate',
          'Random variables, Gaussian PDF, correlation, PSD & noise.', [
        _unit('e21_pt_u1', 1, 'Random Processes & Power Spectral Density', 'Stationarity, ergodicity & Wiener-Khinchin theorem.',
            'Power Spectral Density is the Fourier Transform of the autocorrelation function R_XX(τ).',
            formula: 'S_XX(ω) = F{R_XX(τ)}'),
      ]),
    ],
    '2-2': [
      _sub('ece_22_emtl', 'EC401PC', 'EM Fields & Transmission Lines', 'ECE 2-2', 0xFFA855F7, 'science',
          'Maxwell’s equations, wave propagation, Smith chart & impedance matching.', [
        _unit('e22_em_u1', 1, 'Maxwell’s Equations & VSWR', 'Reflection coefficient Γ, VSWR & quarter-wave transformer.',
            'Perfect impedance matching (Z_L = Z₀) gives Γ = 0 and VSWR = 1 with zero reflected wave.',
            formula: 'Γ = (Z_L−Z₀)/(Z_L+Z₀)  |  VSWR = (1+|Γ|)/(1−|Γ|)', diagram: 'wave'),
      ]),
      _sub('ece_22_adc', 'EC402PC', 'Analog & Digital Communications', 'ECE 2-2', 0xFF38BDF8, 'web',
          'AM/FM/PM modulation, PCM, ASK/FSK/PSK/QPSK, SNR & Shannon capacity.', [
        _unit('e22_adc_u1', 1, 'Modulation & Shannon Limit', 'Bandwidth, sampling, quantization noise & channel capacity.',
            'Shannon-Hartley theorem sets the theoretical upper bound on error-free data rate over noisy channels.',
            formula: 'C = B · log₂(1 + SNR)', diagram: 'wave'),
      ]),
      _sub('ece_22_ldica', 'EC403PC', 'Linear & Digital IC Applications', 'ECE 2-2', 0xFFF59E0B, 'science',
          'Op-Amp (741), active filters, 555 timer, PLL & ADC/DAC converters.', [
        _unit('e22_ic_u1', 1, 'Op-Amp Gain & 555 Timer', 'Inverting/non-inverting amplifiers, integrator & astable multivibrator.',
            'Ideal Op-Amp assumes infinite open-loop gain, infinite input impedance, and zero output impedance.',
            formula: 'Non-inv: A_v = 1 + R_f/R₁ | Inv: −R_f/R₁'),
      ]),
    ],
    '3-1': [
      _sub('ece_31_mpmc', 'EC501PC', 'Microprocessors & Microcontrollers', 'ECE 3-1', 0xFF7C5CFC, 'code',
          '8086 architecture, addressing modes, 8051 timers/interrupts & ARM basics.', [
        _unit('e31_mp_u1', 1, '8086 / 8051 Architecture & Interfacing', 'Memory segmentation, assembly, UART, timers & interrupts.',
            '8086 generates a 20-bit physical address using Segment × 16 + Offset to address 1 MB RAM.',
            formula: 'Physical Addr = (Segment << 4) + Offset', diagram: 'array_memory'),
      ]),
      _sub('ece_31_iot', 'EC502PC', 'IoT Architectures & Protocols', 'ECE 3-1', 0xFF10B981, 'web',
          'Sensors, MQTT, CoAP, HTTP, ESP32/Raspberry Pi & edge analytics.', [
        _unit('e31_iot_u1', 1, 'MQTT Publish-Subscribe', 'Lightweight low-power messaging over constrained networks.',
            'MQTT uses a broker with topics so tiny sensors transmit minimal bytes efficiently.', diagram: 'concept_flow'),
      ]),
      _sub('ece_31_cs', 'EC503PC', 'Control Systems', 'ECE 3-1', 0xFF38BDF8, 'calculate',
          'Transfer functions, Routh-Hurwitz, Root Locus, Bode & Nyquist stability.', [
        _unit('e31_cs_u1', 1, 'Stability & Frequency Response', 'Closed-loop poles, gain/phase margins & PID controllers.',
            'A linear system is stable iff ALL closed-loop poles lie strictly in the left half of the s-plane.',
            formula: 'T(s) = G(s) / (1 + G(s)H(s))'),
      ]),
    ],
    '3-2': [
      _sub('ece_32_awp', 'EC601PC', 'Antennas & Wave Propagation', 'ECE 3-2', 0xFFEC4899, 'science',
          'Dipole antennas, radiation pattern, gain, arrays & sky/space waves.', [
        _unit('e32_aw_u1', 1, 'Antenna Gain & Directivity', 'Friis transmission formula, half-wave dipole & phased arrays.',
            'Half-wave dipole has theoretical directivity ~1.64 (2.15 dBi) and radiation resistance 73 Ω.',
            formula: 'G = η × D'),
      ]),
      _sub('ece_32_dsp', 'EC602PC', 'Digital Signal Processing', 'ECE 3-2', 0xFF38BDF8, 'calculate',
          'DFT, FFT (Radix-2 DIT/DIF), FIR/IIR filters & DSP processors.', [
        _unit('e32_dsp_u1', 1, 'FFT & Digital Filter Design', 'Cut DFT from O(N²) to O(N log N) using Butterfly stages.',
            'Butterworth gives maximally flat passband; Chebyshev trades ripple for sharper roll-off.',
            formula: 'DFT: O(N²) → FFT: O(N log₂ N)', diagram: 'bigo_curves'),
      ]),
      _sub('ece_32_vlsi', 'EC603PC', 'VLSI Design', 'ECE 3-2', 0xFFA855F7, 'code',
          'CMOS inverter, fabrication, stick diagrams, delays & low-power design.', [
        _unit('e32_vl_u1', 1, 'CMOS Inverter & Dynamic Power', 'PMOS pull-up, NMOS pull-down & leakage scaling.',
            'CMOS dynamic switching power scales quadratically with supply voltage V_DD.',
            formula: 'P_dyn = α · C_L · V_DD² · f'),
      ]),
    ],
    '4-1': [
      _sub('ece_41_moc', 'EC701PC', 'Microwave & Optical Communications', 'ECE 4-1', 0xFFF59E0B, 'science',
          'Waveguides, S-parameters, Klystron/Magnetron, WDM & optical link budget.', [
        _unit('e41_mo_u1', 1, 'Waveguides & Link Budget', 'TE/TM modes, cutoff frequency & fiber attenuation dB/km.',
            'Waves propagate inside rectangular waveguides only when signal frequency exceeds cutoff f_c.'),
      ]),
      _sub('ece_41_p1', 'EC702PR', 'Project Stage I & Electives', 'ECE 4-1', 0xFF22C55E, 'auto_awesome',
          'Radar Systems, Embedded Systems, CMOS Analog IC & Major Project Stage I.', [
        _unit('e41_p1_u1', 1, 'System Prototype & Hardware Design', 'Block diagram, PCB/simulation, firmware bring-up & literature survey.',
            'Validate simulated waveforms alongside real hardware measurements.'),
      ]),
    ],
    '4-2': [
      _sub('ece_42_proj', 'EC801PR', 'Major Project Stage II & 5G/AI Electives', 'ECE 4-2', 0xFF7C5CFC, 'auto_awesome',
          '5G/6G communications, Machine Learning, final prototype & thesis defense.', [
        _unit('e42_p2_u1', 1, '5G NR & Final Project Defense', 'Massive MIMO, beamforming, mmWave & full project viva.',
            'Highlight power efficiency, SNR gain, latency, and real test results during your defense.'),
      ]),
    ],
  };
}
