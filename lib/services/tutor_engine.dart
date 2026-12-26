import 'dart:convert';
import 'package:http/http.dart' as http;

/// Context-aware AI Personal Tutor.
/// Uses an optional user-provided Gemini or OpenAI-compatible API key for live
/// responses, and falls back smoothly to a rich built-in pedagogical tutor.
class TutorEngine {
  static Future<String> reply({
    required String prompt,
    required String mode,
    required String skillTitle,
    required List<String> weakTopics,
    required int xp,
    required int streakDays,
    String apiProvider = 'gemini',
    String apiKey = '',
  }) async {
    final trimmedKey = apiKey.trim();
    if (trimmedKey.isNotEmpty) {
      final live = await _callLiveApi(
        prompt: prompt,
        mode: mode,
        skillTitle: skillTitle,
        weakTopics: weakTopics,
        provider: apiProvider,
        apiKey: trimmedKey,
      );
      if (live != null && live.trim().isNotEmpty) {
        return live.trim();
      }
    }
    return _offlineTutorReply(
      prompt: prompt,
      mode: mode,
      skillTitle: skillTitle,
      weakTopics: weakTopics,
      xp: xp,
      streakDays: streakDays,
    );
  }

  static Future<String?> _callLiveApi({
    required String prompt,
    required String mode,
    required String skillTitle,
    required List<String> weakTopics,
    required String provider,
    required String apiKey,
  }) async {
    final sysPrompt =
        'You are SKILLVERSE AI Personal Tutor. Teach step-by-step instead of just dumping answers. '
        'Current skill context: $skillTitle. Teaching mode: $mode. '
        'Learner weak areas: ${weakTopics.isEmpty ? "none yet" : weakTopics.join(", ")}. '
        'Keep responses crisp, well-structured, and end with 1 quick check-for-understanding question.';

    try {
      if (provider == 'gemini') {
        final uri = Uri.parse(
          'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=$apiKey',
        );
        final res = await http
            .post(
              uri,
              headers: {'Content-Type': 'application/json'},
              body: jsonEncode({
                'contents': [
                  {
                    'parts': [
                      {'text': '$sysPrompt\n\nStudent question: $prompt'}
                    ]
                  }
                ]
              }),
            )
            .timeout(const Duration(seconds: 20));
        if (res.statusCode == 200) {
          final data = jsonDecode(res.body) as Map<String, dynamic>;
          final candidates = data['candidates'] as List?;
          if (candidates != null && candidates.isNotEmpty) {
            final parts = (candidates.first['content']?['parts'] as List?);
            if (parts != null && parts.isNotEmpty) {
              return parts.first['text'] as String?;
            }
          }
        }
      } else {
        final uri = Uri.parse('https://api.openai.com/v1/chat/completions');
        final res = await http
            .post(
              uri,
              headers: {
                'Content-Type': 'application/json',
                'Authorization': 'Bearer $apiKey',
              },
              body: jsonEncode({
                'model': 'gpt-4o-mini',
                'messages': [
                  {'role': 'system', 'content': sysPrompt},
                  {'role': 'user', 'content': prompt},
                ],
                'temperature': 0.5,
              }),
            )
            .timeout(const Duration(seconds: 20));
        if (res.statusCode == 200) {
          final data = jsonDecode(res.body) as Map<String, dynamic>;
          final choices = data['choices'] as List?;
          if (choices != null && choices.isNotEmpty) {
            return choices.first['message']?['content'] as String?;
          }
        }
      }
    } catch (_) {
      return null;
    }
    return null;
  }

