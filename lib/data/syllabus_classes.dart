import '../models/syllabus_models.dart';

/// Complete Class-wise Syllabus (Class 6 to Class 12 — NCERT / CBSE aligned)
/// with real structured chapters, theory, formulas, worked examples,
/// vector diagram explanations, live Wikipedia photo lookups & chapter quizzes.
class SyllabusClassesData {
  static const List<SyllabusClass> classes = [
    // ==================== CLASS 6 ====================
    SyllabusClass(
      id: 'class_6',
      label: 'Class 6',
      board: 'NCERT / CBSE',
      tagline: 'Strong foundation in Maths, Science & Computing basics.',
      colorValue: 0xFF60A5FA,
      subjects: [
        SyllabusSubject(
          id: 'c6_maths',
          name: 'Mathematics',
          className: 'Class 6',
          iconKey: 'calculate',
          colorValue: 0xFF38BDF8,
          description: 'Number systems, fractions, ratios, basic algebra & geometry.',
          chapters: [
            SyllabusChapter(
              id: 'c6_m_ch1',
              number: 1,
              title: 'Knowing Our Numbers & Integers',
              overview: 'Place value, Indian vs International system, and negative numbers on a number line.',
              topics: [
                SyllabusTopic(
                  id: 'c6_m_t1',
                  title: 'Indian vs International Place Value',
                  summary: 'Read and compare large numbers using Lakha/Crore vs Million/Billion grouping.',
                  theoryParagraphs: [
                    'Every digit in a number has a place value determined by its position from the right: Ones, Tens, Hundreds, Thousands, and higher.',
                    'In the Indian system, commas separate the first 3 digits, then every 2 digits (e.g. 12,34,567 = Twelve Lakh Thirty-Four Thousand Five Hundred Sixty-Seven).',
                    'In the International system, commas separate every 3 digits (e.g. 1,234,567 = One Million Two Hundred Thirty-Four Thousand Five Hundred Sixty-Seven).',
                  ],
                  keyPoints: [
                    '1 Lakh = 100,000 (10⁵)',
                    '1 Crore = 10,000,000 = 10 Million (10⁷)',
                    '1 Billion = 1,000 Million = 100 Crore (10⁹)',
                  ],
                  formulaBox: '1 Million = 10 Lakhs\n1 Crore = 10 Millions\n1 Billion = 100 Crores',
                  workedExample: 'Convert 5 Crore into Millions:\n5 Crore = 5 × 10 Million = 50 Million.',
                  examTip: 'Always count zeros right-to-left before placing commas.',
                  diagramKey: 'array_memory',
                  diagramCaption: 'Each digit slot represents a power of 10 place value.',
                ),
              ],
              quiz: [
                SyllabusQuizItem(
                  question: 'How many Lakhs make 1 Million?',
                  options: ['1 Lakh', '10 Lakhs', '100 Lakhs', '1000 Lakhs'],
                  correctIndex: 1,
                  explanation: '1 Million = 1,000,000 = 10 × 100,000 = 10 Lakhs.',
                ),
              ],
            ),
            SyllabusChapter(
              id: 'c6_m_ch2',
              number: 2,
              title: 'Fractions, Decimals & Ratio',
              overview: 'Parts of a whole, equivalent fractions, and comparing quantities using ratios.',
              topics: [
                SyllabusTopic(
                  id: 'c6_m_t2',
                  title: 'Understanding Fractions & Equivalent Ratios',
                  summary: 'Represent parts cleanly and scale ratios proportionally.',
                  theoryParagraphs: [
                    'A fraction a/b represents a equal parts taken from a whole divided into b equal parts (b ≠ 0).',
                    'Multiplying or dividing both numerator and denominator by the same non-zero number yields an equivalent fraction.',
                    'A ratio compares two quantities of the same unit, written as a : b and simplified by dividing both terms by their HCF.',
                  ],
                  keyPoints: [
                    'Proper fraction: numerator < denominator (e.g., 3/4).',
                    'Always convert quantities to the same unit before finding a ratio.',
                  ],
                  formulaBox: 'a/b = (a × k) / (b × k),   k ≠ 0\nRatio = First Quantity ÷ Second Quantity',
                  workedExample: 'Ratio of 50 cm to 2 m:\nConvert 2 m = 200 cm → 50 : 200 = 1 : 4.',
                  diagramKey: 'concept_flow',
                  diagramCaption: 'Simplify fractions and ratios using HCF to reach lowest terms.',
                ),
              ],
            ),
          ],
        ),
        SyllabusSubject(
          id: 'c6_sci',
          name: 'Science',
          className: 'Class 6',
          iconKey: 'science',
          colorValue: 0xFF22C55E,
          description: 'Living organisms, light, electricity, magnets & food components.',
          chapters: [
            SyllabusChapter(
              id: 'c6_s_ch1',
              number: 1,
              title: 'Electricity & Simple Circuits',
              overview: 'Cells, bulbs, closed vs open circuits, conductors and insulators.',
              topics: [
                SyllabusTopic(
                  id: 'c6_s_t1',
                  title: 'Closed Circuits, Conductors & Insulators',
                  summary: 'How electric current travels around a complete path.',
                  theoryParagraphs: [
                    'An electric cell converts chemical energy into electrical energy with a positive (+) metal cap and negative (−) flat disc terminal.',
                    'Current flows continuously only when the circuit forms a complete closed loop from + terminal through the bulb back to − terminal.',
                    'Materials like copper, aluminum, and iron allow current to pass (conductors), whereas rubber, plastic, and wood block it (insulators).',
                  ],
                  keyPoints: [
                    'A broken wire or open switch stops current immediately.',
                    'Switches intentionally open or close a circuit safely.',
                  ],
                  formulaBox: 'Closed Path → Current Flows (Bulb ON)\nOpen Path → No Current (Bulb OFF)',
                  workedExample: 'Why are electrical wires wrapped in PVC plastic?\nCopper conducts electricity safely inside while plastic insulates your hands outside.',
                  diagramKey: 'ohms_law',
                  diagramCaption: 'Complete closed circuit loop showing voltage source, current path & load.',
                  wikiLookupTitle: 'Electrical circuit',
                ),
              ],
            ),
          ],
        ),
      ],
    ),

    // ==================== CLASS 7 ====================
    SyllabusClass(
      id: 'class_7',
      label: 'Class 7',
      board: 'NCERT / CBSE',
      tagline: 'Acids & bases, heat, nutrition, triangles & algebraic expressions.',
      colorValue: 0xFF22C55E,
      subjects: [
        SyllabusSubject(
          id: 'c7_sci',
          name: 'Science',
          className: 'Class 7',
          iconKey: 'science',
          colorValue: 0xFF10B981,
          description: 'Nutrition in plants, acids/bases/salts, heat & motion.',
          chapters: [
            SyllabusChapter(
              id: 'c7_s_ch1',
              number: 1,
              title: 'Nutrition in Plants — Photosynthesis',
              overview: 'How green leaves synthesize food using sunlight, CO₂, and water.',
              topics: [
                SyllabusTopic(
                  id: 'c7_s_t1',
                  title: 'Photosynthesis Process & Equation',
                  summary: 'Understand the energy factory inside every green leaf.',
                  theoryParagraphs: [
                    'Green plants are autotrophs: they prepare their own food using chlorophyll inside leaves.',
                    'Stomata (tiny pores on leaf surfaces) take in carbon dioxide from air, while roots absorb water and minerals transported through xylem.',
                    'In the presence of sunlight, chlorophyll converts CO₂ and H₂O into glucose (stored as starch) and releases oxygen.',
                  ],
                  keyPoints: [
                    'Chlorophyll captures solar energy.',
                    'Oxygen is a crucial by-product sustaining animal life.',
                  ],
                  formulaBox: '6CO₂ + 6H₂O  —(Sunlight / Chlorophyll)→  C₆H₁₂O₆ + 6O₂',
                  workedExample: 'Testing for starch: A leaf exposed to sunlight turns blue-black with iodine solution.',
                  diagramKey: 'photosynthesis',
                  diagramCaption: 'Inputs (CO₂, H₂O, Sunlight) entering chloroplast → Glucose + O₂ out.',
                  wikiLookupTitle: 'Photosynthesis',
                ),
              ],
              quiz: [
                SyllabusQuizItem(
                  question: 'Which gas is released during photosynthesis?',
                  options: ['Carbon dioxide', 'Nitrogen', 'Oxygen', 'Hydrogen'],
                  correctIndex: 2,
                  explanation: 'Photosynthesis consumes CO₂ and releases O₂ gas.',
                ),
              ],
            ),
            SyllabusChapter(
              id: 'c7_s_ch2',
              number: 2,
              title: 'Acids, Bases and Salts',
              overview: 'Indicators, litmus test, neutralization, and the pH scale.',
              topics: [
                SyllabusTopic(
                  id: 'c7_s_t2',
                  title: 'The pH Scale & Neutralization',
                  summary: 'Classify everyday substances accurately from pH 0 to 14.',
                  theoryParagraphs: [
                    'Acids taste sour and turn blue litmus paper red (e.g., lemon juice, vinegar, HCl).',
                    'Bases taste bitter, feel soapy, and turn red litmus paper blue (e.g., baking soda, soap, NaOH).',
                    'When an acid reacts with a base, they neutralize each other to form salt, water, and heat.',
                  ],
                  keyPoints: [
                    'pH < 7 is acidic, pH = 7 is neutral, pH > 7 is basic.',
                    'Antacids contain mild bases to neutralize excess stomach acid.',
                  ],
                  formulaBox: 'Acid + Base → Salt + Water + Heat\nNeutral point: pH = 7 (Pure Water)',
                  workedExample: 'HCl + NaOH → NaCl + H₂O (common table salt + water).',
                  diagramKey: 'ph_scale',
                  diagramCaption: 'Color-coded pH scale from strong acid (0) to neutral (7) to strong base (14).',
                  wikiLookupTitle: 'PH',
                ),
              ],
            ),
          ],
        ),
        SyllabusSubject(
          id: 'c7_maths',
          name: 'Mathematics',
          className: 'Class 7',
          iconKey: 'calculate',
          colorValue: 0xFF38BDF8,
          description: 'Integers, linear equations, lines & angles, triangle properties.',
          chapters: [
            SyllabusChapter(
              id: 'c7_m_ch1',
              number: 1,
              title: 'The Triangle and Its Properties',
              overview: 'Angle sum property, exterior angle theorem, and right-angle triangles.',
              topics: [
                SyllabusTopic(
                  id: 'c7_m_t1',
                  title: 'Pythagoras Theorem in Right Triangles',
                  summary: 'Find any unknown side length of a right-angled triangle.',
                  theoryParagraphs: [
                    'In a right-angled triangle, the side opposite the 90° angle is the longest side and is called the hypotenuse.',
                    'Pythagoras theorem states that the square of the hypotenuse equals the sum of the squares of the other two perpendicular sides.',
                  ],
                  keyPoints: [
                    'Common Pythagorean triples: (3, 4, 5), (5, 12, 13), (8, 15, 17).',
                    'Triangle inequality: sum of any two sides > third side.',
                  ],
                  formulaBox: 'a² + b² = c²\nc = √(a² + b²)',
                  workedExample: 'Sides a = 6 cm, b = 8 cm:\nc² = 36 + 64 = 100 → c = 10 cm.',
                  diagramKey: 'pythagoras',
                  diagramCaption: 'Right triangle showing base (b), height (a), and hypotenuse (c).',
                  wikiLookupTitle: 'Pythagorean theorem',
                ),
              ],
            ),
          ],
        ),
      ],
    ),

    // ==================== CLASS 8 ====================
    SyllabusClass(
      id: 'class_8',
      label: 'Class 8',
      board: 'NCERT / CBSE',
      tagline: 'Cell biology, force & pressure, sound waves, exponents & algebra.',
      colorValue: 0xFFF59E0B,
      subjects: [
        SyllabusSubject(
          id: 'c8_sci',
          name: 'Science',
          className: 'Class 8',
          iconKey: 'science',
          colorValue: 0xFFF59E0B,
          description: 'Cell structure, force & pressure, friction, sound, and light.',
          chapters: [
            SyllabusChapter(
              id: 'c8_s_ch1',
              number: 1,
              title: 'Cell — Structure and Functions',
              overview: 'Basic unit of life, organelles, and plant vs animal cells.',
              topics: [
                SyllabusTopic(
                  id: 'c8_s_t1',
                  title: 'Major Organelles of a Eukaryotic Cell',
                  summary: 'Understand the nucleus, cytoplasm, mitochondria & cell membrane.',
                  theoryParagraphs: [
                    'The cell is the fundamental structural and functional unit of every living organism, discovered by Robert Hooke in 1665.',
                    'The plasma membrane controls what enters and exits the cell. Inside lies the jelly-like cytoplasm holding specialized organelles.',
                    'The nucleus stores DNA and directs cell activities, while mitochondria generate ATP energy ("powerhouse of the cell").',
                  ],
                  keyPoints: [
                    'Plant cells have a rigid cell wall & chloroplasts; animal cells do not.',
                    'Plant cells usually contain one large central vacuole.',
                  ],
                  formulaBox: 'Cell → Tissue → Organ → Organ System → Organism',
                  workedExample: 'Why do muscle cells have extra mitochondria? High contraction activity demands continuous ATP energy.',
                  diagramKey: 'cell_structure',
                  diagramCaption: 'Labeled cell diagram: Cell Membrane, Nucleus (DNA), Mitochondria & Vacuole.',
                  wikiLookupTitle: 'Cell (biology)',
                ),
              ],
            ),
            SyllabusChapter(
              id: 'c8_s_ch2',
              number: 2,
              title: 'Sound & Wave Properties',
              overview: 'Vibration, amplitude, frequency, pitch, loudness & wavelength.',
              topics: [
                SyllabusTopic(
                  id: 'c8_s_t2',
                  title: 'Frequency, Amplitude & Wavelength',
                  summary: 'Measure how sound waves carry energy through a medium.',
                  theoryParagraphs: [
                    'Sound is produced by vibrating objects and requires a material medium (solid, liquid, or gas) — it cannot travel through a vacuum.',
                    'Amplitude determines loudness, while frequency (measured in Hertz, Hz) determines pitch.',
                    'Humans typically hear sounds from 20 Hz to 20,000 Hz.',
                  ],
                  keyPoints: [
                    'Higher frequency → shriller pitch.',
                    'Speed of sound is fastest in solids, slower in liquids, slowest in gases.',
                  ],
                  formulaBox: 'v = f × λ\nTime Period T = 1 / f',
                  workedExample: 'If f = 500 Hz and λ = 0.68 m → v = 500 × 0.68 = 340 m/s.',
                  diagramKey: 'wave',
                  diagramCaption: 'Transverse wave schematic highlighting crest, trough, and wavelength (λ).',
                  wikiLookupTitle: 'Wavelength',
                ),
              ],
            ),
          ],
        ),
      ],
    ),

    // ==================== CLASS 9 ====================
    SyllabusClass(
      id: 'class_9',
      label: 'Class 9',
      board: 'NCERT / CBSE',
      tagline: 'Laws of motion, atomic structure, polynomials & coordinate geometry.',
      colorValue: 0xFFEC4899,
      subjects: [
        SyllabusSubject(
          id: 'c9_phy',
          name: 'Physics',
          className: 'Class 9',
          iconKey: 'science',
          colorValue: 0xFFA855F7,
          description: 'Motion, force & Newton’s laws, gravitation, work & energy.',
          chapters: [
            SyllabusChapter(
              id: 'c9_p_ch1',
              number: 1,
              title: 'Force & Laws of Motion',
              overview: 'Inertia, F = ma, Newton’s third law & conservation of momentum.',
              topics: [
                SyllabusTopic(
                  id: 'c9_p_t1',
                  title: 'Newton’s Three Laws of Motion',
                  summary: 'Master inertia, acceleration, and action–reaction pairs with diagrams.',
                  theoryParagraphs: [
                    'First Law (Inertia): An object remains at rest or in uniform motion unless acted upon by a net external force.',
                    'Second Law: Rate of change of momentum is proportional to applied unbalanced force, yielding F = m × a.',
                    'Third Law: For every action force there is an equal and opposite reaction force acting on TWO DIFFERENT objects simultaneously.',
                  ],
                  keyPoints: [
                    'SI unit of force is Newton (1 N = 1 kg·m/s²).',
                    'Action and reaction NEVER cancel because they act on separate bodies.',
                    'Momentum p = m × v is conserved in isolated collisions.',
                  ],
                  formulaBox: 'F = m × a\np = m × v\nF_AB = -F_BA',
                  workedExample: 'A 5 kg box accelerates at 3 m/s².\nForce F = 5 × 3 = 15 N.',
                  examTip: 'Classic board question: Why does a gun recoil backward when a bullet fires forward? Conservation of momentum + 3rd law!',
                  diagramKey: 'newtons_third_law',
                  diagramCaption: 'Action–reaction force pair acting on Object A and Object B.',
                  wikiLookupTitle: 'Newton\'s laws of motion',
                ),
              ],
              quiz: [
                SyllabusQuizItem(
                  question: 'Why don’t action and reaction forces cancel out?',
                  options: [
                    'One is weaker',
                    'They act on two different bodies',
                    'They act in the same direction',
                    'They act at different times',
                  ],
                  correctIndex: 1,
                  explanation: 'Two forces cancel only when applied to the same object.',
                ),
                SyllabusQuizItem(
                  question: 'A 4 kg mass accelerates at 2.5 m/s². What is the net force?',
                  options: ['6.5 N', '10 N', '1.6 N', '20 N'],
                  correctIndex: 1,
                  explanation: 'F = m × a = 4 × 2.5 = 10 N.',
                ),
              ],
            ),
          ],
        ),
        SyllabusSubject(
          id: 'c9_chem',
          name: 'Chemistry',
          className: 'Class 9',
          iconKey: 'science',
          colorValue: 0xFFEC4899,
          description: 'Matter, atoms & molecules, Bohr atomic model.',
          chapters: [
            SyllabusChapter(
              id: 'c9_c_ch1',
              number: 1,
              title: 'Structure of the Atom',
              overview: 'Protons, neutrons, electrons, Bohr shells & valency.',
              topics: [
                SyllabusTopic(
                  id: 'c9_c_t1',
                  title: 'Bohr’s Model & Electron Shells',
                  summary: 'Learn how electrons fill K, L, M shells around the nucleus.',
                  theoryParagraphs: [
                    'An atom has a tiny, dense, positively charged nucleus containing protons (p⁺) and neutral neutrons (n⁰).',
                    'Negatively charged electrons (e⁻) revolve around the nucleus in fixed energy orbits called K, L, M, N shells without radiating energy.',
                    'Maximum electrons in shell n is given by 2n²: K holds 2, L holds 8, M holds 18.',
                  ],
                  keyPoints: [
                    'Atomic Number (Z) = number of protons.',
                    'Mass Number (A) = protons + neutrons.',
                    'Valency = electrons lost, gained, or shared to achieve an octet (8).',
                  ],
                  formulaBox: 'Max electrons in shell n = 2n²\nK(n=1) = 2,  L(n=2) = 8,  M(n=3) = 18',
                  workedExample: 'Sodium (Z=11): electronic configuration = 2, 8, 1 → Valency = 1 (loses 1 e⁻).',
                  diagramKey: 'atom_bohr',
                  diagramCaption: 'Bohr model: central nucleus (p⁺, n⁰) surrounded by concentric electron shells.',
                  wikiLookupTitle: 'Bohr model',
                ),
              ],
            ),
          ],
        ),
      ],
    ),

    // ==================== CLASS 10 ====================
    SyllabusClass(
      id: 'class_10',
      label: 'Class 10',
      board: 'NCERT / CBSE Board',
      tagline: 'High-yield Board Exam chapters: Quadratics, Trigonometry, Electricity, Acids & Life Processes.',
      colorValue: 0xFF7C5CFC,
      subjects: [
        SyllabusSubject(
          id: 'c10_maths',
          name: 'Mathematics',
          className: 'Class 10',
          iconKey: 'calculate',
          colorValue: 0xFF7C5CFC,
          description: 'Quadratic equations, Trigonometry, AP, Coordinate Geometry & Statistics.',
          chapters: [
            SyllabusChapter(
              id: 'c10_m_ch1',
              number: 1,
              title: 'Quadratic Equations',
              overview: 'Standard form, discriminant, nature of roots, and parabola graph.',
              topics: [
                SyllabusTopic(
                  id: 'c10_m_t1',
                  title: 'Quadratic Formula & Nature of Roots',
                  summary: 'Solve ax² + bx + c = 0 accurately and classify roots using Δ.',
                  theoryParagraphs: [
                    'A quadratic equation has the standard form ax² + bx + c = 0 where a ≠ 0. Its graph is a smooth U-shaped curve called a parabola.',
                    'The discriminant D = b² − 4ac tells you immediately how many real x-intercepts (roots) exist without even solving the equation.',
                    'If D > 0: two distinct real roots. If D = 0: two equal real roots. If D < 0: no real roots.',
                  ],
                  keyPoints: [
                    'Sum of roots: α + β = −b / a',
                    'Product of roots: α × β = c / a',
                    'Vertex lies at x = −b / (2a).',
                  ],
                  formulaBox: 'x = (−b ± √(b² − 4ac)) / (2a)\nDiscriminant: D = b² − 4ac',
                  workedExample: 'Solve x² − 5x + 6 = 0:\nD = 25 − 24 = 1 → x = (5 ± 1) / 2 → x = 3 or x = 2.',
                  examTip: 'Always check whether D ≥ 0 first in "find k for equal roots" Board questions — just set b² − 4ac = 0!',
                  diagramKey: 'parabola',
                  diagramCaption: 'Parabola y = ax² + bx + c crossing the x-axis at roots α and β.',
                  wikiLookupTitle: 'Quadratic formula',
                ),
              ],
              quiz: [
                SyllabusQuizItem(
                  question: 'If discriminant D = b² − 4ac = 0, the quadratic equation has:',
                  options: ['No real roots', 'Two equal real roots', 'Two distinct real roots', 'Infinite roots'],
                  correctIndex: 1,
                  explanation: 'When D = 0, ±√D becomes 0 so both roots equal −b/(2a).',
                ),
              ],
            ),
            SyllabusChapter(
              id: 'c10_m_ch2',
              number: 2,
              title: 'Introduction to Trigonometry',
              overview: 'sin, cos, tan ratios, standard angles (0°–90°), and core identities.',
              topics: [
                SyllabusTopic(
                  id: 'c10_m_t2',
                  title: 'Trigonometric Ratios & Core Identities',
                  summary: 'Master SOH-CAH-TOA and the 3 fundamental Pythagorean identities.',
                  theoryParagraphs: [
                    'In a right triangle with acute angle θ, trigonometric ratios relate angles directly to side ratios.',
                    'Sine (Opposite/Hypotenuse), Cosine (Adjacent/Hypotenuse), and Tangent (Opposite/Adjacent) remain constant regardless of triangle scale.',
                  ],
                  keyPoints: [
                    'sin 30° = 1/2, sin 45° = 1/√2, sin 60° = √3/2',
                    'tan θ = sin θ / cos θ',
                    'cosec θ = 1/sin θ, sec θ = 1/cos θ, cot θ = 1/tan θ',
                  ],
                  formulaBox: 'sin²θ + cos²θ = 1\n1 + tan²θ = sec²θ\n1 + cot²θ = cosec²θ',
                  workedExample: 'If sin θ = 3/5, then cos θ = √(1 − 9/25) = 4/5 and tan θ = 3/4.',
                  diagramKey: 'trig_triangle',
                  diagramCaption: 'Right-triangle geometry linking angle θ to sin, cos, and tan.',
                  wikiLookupTitle: 'Trigonometry',
                ),
              ],
            ),
          ],
        ),
        SyllabusSubject(
          id: 'c10_sci',
          name: 'Science (Physics + Chem + Bio)',
          className: 'Class 10',
          iconKey: 'science',
          colorValue: 0xFF10B981,
          description: 'Electricity (Ohm’s Law), Chemical Reactions, Acids/Bases & Life Processes.',
          chapters: [
            SyllabusChapter(
              id: 'c10_s_ch1',
              number: 1,
              title: 'Electricity & Ohm’s Law',
              overview: 'Potential difference, current, resistance, series/parallel & power.',
              topics: [
                SyllabusTopic(
                  id: 'c10_s_t1',
                  title: 'Ohm’s Law, Series & Parallel Circuits',
                  summary: 'Compute voltage, current, equivalent resistance, and electric power.',
                  theoryParagraphs: [
                    'Ohm’s Law states that at constant temperature, current (I) flowing through a metallic conductor is directly proportional to the potential difference (V) across its ends.',
                    'In series, resistances add up (R = R₁ + R₂) and current is identical. In parallel, reciprocals add (1/R = 1/R₁ + 1/R₂) and voltage is identical.',
                  ],
                  keyPoints: [
                    'SI units: Voltage (V), Current (A), Resistance (Ω), Power (W).',
                    'Home appliances are wired in parallel so each gets full 220 V independently.',
                  ],
                  formulaBox: 'V = I × R\nP = V × I = I²R = V²/R\nSeries: R = R₁ + R₂  |  Parallel: 1/R = 1/R₁ + 1/R₂',
                  workedExample: 'A 12 V battery drives a 4 Ω resistor → I = 12 / 4 = 3 A. Power P = 12 × 3 = 36 W.',
                  diagramKey: 'ohms_law',
                  diagramCaption: 'Closed circuit loop connecting battery (V), current (I), and resistor (R).',
                  wikiLookupTitle: 'Ohm\'s law',
                ),
              ],
              quiz: [
                SyllabusQuizItem(
                  question: 'Two 6 Ω resistors connected in parallel have equivalent resistance:',
                  options: ['12 Ω', '3 Ω', '6 Ω', '1.5 Ω'],
                  correctIndex: 1,
                  explanation: '1/R = 1/6 + 1/6 = 2/6 = 1/3 → R = 3 Ω.',
                ),
              ],
            ),
          ],
        ),
      ],
    ),

    // ==================== CLASS 11 ====================
    SyllabusClass(
      id: 'class_11',
      label: 'Class 11',
      board: 'NCERT / JEE Foundation',
      tagline: 'Vectors, kinematics, thermodynamics, waves, calculus limits & Python CS.',
      colorValue: 0xFF38BDF8,
      subjects: [
        SyllabusSubject(
          id: 'c11_phy',
          name: 'Physics',
          className: 'Class 11',
          iconKey: 'science',
          colorValue: 0xFF38BDF8,
          description: 'Kinematics, Laws of Motion, Work-Energy, Oscillations & Waves.',
          chapters: [
            SyllabusChapter(
              id: 'c11_p_ch1',
              number: 1,
              title: 'Laws of Motion & Friction',
              overview: 'Free-body diagrams, normal reaction, tension & static/kinetic friction.',
              topics: [
                SyllabusTopic(
                  id: 'c11_p_t1',
                  title: 'Free-Body Diagrams & Newton’s 3rd Law',
                  summary: 'Isolate forces cleanly on every interacting body to solve JEE numericals.',
                  theoryParagraphs: [
                    'A Free-Body Diagram (FBD) isolates a single object and draws every external force acting ON it (weight mg, normal N, tension T, friction f).',
                    'Never place reaction forces acting on another body inside the same FBD.',
                  ],
                  keyPoints: [
                    'Static friction adjusts up to f_max = μ_s N.',
                    'Net force along an axis equals mass × acceleration along that axis.',
                  ],
                  formulaBox: 'ΣF_x = m·a_x,   ΣF_y = m·a_y\nf_max = μ_s × N',
                  workedExample: 'Block of 10 kg on μ=0.2 floor (g=10): f_max = 0.2 × 100 = 20 N.',
                  diagramKey: 'newtons_third_law',
                  diagramCaption: 'Separate Object A and Object B force vectors.',
                  wikiLookupTitle: 'Free body diagram',
                ),
              ],
            ),
          ],
        ),
        SyllabusSubject(
          id: 'c11_cs',
          name: 'Computer Science (Python)',
          className: 'Class 11',
          iconKey: 'code',
          colorValue: 0xFF7C5CFC,
          description: 'Python fundamentals, control flow, strings, lists, tuples & dictionaries.',
          chapters: [
            SyllabusChapter(
              id: 'c11_cs_ch1',
              number: 1,
              title: 'Data Structures in Python',
              overview: 'Lists, indexing, slicing, dictionaries & time complexity intuition.',
              topics: [
                SyllabusTopic(
                  id: 'c11_cs_t1',
                  title: 'Arrays / Lists & Hash Dictionaries',
                  summary: 'Understand contiguous memory indexing vs key-value hash lookup.',
                  theoryParagraphs: [
                    'A Python list holds ordered elements indexed from 0, allowing O(1) random access by index.',
                    'A dictionary stores key → value pairs using a hash table, giving average O(1) lookup regardless of size.',
                  ],
                  keyPoints: [
                    'Negative index -1 accesses the last element.',
                    'Use dict.get(key, default) to prevent KeyError.',
                  ],
                  formulaBox: 'list[start:stop:step]  (stop excluded)\ndict[key] → average O(1) lookup',
                  workedExample: 'nums = [2, 7, 11, 15]\nprint(nums[0] + nums[1])  # 9',
                  diagramKey: 'array_memory',
                  diagramCaption: 'Indexed memory layout giving instant O(1) access by position.',
                  wikiLookupTitle: 'Python (programming language)',
                ),
              ],
            ),
          ],
        ),
      ],
    ),

    // ==================== CLASS 12 ====================
    SyllabusClass(
      id: 'class_12',
      label: 'Class 12',
      board: 'NCERT / Board + JEE/NEET',
      tagline: 'Electrostatics, Current Electricity, Calculus, Organic Chemistry & CS SQL/Python.',
      colorValue: 0xFFA855F7,
      subjects: [
        SyllabusSubject(
          id: 'c12_phy',
          name: 'Physics',
          className: 'Class 12',
          iconKey: 'science',
          colorValue: 0xFFA855F7,
          description: 'Current electricity, Kirchhoff laws, Optics, Atoms & Semiconductors.',
          chapters: [
            SyllabusChapter(
              id: 'c12_p_ch1',
              number: 1,
              title: 'Current Electricity & Circuits',
              overview: 'Drift velocity, Ohm’s law, resistivity & Kirchhoff’s laws.',
              topics: [
                SyllabusTopic(
                  id: 'c12_p_t1',
                  title: 'Ohm’s Law, Internal Resistance & Power',
                  summary: 'Solve real battery + load circuits cleanly for Boards and JEE.',
                  theoryParagraphs: [
                    'A real battery has an EMF (ε) and internal resistance (r), so terminal voltage drops under load: V = ε − Ir.',
                    'Kirchhoff’s Junction Rule (KCL) expresses conservation of charge (ΣI_in = ΣI_out), while Loop Rule (KVL) expresses conservation of energy (ΣV = 0).',
                  ],
                  keyPoints: [
                    'Resistivity ρ depends on material & temperature, NOT dimensions.',
                    'R = ρ × L / A.',
                  ],
                  formulaBox: 'V = ε − I·r\nI = ε / (R + r)\nR = ρL / A',
                  workedExample: 'Battery ε=12V, r=1Ω drives R=5Ω → I = 12/6 = 2 A, terminal V = 12−2 = 10 V.',
                  diagramKey: 'ohms_law',
                  diagramCaption: 'Complete circuit model illustrating voltage, current & resistance.',
                  wikiLookupTitle: 'Kirchhoff\'s circuit laws',
                ),
              ],
            ),
          ],
        ),
        SyllabusSubject(
          id: 'c12_cs',
          name: 'Computer Science (SQL & DSA)',
          className: 'Class 12',
          iconKey: 'storage',
          colorValue: 0xFF10B981,
          description: 'Functions, file handling, stacks/queues & complete SQL queries.',
          chapters: [
            SyllabusChapter(
              id: 'c12_cs_ch1',
              number: 1,
              title: 'Structured Query Language (SQL)',
              overview: 'SELECT, WHERE, GROUP BY, HAVING, ORDER BY & Joins.',
              topics: [
                SyllabusTopic(
                  id: 'c12_cs_t1',
                  title: 'SQL Execution Order & GROUP BY',
                  summary: 'Understand why WHERE filters rows while HAVING filters groups.',
                  theoryParagraphs: [
                    'SQL queries are declarative: you specify what you want, and the database engine executes clauses in a strict logical order starting with FROM.',
                    'GROUP BY buckets rows sharing identical values so aggregate functions (COUNT, SUM, AVG, MAX, MIN) run per bucket.',
                  ],
                  keyPoints: [
                    'Execution: FROM → WHERE → GROUP BY → HAVING → SELECT → ORDER BY.',
                    'Use NULL checks with IS NULL, never = NULL.',
                  ],
                  formulaBox: 'SELECT dept, COUNT(*)\nFROM emp WHERE active=1\nGROUP BY dept HAVING COUNT(*) >= 2;',
                  workedExample: 'Find departments with 5+ active engineers by filtering active=1 in WHERE and COUNT(*)>=5 in HAVING.',
                  diagramKey: 'sql_pipeline',
                  diagramCaption: 'Logical SQL pipeline from table load to final sorted output.',
                  wikiLookupTitle: 'SQL',
                ),
              ],
              quiz: [
                SyllabusQuizItem(
                  question: 'Which SQL clause filters groups created by GROUP BY?',
                  options: ['WHERE', 'HAVING', 'ORDER BY', 'LIMIT'],
                  correctIndex: 1,
                  explanation: 'HAVING filters aggregated groups after GROUP BY executes.',
                ),
              ],
            ),
          ],
        ),
      ],
    ),
  ];

  static SyllabusClass byLabel(String label) {
    final lower = label.toLowerCase();
    return classes.firstWhere(
      (c) => lower.contains(c.label.toLowerCase()),
      orElse: () => classes.firstWhere((c) => c.id == 'class_10'),
    );
  }
}
