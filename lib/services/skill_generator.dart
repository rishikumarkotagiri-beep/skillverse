import '../models/skill_models.dart';

/// Dynamic AI Curriculum Generator.
/// When a learner searches any skill not in the curated catalog, SKILLVERSE
/// synthesizes a complete structured workspace and persists it locally.
class SkillGenerator {
  static SkillWorkspaceData generateForTopic(String rawTopic) {
    final topic = rawTopic.trim();
    final slug = topic
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
    final id = slug.isEmpty ? 'custom_skill' : 'ai_$slug';

    final category = _inferCategory(topic.toLowerCase());
    final color = _inferColor(category);
    final iconKey = _inferIcon(category);

    return SkillWorkspaceData(
      id: id,
      title: topic,
      category: category,
      level: 'Beginner → Advanced',
      tagline:
          'AI-generated mastery workspace for $topic — structured lessons, practice, quizzes, and projects.',
      iconKey: iconKey,
      colorValue: color,
      estimatedHours: 22,
      prerequisites: const [],
      defaultVisualizerId: 'sum_list',
      isAiGenerated: true,
      modules: [
        SkillModule(
          id: '${id}_m1',
          title: 'Foundations of $topic',
          description: 'Core vocabulary, mental models, and why $topic matters in practice.',
          lessons: [
            SkillLesson(
              id: '${id}_l1',
              title: 'Core Concepts & Mental Model',
              minutes: 15,
              summary: 'Build a clear beginner-to-intermediate mental model for $topic.',
              simpleExplanation:
                  '$topic solves a specific family of real-world problems by breaking complexity into clear building blocks. Start by understanding the core input, transformation, and outcome — then practice one small example at a time.',
              deepDive:
                  'To reach production mastery in $topic, focus on three layers: (1) fundamentals and terminology, (2) standard workflows and trade-offs, and (3) diagnosing edge cases and failure modes. Pair every concept you read with an immediate hands-on exercise.',
              codeExample: '''# Study blueprint for $topic
steps = ["Fundamentals", "Guided Practice", "Mini Project"]
completed = 0

for s in steps:
    completed += 1
    print(f"Milestone {completed}: {s}")''',
              keyTakeaways: [
                'Master the 20% of $topic concepts that power 80% of real tasks.',
                'Teach concepts back in your own words to catch hidden gaps.',
                'Practice recall with quizzes instead of passively re-reading notes.',
              ],
              interviewTip: 'Be ready to describe a real scenario where you chose $topic over alternatives and explain the trade-off clearly.',
            ),
            SkillLesson(
              id: '${id}_l2',
              title: 'Practical Workflows & Best Practices',
              minutes: 20,
              summary: 'Move from theory to repeatable, clean execution in $topic.',
              simpleExplanation:
                  'Once you know the building blocks of $topic, follow a clean checklist: define the goal clearly, build the smallest working version first, verify outputs, and refine.',
              deepDive:
                  'Experienced practitioners in $topic standardize naming, isolate variables for debugging, automate repetitive verification, and measure quality objectively against clear success criteria.',
              codeExample: '''# Quality checklist tracker
checks = ["Clear goal", "Working prototype", "Verified output"]
total = 0

for c in checks:
    total += 1
    print("Passed:", c)''',
              keyTakeaways: [
                'Start with a minimal working example before scaling complexity.',
                'Keep a short notes log of mistakes and how you resolved them.',
              ],
              interviewTip: 'Walk interviewers through how you verify correctness and handle edge cases in $topic.',
            ),
          ],
        ),
        SkillModule(
          id: '${id}_m2',
          title: 'Applied Mastery & Interview Prep',
          description: 'Tackle intermediate scenarios, debugging, and real project architecture.',
          lessons: [
            SkillLesson(
              id: '${id}_l3',
              title: 'Debugging Common Pitfalls in $topic',
              minutes: 22,
              summary: 'Recognize and fix the mistakes beginners make most frequently.',
              simpleExplanation:
                  'Getting stuck is part of learning $topic! Instead of guessing randomly, check your assumptions one layer at a time and test the smallest failing piece.',
              deepDive:
                  'Maintain a structured troubleshooting routine: reproduce deterministically, isolate the failing component, inspect state/inputs, formulate one hypothesis, test it, and lock the fix with a regression check.',
              codeExample: '''# Structured problem isolation
stage = ["Reproduce", "Isolate", "Fix & Verify"]
for step in stage:
    print("Debug step:", step)''',
              keyTakeaways: [
                'Reproduce before fixing.',
                'Use the AI Tutor Socratic mode to reason through bugs without spoilers.',
              ],
              interviewTip: 'Strong engineers narrate their debugging hypothesis calmly rather than jumping straight to random edits.',
            ),
          ],
        ),
      ],
      quizzes: [
        QuizQuestion(
          id: '${id}_q1',
          topicTag: '$topic Core',
          question: 'What is the most effective way to achieve real mastery in $topic?',
          options: [
            'Passively watch 10 hours of videos at 2x speed',
            'Alternate concise learning with hands-on practice and active recall',
            'Memorize definitions without building examples',
            'Skip fundamentals and only copy templates',
          ],
          correctIndex: 1,
          explanation: 'Active recall + practical application builds durable understanding and exposes weak concepts early.',
        ),
        QuizQuestion(
          id: '${id}_q2',
          topicTag: '$topic Debugging',
          question: 'When something fails while applying $topic, what should you do FIRST?',
          options: [
            'Rewrite everything from scratch immediately',
            'Reproduce the issue consistently and isolate the smallest failing unit',
            'Ignore the warning and hope it disappears',
            'Change 5 things at the same time',
          ],
          correctIndex: 1,
          explanation: 'Reproducing and isolating lets you pinpoint the exact root cause quickly without introducing new bugs.',
        ),
      ],
      videos: [
        SkillVideoResource(
          title: '$topic Complete Crash Course',
          channel: 'Curated Search Playlist',
          duration: '45m+',
          url: 'https://www.youtube.com/results?search_query=${Uri.encodeComponent('$topic full tutorial for beginners')}',
          summary: 'Open curated beginner-to-intermediate tutorials for $topic on YouTube.',
          chapterNotes: [
            'Start with the fundamentals overview',
            'Pause and implement every example in Practice Playground',
            'Finish with a quick mastery quiz in Assessments',
          ],
        ),
      ],
      projects: [
        SkillProject(
          id: '${id}_p1',
          title: '$topic Starter Portfolio Project',
          level: 'Beginner',
          description: 'Apply core $topic concepts to build a clean, demonstrable mini-project.',
          estimatedTime: '3 hours',
          deliverables: [
            'Short problem statement & goal',
            'Working implementation covering core concepts',
            'README summarizing what you learned & trade-offs',
          ],
        ),
      ],
      flashcards: [
        FlashcardItem(
          id: '${id}_f1',
          front: 'What are the 3 pillars of mastering $topic?',
          back: '1) Clear mental model, 2) Hands-on repetition, 3) Explaining/debugging real edge cases.',
          tag: 'Mastery',
        ),
        FlashcardItem(
          id: '${id}_f2',
          front: 'How do you avoid tutorial hell when studying $topic?',
          back: 'Build one small independent project or quiz yourself right after every single lesson.',
          tag: 'Strategy',
        ),
      ],
    );
  }