  static String _offlineTutorReply({
    required String prompt,
    required String mode,
    required String skillTitle,
    required List<String> weakTopics,
    required int xp,
    required int streakDays,
  }) {
    final lower = prompt.toLowerCase();

    if (mode == 'Weak Areas' || lower.contains('weak')) {
      if (weakTopics.isEmpty) {
        return 'Great news — you have **zero flagged weak areas** right now! 🎉\n\n'
            'Your current streak is **$streakDays days** ($xp XP). To challenge your mastery, open **Assessments** inside **$skillTitle** or solve a Medium problem in **CodeArena**.\n\n'
            '**Next check:** Which topic inside $skillTitle feels least automatic without notes?';
      }
      return '### Adaptive Weak-Area Plan\n\n'
          'Based on your quiz performance, focus here first:\n'
          '${weakTopics.map((t) => '• **$t** — review the core lesson + retry 1 fresh question').join('\n')}\n\n'
          '**Strategy:** Spend 10 minutes explaining the concept aloud in simple English, then retake the quiz.\n\n'
          '**Check:** Want me to quiz you on **${weakTopics.first}** right now?';
    }

    if (mode == 'Quiz Me' || lower.contains('quiz me')) {
      return '### Quick Mastery Check — $skillTitle\n\n'
          '**Question:** Suppose a junior learner asks you to explain the *single most important trade-off* in **$skillTitle**.\n\n'
          '1. Pick one core concept you learned today.\n'
          '2. Explain **what problem it solves** in 1 sentence.\n'
          '3. Give **one edge case** where it breaks or slows down.\n\n'
          'Reply with your answer — I’ll grade your reasoning and give you a harder follow-up! *(Tip: Add a Gemini or OpenAI API key in Profile → Settings for unlimited dynamic AI tutoring.)*';
    }

    if (mode == 'Mock Interview' || lower.contains('interview')) {
      return '### Mock Technical Interview — $skillTitle\n\n'
          'Let’s simulate a real 10-minute screening round.\n\n'
          '**Interviewer:** "Walk me through a concrete problem you solved using **$skillTitle**. What alternative did you consider, how did you test edge cases, and what was the complexity or bottleneck?"\n\n'
          '**Structure tip (STAR + Engineering):**\n'
          '• **Goal & Constraints** (input size, latency, reliability)\n'
          '• **Approach & Trade-off** (why this beats brute force)\n'
          '• **Verification** (empty input, boundary case, monitoring)\n\n'
          'Send your response and I’ll critique it like a hiring engineer.';
    }

    if (lower.contains('newton')) {
      return '### Newton’s Third Law — Simple Intuition\n\n'
          '**Core idea:** Forces always come in equal, opposite pairs acting on **two different objects**.\n\n'
          '• **Real-life example:** When you jump off a boat, your legs push the boat **backward** — and the boat pushes you **forward** with the exact same force.\n'
          '• **Why they don’t cancel:** Two forces only cancel if they push on the *same* object. Here, one acts on the boat and the other acts on you!\n'
          '• **Formula:** `F_AB = -F_BA`\n\n'
          '**Quick Check:** A book rests on a table. Are its weight and the table’s normal force an action-reaction pair? Why or why not?';
    }

    if (lower.contains('two sum') || lower.contains('hash')) {
      return '### Two Sum — Thinking Like an Interviewer\n\n'
          '1. **Brute Force:** Nested loops check every pair → `O(n²)` time.\n'
          '2. **Key Insight:** For each number `n`, we only need to ask: *"Did I already see `target - n`?"*\n'
          '3. **Optimal Approach:** Store `{value: index}` in a Hash Map as you scan once → **`O(n)` time, `O(n)` space**.\n\n'
          '```python\nseen = {}\nfor i, n in enumerate(nums):\n    comp = target - n\n    if comp in seen:\n        return [seen[comp], i]\n    seen[n] = i\n```\n\n'
          '**Try it visually:** Open **Code → Visual Explainer → Two Sum Hash Map**!\n\n'
          '**Quick Check:** Why do we check `comp in seen` *before* inserting `seen[n] = i`?';
    }

    if (lower.contains('recursion') || lower.contains('factorial') || lower.contains('stack')) {
      return '### Understanding Recursion Without Confusion\n\n'
          'Every recursive function needs just **two rules**:\n'
          '1. **Base case:** When to stop immediately (e.g., `if n <= 1: return 1`).\n'
          '2. **Smaller subproblem:** Call yourself with strictly smaller input (`n - 1`).\n\n'
          'Think of the **Call Stack** like a stack of trays: each call pauses and waits for the tray above it to return its answer before unwinding.\n\n'
          '**Quick Check:** What happens if you forget the base case in `factorial(n)`?';
    }

    if (lower.contains('sql') || lower.contains('join') || lower.contains('having')) {
      return '### SQL Mental Model (Execution Order)\n\n'
          'Remember SQL runs in this logical order:\n'
          '`FROM → WHERE → GROUP BY → HAVING → SELECT → ORDER BY`\n\n'
          '• **WHERE** filters individual rows *before* grouping.\n'
          '• **HAVING** filters aggregated groups *after* grouping.\n'
          '• **LEFT JOIN** keeps every left-table row even when no right match exists.\n\n'
          '**Quick Check:** Why can’t you use an alias defined in `SELECT` inside your `WHERE` clause?';
    }

    if (lower.contains('plan') || mode == 'Study Plan') {
      return '### Personalized 7-Day Study Plan — $skillTitle\n\n'
          '• **Day 1–2:** Complete core modules + visualize 2 code traces.\n'
          '• **Day 3:** Practice 10–15 min of Flashcards (active recall).\n'
          '• **Day 4–5:** Solve 2 problems in **CodeArena** without peeking at hints.\n'
          '• **Day 6:** Complete the skill’s **Assessments** & clear any Weak Areas.\n'
          '• **Day 7:** Build the starter **Project** milestone & add it to your portfolio.\n\n'
          '**Quick Check:** How many minutes per day can you realistically commit this week?';
    }

    return '### Tutor Breakdown — $skillTitle ($mode)\n\n'
        'Let’s work through **"${prompt.length > 60 ? '${prompt.substring(0, 60)}…' : prompt}"** step by step:\n\n'
        '1. **Core Concept:** Start by stating what input you have and what exact output or behavior you want.\n'
        '2. **Simple Analogy:** Think of each step inside **$skillTitle** as one clean transformation — isolate the part that confuses you instead of memorizing everything at once.\n'
        '3. **Hands-On Rule:** Test one tiny concrete example right away, verify the result, then generalize.\n\n'
        '💡 *Tip: Connect a Gemini or OpenAI API key in **Profile → Settings** for live LLM tutoring tailored to any custom prompt.*\n\n'
        '**Check for understanding:** Which exact line, formula, or step feels fuzzy right now?';
  }
}