  static String _inferCategory(String lower) {
    if (lower.contains('sql') || lower.contains('db') || lower.contains('postgres') || lower.contains('mongo')) {
      return 'Data & Backend';
    }
    if (lower.contains('ai') || lower.contains('ml') || lower.contains('llm') || lower.contains('data') || lower.contains('prompt')) {
      return 'AI & Data';
    }
    if (lower.contains('test') || lower.contains('qa') || lower.contains('docker') || lower.contains('kube') || lower.contains('cloud') || lower.contains('aws') || lower.contains('devops') || lower.contains('cyber')) {
      return 'Testing & DevOps';
    }
    if (lower.contains('react') || lower.contains('web') || lower.contains('html') || lower.contains('css') || lower.contains('flutter') || lower.contains('next')) {
      return 'Web Development';
    }
    if (lower.contains('math') || lower.contains('phys') || lower.contains('chem') || lower.contains('bio') || lower.contains('jee') || lower.contains('neet') || lower.contains('history')) {
      return 'School & Science';
    }
    if (lower.contains('dsa') || lower.contains('algo') || lower.contains('system design')) {
      return 'Computer Science';
    }
    return 'Programming';
  }

  static int _inferColor(String category) {
    switch (category) {
      case 'Data & Backend':
        return 0xFF10B981;
      case 'AI & Data':
        return 0xFFEC4899;
      case 'Testing & DevOps':
        return 0xFF22C55E;
      case 'Web Development':
        return 0xFF60A5FA;
      case 'School & Science':
        return 0xFFA855F7;
      case 'Computer Science':
        return 0xFF38BDF8;
      default:
        return 0xFF7C5CFC;
    }
  }

  static String _inferIcon(String category) {
    switch (category) {
      case 'Data & Backend':
        return 'storage';
      case 'AI & Data':
        return 'auto_awesome';
      case 'Testing & DevOps':
        return 'bug_report';
      case 'Web Development':
        return 'web';
      case 'School & Science':
        return 'science';
      case 'Computer Science':
        return 'account_tree';
      default:
        return 'code';
    }
  }
}
