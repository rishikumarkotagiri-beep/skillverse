import '../models/syllabus_models.dart';

/// Complete 18-problem real LeetCode-style bank with real problem numbers,
/// starter templates, reference editorial solutions, diagram keys,
/// and REAL executable Python & JavaScript test harnesses for Wandbox!
class LeetCodeBank {
  static List<LeetCodeProblem> _problems = List<LeetCodeProblem>.from(_seedProblems);

  static List<LeetCodeProblem> get problems => _problems;

  static void replaceProblems(List<LeetCodeProblem> loaded) {
    _problems = loaded;
  }

  static const List<LeetCodeProblem> _seedProblems = [
    LeetCodeProblem(
      number: 1,
      id: 'lc_1_two_sum',
      title: 'Two Sum',
      difficulty: 'Easy',
      topics: ['Array', 'Hash Table'],
      companies: ['Google', 'Amazon', 'Meta'],
      acceptanceRate: '54.2%',
      description:
          'Given an array of integers `nums` and an integer `target`, return indices of the two numbers such that they add up to `target`.\n\nEach input has exactly one solution, and you may not use the same element twice.',
      examples: [
        'Input: nums = [2, 7, 11, 15], target = 9\nOutput: [0, 1]\nExplanation: nums[0] + nums[1] == 9.',
        'Input: nums = [3, 2, 4], target = 6\nOutput: [1, 2]',
      ],
      constraints: ['2 <= nums.length <= 10⁴', '-10⁹ <= nums[i] <= 10⁹'],
      starterCode: {
        'Python': 'def two_sum(nums, target):\n    # Write your O(n) solution here\n    seen = {}\n    for i, n in enumerate(nums):\n        comp = target - n\n        if comp in seen:\n            return [seen[comp], i]\n        seen[n] = i\n    return []',
        'JavaScript': 'function twoSum(nums, target) {\n  const seen = new Map();\n  for (let i = 0; i < nums.length; i++) {\n    const comp = target - nums[i];\n    if (seen.has(comp)) return [seen.get(comp), i];\n    seen.set(nums[i], i);\n  }\n  return [];\n}',
        'Java': 'import java.util.*;\npublic class prog {\n  static int[] twoSum(int[] nums, int target) {\n    Map<Integer, Integer> map = new HashMap<>();\n    for (int i = 0; i < nums.length; i++) {\n      int comp = target - nums[i];\n      if (map.containsKey(comp)) return new int[]{map.get(comp), i};\n      map.put(nums[i], i);\n    }\n    return new int[]{};\n  }\n  public static void main(String[] args) {\n    System.out.println(Arrays.toString(twoSum(new int[]{2,7,11,15}, 9)));\n  }\n}',
        'C++': '#include <iostream>\n#include <vector>\n#include <unordered_map>\nusing namespace std;\nint main() {\n  vector<int> nums = {2, 7, 11, 15}; int target = 9;\n  unordered_map<int, int> seen;\n  for (int i = 0; i < nums.size(); i++) {\n    int c = target - nums[i];\n    if (seen.count(c)) { cout << "[" << seen[c] << ", " << i << "]\\n"; return 0; }\n    seen[nums[i]] = i;\n  }\n}',
      },
      solutionCode: {
        'Python': 'def two_sum(nums, target):\n    seen = {}\n    for i, n in enumerate(nums):\n        comp = target - n\n        if comp in seen:\n            return [seen[comp], i]\n        seen[n] = i\n    return []',
      },
      pythonTestHarness: '''
assert two_sum([2,7,11,15], 9) == [0, 1], "Failed case 1"
assert two_sum([3,2,4], 6) == [1, 2], "Failed case 2"
assert two_sum([3,3], 6) == [0, 1], "Failed hidden case 3"
print("ACCEPTED: 3/3 test cases passed!")''',
      jsTestHarness: '''
if (JSON.stringify(twoSum([2,7,11,15],9)) === "[0,1]" && JSON.stringify(twoSum([3,2,4],6)) === "[1,2]" && JSON.stringify(twoSum([3,3],6)) === "[0,1]")
  console.log("ACCEPTED: 3/3 test cases passed!");
else { console.error("Wrong Answer"); process.exit(1); }''',
      hints: [
        'Use a hash map to remember each value and its index as you scan once.',
        'Before inserting nums[i], check if (target - nums[i]) already exists in the map.',
      ],
      editorial: 'Single-pass Hash Map: for every element n, compute complement = target - n. If found in seen, return [seen[complement], i]. Otherwise record seen[n] = i.',
      timeComplexity: 'O(n)',
      spaceComplexity: 'O(n)',
      diagramKey: 'hash_table',
      xpReward: 50,
    ),
    LeetCodeProblem(
      number: 9,
      id: 'lc_9_palindrome_num',
      title: 'Palindrome Number',
      difficulty: 'Easy',
      topics: ['Math'],
      companies: ['Amazon', 'Apple'],
      acceptanceRate: '57.8%',
      description: 'Given an integer `x`, return `true` if `x` is a palindrome, and `false` otherwise.',
      examples: ['Input: x = 121\nOutput: true', 'Input: x = -121\nOutput: false'],
      constraints: ['-2³¹ <= x <= 2³¹ - 1'],
      starterCode: {
        'Python': 'def is_palindrome(x):\n    if x < 0:\n        return False\n    s = str(x)\n    return s == s[::-1]',
        'JavaScript': 'function isPalindrome(x) {\n  if (x < 0) return false;\n  const s = String(x);\n  return s === s.split("").reverse().join("");\n}',
      },
      solutionCode: {
        'Python': 'def is_palindrome(x):\n    if x < 0 or (x % 10 == 0 and x != 0):\n        return False\n    rev = 0\n    while x > rev:\n        rev = rev * 10 + x % 10\n        x //= 10\n    return x == rev or x == rev // 10',
      },
      pythonTestHarness: '''
assert is_palindrome(121) is True
assert is_palindrome(-121) is False
assert is_palindrome(10) is False
assert is_palindrome(1221) is True
print("ACCEPTED: 4/4 test cases passed!")''',
      jsTestHarness: '''
if (isPalindrome(121) && !isPalindrome(-121) && !isPalindrome(10) && isPalindrome(1221))
  console.log("ACCEPTED: 4/4 test cases passed!");
else { console.error("Wrong Answer"); process.exit(1); }''',
      hints: ['Negative numbers are never palindromes.', 'Bonus: reverse only half of the digits in O(1) extra space.'],
      editorial: 'Reverse the second half of the number mathematically using %10 and //10 until rev >= x.',
      timeComplexity: 'O(log₁₀ n)',
      spaceComplexity: 'O(1)',
      diagramKey: 'array_memory',
      xpReward: 40,
    ),
    LeetCodeProblem(
      number: 20,
      id: 'lc_20_valid_parens',
      title: 'Valid Parentheses',
      difficulty: 'Easy',
      topics: ['String', 'Stack'],
      companies: ['Meta', 'Bloomberg', 'Amazon'],
      acceptanceRate: '41.3%',
      description: 'Given a string `s` containing only `(`, `)`, `{`, `}`, `[` and `]`, determine if the input string is valid.',
      examples: ['Input: s = "()[]{}"\nOutput: true', 'Input: s = "(]"\nOutput: false'],
      constraints: ['1 <= s.length <= 10⁴'],
      starterCode: {
        'Python': 'def is_valid(s):\n    stack = []\n    pairs = {")": "(", "]": "[", "}": "{"}\n    for ch in s:\n        if ch in pairs:\n            if not stack or stack.pop() != pairs[ch]:\n                return False\n        else:\n            stack.append(ch)\n    return len(stack) == 0',
        'JavaScript': 'function isValid(s) {\n  const st = [];\n  const pairs = { ")": "(", "]": "[", "}": "{" };\n  for (const ch of s) {\n    if (pairs[ch]) {\n      if (st.pop() !== pairs[ch]) return false;\n    } else st.push(ch);\n  }\n  return st.length === 0;\n}',
      },
      solutionCode: {
        'Python': 'def is_valid(s):\n    stack = []\n    pairs = {")": "(", "]": "[", "}": "{"}\n    for ch in s:\n        if ch in pairs:\n            if not stack or stack.pop() != pairs[ch]:\n                return False\n        else:\n            stack.append(ch)\n    return not stack',
      },
      pythonTestHarness: '''
assert is_valid("()[]{}") is True
assert is_valid("(]") is False
assert is_valid("([{}])") is True
assert is_valid("(") is False
print("ACCEPTED: 4/4 test cases passed!")''',
      jsTestHarness: '''
if (isValid("()[]{}") && !isValid("(]") && isValid("([{}])") && !isValid("("))
  console.log("ACCEPTED: 4/4 test cases passed!");
else { console.error("Wrong Answer"); process.exit(1); }''',
      hints: ['LIFO Stack always gives you the most recently opened unmatched bracket.'],
      editorial: 'Push opening brackets. On closing brackets, verify stack top matches the expected opener. Stack must be empty at the end.',
      timeComplexity: 'O(n)',
      spaceComplexity: 'O(n)',
      diagramKey: 'stack_queue',
      xpReward: 50,
    ),
    LeetCodeProblem(
      number: 53,
      id: 'lc_53_max_subarray',
      title: 'Maximum Subarray',
      difficulty: 'Medium',
      topics: ['Array', 'Dynamic Programming'],
      companies: ['Microsoft', 'Amazon', 'LinkedIn'],
      acceptanceRate: '51.4%',
      description: 'Given an integer array `nums`, find the contiguous subarray with the largest sum and return its sum.',
      examples: ['Input: nums = [-2,1,-3,4,-1,2,1,-5,4]\nOutput: 6\nExplanation: [4,-1,2,1] = 6.'],
      constraints: ['1 <= nums.length <= 10⁵'],
      starterCode: {
        'Python': 'def max_subarray(nums):\n    cur = best = nums[0]\n    for n in nums[1:]:\n        cur = max(n, cur + n)\n        best = max(best, cur)\n    return best',
        'JavaScript': 'function maxSubArray(nums) {\n  let cur = nums[0], best = nums[0];\n  for (let i = 1; i < nums.length; i++) {\n    cur = Math.max(nums[i], cur + nums[i]);\n    best = Math.max(best, cur);\n  }\n  return best;\n}',
      },
      solutionCode: {
        'Python': 'def max_subarray(nums):\n    cur = best = nums[0]\n    for n in nums[1:]:\n        cur = max(n, cur + n)\n        best = max(best, cur)\n    return best',
      },
      pythonTestHarness: '''
assert max_subarray([-2,1,-3,4,-1,2,1,-5,4]) == 6
assert max_subarray([1]) == 1
assert max_subarray([-3,-1,-2]) == -1
print("ACCEPTED: 3/3 test cases passed!")''',
      jsTestHarness: '''
if (maxSubArray([-2,1,-3,4,-1,2,1,-5,4])===6 && maxSubArray([1])===1 && maxSubArray([-3,-1,-2])===-1)
  console.log("ACCEPTED: 3/3 test cases passed!");
else { console.error("Wrong Answer"); process.exit(1); }''',
      hints: ['Kadane’s Algorithm: drop negative prefix sums by choosing max(n, cur + n).'],
      editorial: 'At each element decide whether to extend the running subarray or restart fresh at n. Track global maximum.',
      timeComplexity: 'O(n)',
      spaceComplexity: 'O(1)',
      diagramKey: 'array_memory',
      xpReward: 90,
    ),
    LeetCodeProblem(
      number: 56,
      id: 'lc_56_merge_intervals',
      title: 'Merge Intervals',
      difficulty: 'Medium',
      topics: ['Array', 'Sorting'],
      companies: ['Google', 'Uber', 'Salesforce'],
      acceptanceRate: '48.1%',
      description: 'Given an array of intervals `[start, end]`, merge all overlapping intervals and return the non-overlapping intervals.',
      examples: ['Input: [[1,3],[2,6],[8,10],[15,18]]\nOutput: [[1,6],[8,10],[15,18]]'],
      constraints: ['1 <= intervals.length <= 10⁴'],
      starterCode: {
        'Python': 'def merge(intervals):\n    intervals.sort(key=lambda x: x[0])\n    res = [intervals[0]]\n    for s, e in intervals[1:]:\n        if s <= res[-1][1]:\n            res[-1][1] = max(res[-1][1], e)\n        else:\n            res.append([s, e])\n    return res',
      },
      solutionCode: {
        'Python': 'def merge(intervals):\n    intervals.sort(key=lambda x: x[0])\n    res = [intervals[0]]\n    for s, e in intervals[1:]:\n        if s <= res[-1][1]:\n            res[-1][1] = max(res[-1][1], e)\n        else:\n            res.append([s, e])\n    return res',
      },
      pythonTestHarness: '''
assert merge([[1,3],[2,6],[8,10],[15,18]]) == [[1,6],[8,10],[15,18]]
assert merge([[1,4],[4,5]]) == [[1,5]]
print("ACCEPTED: 2/2 test cases passed!")''',
      hints: ['Sort intervals by start time first so overlaps sit side by side.'],
      editorial: 'Sort by start time, then linearly extend the previous interval’s end whenever start <= last_end.',
      timeComplexity: 'O(n log n)',
      spaceComplexity: 'O(n)',
      diagramKey: 'array_memory',
      xpReward: 100,
    ),
    LeetCodeProblem(
      number: 70,
      id: 'lc_70_climbing_stairs',
      title: 'Climbing Stairs',
      difficulty: 'Easy',
      topics: ['Dynamic Programming', 'Math'],
      companies: ['Amazon', 'Google', 'Adobe'],
      acceptanceRate: '53.1%',
      description: 'You are climbing a staircase of `n` steps. Each time you can climb 1 or 2 steps. Return how many distinct ways you can reach the top.',
      examples: ['Input: n = 3\nOutput: 3 (1+1+1, 1+2, 2+1)', 'Input: n = 5\nOutput: 8'],
      constraints: ['1 <= n <= 45'],
      starterCode: {
        'Python': 'def climb_stairs(n):\n    if n <= 2:\n        return n\n    a, b = 1, 2\n    for _ in range(3, n + 1):\n        a, b = b, a + b\n    return b',
        'JavaScript': 'function climbStairs(n) {\n  if (n <= 2) return n;\n  let a = 1, b = 2;\n  for (let i = 3; i <= n; i++) [a, b] = [b, a + b];\n  return b;\n}',
      },
      solutionCode: {
        'Python': 'def climb_stairs(n):\n    a, b = 1, 1\n    for _ in range(n):\n        a, b = b, a + b\n    return a',
      },
      pythonTestHarness: '''
assert climb_stairs(2) == 2
assert climb_stairs(3) == 3
assert climb_stairs(5) == 8
assert climb_stairs(10) == 89
print("ACCEPTED: 4/4 test cases passed!")''',
      jsTestHarness: '''
if (climbStairs(2)===2 && climbStairs(3)===3 && climbStairs(5)===8 && climbStairs(10)===89)
  console.log("ACCEPTED: 4/4 test cases passed!");
else { console.error("Wrong Answer"); process.exit(1); }''',
      hints: ['ways(n) = ways(n-1) + ways(n-2) — Fibonacci!'],
      editorial: 'Bottom-up DP keeping only the last two states achieves O(n) time and O(1) space.',
      timeComplexity: 'O(n)',
      spaceComplexity: 'O(1)',
      diagramKey: 'bigo_curves',
      xpReward: 50,
    ),
    LeetCodeProblem(
      number: 121,
      id: 'lc_121_stock',
      title: 'Best Time to Buy & Sell Stock',
      difficulty: 'Easy',
      topics: ['Array', 'Greedy'],
      companies: ['Amazon', 'Meta', 'Goldman Sachs'],
      acceptanceRate: '54.4%',
      description: 'Given `prices[i]` on day `i`, choose one day to buy and a later day to sell to maximize profit. Return 0 if no profit is possible.',
      examples: ['Input: prices = [7,1,5,3,6,4]\nOutput: 5 (buy 1, sell 6)', 'Input: [7,6,4,3,1]\nOutput: 0'],
      constraints: ['1 <= prices.length <= 10⁵'],
      starterCode: {
        'Python': 'def max_profit(prices):\n    min_p = float("inf")\n    best = 0\n    for p in prices:\n        min_p = min(min_p, p)\n        best = max(best, p - min_p)\n    return best',
      },
      solutionCode: {
        'Python': 'def max_profit(prices):\n    min_p = float("inf")\n    best = 0\n    for p in prices:\n        min_p = min(min_p, p)\n        best = max(best, p - min_p)\n    return best',
      },
      pythonTestHarness: '''
assert max_profit([7,1,5,3,6,4]) == 5
assert max_profit([7,6,4,3,1]) == 0
assert max_profit([2,4,1]) == 2
print("ACCEPTED: 3/3 test cases passed!")''',
      hints: ['Track the minimum price seen so far as you move left to right.'],
      editorial: 'One linear scan updating min_price and max(best, price - min_price).',
      timeComplexity: 'O(n)',
      spaceComplexity: 'O(1)',
      diagramKey: 'array_memory',
      xpReward: 50,
    ),
    LeetCodeProblem(
      number: 125,
      id: 'lc_125_valid_palindrome',
      title: 'Valid Palindrome',
      difficulty: 'Easy',
      topics: ['String', 'Two Pointers'],
      companies: ['Meta', 'Microsoft'],
      acceptanceRate: '49.2%',
      description: 'Return `true` if a string is a palindrome after converting all letters to lowercase and removing non-alphanumeric characters.',
      examples: ['Input: "A man, a plan, a canal: Panama"\nOutput: true'],
      constraints: ['1 <= s.length <= 2×10⁵'],
      starterCode: {
        'Python': 'def is_palindrome_str(s):\n    clean = [c.lower() for c in s if c.isalnum()]\n    return clean == clean[::-1]',
      },
      solutionCode: {
        'Python': 'def is_palindrome_str(s):\n    l, r = 0, len(s) - 1\n    while l < r:\n        while l < r and not s[l].isalnum(): l += 1\n        while l < r and not s[r].isalnum(): r -= 1\n        if s[l].lower() != s[r].lower(): return False\n        l += 1; r -= 1\n    return True',
      },
      pythonTestHarness: '''
assert is_palindrome_str("A man, a plan, a canal: Panama") is True
assert is_palindrome_str("race a car") is False
assert is_palindrome_str(" ") is True
print("ACCEPTED: 3/3 test cases passed!")''',
      hints: ['Use two pointers moving inward, skipping punctuation.'],
      editorial: 'Opposite-ends two pointers verify matching alphanumeric characters in O(1) extra space.',
      timeComplexity: 'O(n)',
      spaceComplexity: 'O(1)',
      diagramKey: 'array_memory',
      xpReward: 45,
    ),
    LeetCodeProblem(
      number: 136,
      id: 'lc_136_single_num',
      title: 'Single Number',
      difficulty: 'Easy',
      topics: ['Array', 'Bit Manipulation'],
      companies: ['Google', 'Apple'],
      acceptanceRate: '74.5%',
      description: 'Every element appears twice except for one. Find that single element in O(n) time and O(1) extra space.',
      examples: ['Input: [4,1,2,1,2]\nOutput: 4'],
      constraints: ['1 <= nums.length <= 3×10⁴'],
      starterCode: {
        'Python': 'def single_number(nums):\n    res = 0\n    for n in nums:\n        res ^= n\n    return res',
      },
      solutionCode: {
        'Python': 'def single_number(nums):\n    res = 0\n    for n in nums:\n        res ^= n\n    return res',
      },
      pythonTestHarness: '''
assert single_number([2,2,1]) == 1
assert single_number([4,1,2,1,2]) == 4
assert single_number([99]) == 99
print("ACCEPTED: 3/3 test cases passed!")''',
      hints: ['XOR trick: x ^ x = 0 and x ^ 0 = x!'],
      editorial: 'XORing all numbers cancels every duplicate pair, leaving only the unique number.',
      timeComplexity: 'O(n)',
      spaceComplexity: 'O(1)',
      diagramKey: 'array_memory',
      xpReward: 45,
    ),
    LeetCodeProblem(
      number: 146,
      id: 'lc_146_lru_cache',
      title: 'LRU Cache',
      difficulty: 'Hard',
      topics: ['Hash Table', 'Linked List'],
      companies: ['Google', 'Meta', 'Stripe'],
      acceptanceRate: '43.9%',
      description: 'Design a Least Recently Used (LRU) cache supporting O(1) `get(key)` and `put(key, value)`.',
      examples: ['cap=2: put(1,1), put(2,2), get(1)->1, put(3,3) evicts 2, get(2)->-1'],
      constraints: ['1 <= capacity <= 3000'],
      starterCode: {
        'Python': 'from collections import OrderedDict\nclass LRUCache:\n    def __init__(self, cap):\n        self.cap = cap\n        self.cache = OrderedDict()\n    def get(self, key):\n        if key not in self.cache: return -1\n        self.cache.move_to_end(key)\n        return self.cache[key]\n    def put(self, key, val):\n        if key in self.cache: self.cache.move_to_end(key)\n        self.cache[key] = val\n        if len(self.cache) > self.cap: self.cache.popitem(last=False)',
      },
      solutionCode: {
        'Python': 'from collections import OrderedDict\nclass LRUCache:\n    def __init__(self, cap):\n        self.cap = cap\n        self.cache = OrderedDict()\n    def get(self, key):\n        if key not in self.cache: return -1\n        self.cache.move_to_end(key)\n        return self.cache[key]\n    def put(self, key, val):\n        if key in self.cache: self.cache.move_to_end(key)\n        self.cache[key] = val\n        if len(self.cache) > self.cap: self.cache.popitem(last=False)',
      },
      pythonTestHarness: '''
c = LRUCache(2)
c.put(1,1); c.put(2,2)
assert c.get(1) == 1
c.put(3,3)
assert c.get(2) == -1
assert c.get(3) == 3
print("ACCEPTED: 3/3 LRU cache checks passed!")''',
      hints: ['Combine Hash Map (O(1) lookup) with Doubly Linked List (O(1) eviction/reorder).'],
      editorial: 'OrderedDict wraps a hash table + doubly linked list. Move accessed keys to MRU end; pop LRU head on overflow.',
      timeComplexity: 'O(1)',
      spaceComplexity: 'O(capacity)',
      diagramKey: 'linked_list',
      xpReward: 160,
    ),
    LeetCodeProblem(
      number: 206,
      id: 'lc_206_reverse_ll',
      title: 'Reverse Linked List',
      difficulty: 'Easy',
      topics: ['Linked List'],
      companies: ['Amazon', 'Microsoft', 'Apple'],
      acceptanceRate: '77.8%',
      description: 'Given the `head` of a singly linked list, reverse the list and return the reversed list.',
      examples: ['Input: 1 → 2 → 3 → NULL\nOutput: 3 → 2 → 1 → NULL'],
      constraints: ['0 <= nodes <= 5000'],
      starterCode: {
        'Python': 'def reverse_list(head):\n    prev, curr = None, head\n    while curr:\n        nxt = curr.next\n        curr.next = prev\n        prev = curr\n        curr = nxt\n    return prev',
      },
      solutionCode: {
        'Python': 'def reverse_list(head):\n    prev, curr = None, head\n    while curr:\n        nxt = curr.next\n        curr.next = prev\n        prev = curr\n        curr = nxt\n    return prev',
      },
      pythonTestHarness: '''
class Node:
    def __init__(self, v, n=None): self.val, self.next = v, n
def to_arr(h):
    out=[]
    while h: out.append(h.val); h=h.next
    return out
h = Node(1, Node(2, Node(3)))
assert to_arr(reverse_list(h)) == [3,2,1]
assert reverse_list(None) is None
print("ACCEPTED: 2/2 linked list tests passed!")''',
      hints: ['Save curr.next before flipping curr.next = prev!'],
      editorial: 'Iterative 3-pointer flip (prev, curr, nxt) reverses the list cleanly in O(1) space.',
      timeComplexity: 'O(n)',
      spaceComplexity: 'O(1)',
      diagramKey: 'linked_list',
      xpReward: 50,
    ),
    LeetCodeProblem(
      number: 217,
      id: 'lc_217_contains_dup',
      title: 'Contains Duplicate',
      difficulty: 'Easy',
      topics: ['Array', 'Hash Table'],
      companies: ['Apple', 'Google'],
      acceptanceRate: '62.3%',
      description: 'Return `true` if any value appears at least twice in `nums`, and `false` if every element is distinct.',
      examples: ['Input: [1,2,3,1]\nOutput: true', 'Input: [1,2,3,4]\nOutput: false'],
      constraints: ['1 <= nums.length <= 10⁵'],
      starterCode: {
        'Python': 'def contains_duplicate(nums):\n    return len(set(nums)) < len(nums)',
      },
      solutionCode: {
        'Python': 'def contains_duplicate(nums):\n    seen = set()\n    for n in nums:\n        if n in seen: return True\n        seen.add(n)\n    return False',
      },
      pythonTestHarness: '''
assert contains_duplicate([1,2,3,1]) is True
assert contains_duplicate([1,2,3,4]) is False
print("ACCEPTED: 2/2 test cases passed!")''',
      hints: ['Compare set length with list length!'],
      editorial: 'Track seen elements in a hash set for average O(1) duplicate detection.',
      timeComplexity: 'O(n)',
      spaceComplexity: 'O(n)',
      diagramKey: 'hash_table',
      xpReward: 40,
    ),
    LeetCodeProblem(
      number: 226,
      id: 'lc_226_invert_tree',
      title: 'Invert Binary Tree',
      difficulty: 'Easy',
      topics: ['Trees', 'Recursion'],
      companies: ['Google', 'Meta'],
      acceptanceRate: '78.2%',
      description: 'Given the `root` of a binary tree, swap every node’s left and right children recursively and return its root.',
      examples: ['Input: [4,2,7,1,3,6,9]\nOutput: [4,7,2,9,6,3,1]'],
      constraints: ['0 <= nodes <= 100'],
      starterCode: {
        'Python': 'def invert_tree(root):\n    if not root:\n        return None\n    root.left, root.right = root.right, root.left\n    invert_tree(root.left)\n    invert_tree(root.right)\n    return root',
      },
      solutionCode: {
        'Python': 'def invert_tree(root):\n    if not root: return None\n    root.left, root.right = invert_tree(root.right), invert_tree(root.left)\n    return root',
      },
      pythonTestHarness: '''
class T:
    def __init__(self, v, l=None, r=None): self.val, self.left, self.right = v, l, r
r = invert_tree(T(4, T(2), T(7)))
assert r.left.val == 7 and r.right.val == 2
print("ACCEPTED: 2/2 tree inversion checks passed!")''',
      hints: ['Base case: if node is None, return None. Swap left and right children.'],
      editorial: 'DFS recursion mirrors every subtree in O(n) time and O(h) stack space.',
      timeComplexity: 'O(n)',
      spaceComplexity: 'O(h)',
      diagramKey: 'binary_tree',
      xpReward: 55,
    ),
    LeetCodeProblem(
      number: 238,
      id: 'lc_238_product_except_self',
      title: 'Product of Array Except Self',
      difficulty: 'Medium',
      topics: ['Array', 'Prefix Sum'],
      companies: ['Amazon', 'Meta', 'Apple'],
      acceptanceRate: '66.9%',
      description: 'Return array `answer` where `answer[i]` equals the product of all elements of `nums` except `nums[i]`, WITHOUT using division.',
      examples: ['Input: [1,2,3,4]\nOutput: [24,12,8,6]'],
      constraints: ['2 <= nums.length <= 10⁵'],
      starterCode: {
        'Python': 'def product_except_self(nums):\n    n = len(nums)\n    res = [1] * n\n    prefix = 1\n    for i in range(n):\n        res[i] = prefix\n        prefix *= nums[i]\n    suffix = 1\n    for i in range(n - 1, -1, -1):\n        res[i] *= suffix\n        suffix *= nums[i]\n    return res',
      },
      solutionCode: {
        'Python': 'def product_except_self(nums):\n    n = len(nums)\n    res = [1] * n\n    p = 1\n    for i in range(n): res[i] = p; p *= nums[i]\n    s = 1\n    for i in range(n-1,-1,-1): res[i] *= s; s *= nums[i]\n    return res',
      },
      pythonTestHarness: '''
assert product_except_self([1,2,3,4]) == [24,12,8,6]
assert product_except_self([-1,1,0,-3,3]) == [0,0,9,0,0]
print("ACCEPTED: 2/2 test cases passed!")''',
      hints: ['Multiply prefix product (left) with suffix product (right) for every index.'],
      editorial: 'Two linear passes store prefix products directly inside the result array, then multiply by running suffix products.',
      timeComplexity: 'O(n)',
      spaceComplexity: 'O(1)',
      diagramKey: 'array_memory',
      xpReward: 100,
    ),
    LeetCodeProblem(
      number: 242,
      id: 'lc_242_valid_anagram',
      title: 'Valid Anagram',
      difficulty: 'Easy',
      topics: ['String', 'Hash Table'],
      companies: ['Amazon', 'Uber'],
      acceptanceRate: '65.3%',
      description: 'Return `true` if `t` is an anagram of `s`, and `false` otherwise.',
      examples: ['Input: s="anagram", t="nagaram"\nOutput: true', 'Input: s="rat", t="car"\nOutput: false'],
      constraints: ['1 <= s.length, t.length <= 5×10⁴'],
      starterCode: {
        'Python': 'def is_anagram(s, t):\n    if len(s) != len(t): return False\n    count = {}\n    for ch in s: count[ch] = count.get(ch, 0) + 1\n    for ch in t:\n        if count.get(ch, 0) == 0: return False\n        count[ch] -= 1\n    return True',
      },
      solutionCode: {
        'Python': 'from collections import Counter\ndef is_anagram(s, t): return Counter(s) == Counter(t)',
      },
      pythonTestHarness: '''
assert is_anagram("anagram", "nagaram") is True
assert is_anagram("rat", "car") is False
print("ACCEPTED: 2/2 test cases passed!")''',
      hints: ['Count character frequencies in both strings — identical counts means anagram!'],
      editorial: 'Frequency hash map verifies identical character counts in O(n) time instead of O(n log n) sorting.',
      timeComplexity: 'O(n)',
      spaceComplexity: 'O(1)',
      diagramKey: 'hash_table',
      xpReward: 40,
    ),
    LeetCodeProblem(
      number: 322,
      id: 'lc_322_coin_change',
      title: 'Coin Change',
      difficulty: 'Medium',
      topics: ['Dynamic Programming'],
      companies: ['Google', 'Amazon', 'Uber'],
      acceptanceRate: '45.0%',
      description: 'Given coin denominations `coins` and integer `amount`, return the fewest coins needed to make up `amount`, or `-1` if impossible.',
      examples: ['Input: coins=[1,2,5], amount=11\nOutput: 3 (5+5+1)'],
      constraints: ['0 <= amount <= 10⁴'],
      starterCode: {
        'Python': 'def coin_change(coins, amount):\n    dp = [amount + 1] * (amount + 1)\n    dp[0] = 0\n    for a in range(1, amount + 1):\n        for c in coins:\n            if a >= c:\n                dp[a] = min(dp[a], 1 + dp[a - c])\n    return dp[amount] if dp[amount] <= amount else -1',
      },
      solutionCode: {
        'Python': 'def coin_change(coins, amount):\n    dp = [amount + 1] * (amount + 1)\n    dp[0] = 0\n    for a in range(1, amount + 1):\n        for c in coins:\n            if a >= c: dp[a] = min(dp[a], 1 + dp[a - c])\n    return dp[amount] if dp[amount] <= amount else -1',
      },
      pythonTestHarness: '''
assert coin_change([1,2,5], 11) == 3
assert coin_change([2], 3) == -1
assert coin_change([1], 0) == 0
print("ACCEPTED: 3/3 DP test cases passed!")''',
      hints: ['Greedy fails for coins=[1,3,4], amount=6! Use bottom-up DP.'],
      editorial: 'Build dp[a] = minimum coins needed to form amount a using dp[a] = min(dp[a], 1 + dp[a - coin]).',
      timeComplexity: 'O(amount × coins)',
      spaceComplexity: 'O(amount)',
      diagramKey: 'bigo_curves',
      xpReward: 120,
    ),
    LeetCodeProblem(
      number: 704,
      id: 'lc_704_binary_search',
      title: 'Binary Search',
      difficulty: 'Easy',
      topics: ['Array', 'Binary Search'],
      companies: ['Google', 'Apple'],
      acceptanceRate: '58.4%',
      description: 'Search `target` in a sorted integer array `nums` in O(log n) time. Return index if found, else `-1`.',
      examples: ['Input: nums=[-1,0,3,5,9,12], target=9\nOutput: 4'],
      constraints: ['1 <= nums.length <= 10⁴'],
      starterCode: {
        'Python': 'def search(nums, target):\n    low, high = 0, len(nums) - 1\n    while low <= high:\n        mid = (low + high) // 2\n        if nums[mid] == target: return mid\n        elif nums[mid] < target: low = mid + 1\n        else: high = mid - 1\n    return -1',
        'JavaScript': 'function search(nums, target) {\n  let lo = 0, hi = nums.length - 1;\n  while (lo <= hi) {\n    const m = Math.floor((lo + hi) / 2);\n    if (nums[m] === target) return m;\n    if (nums[m] < target) lo = m + 1;\n    else hi = m - 1;\n  }\n  return -1;\n}',
      },
      solutionCode: {
        'Python': 'def search(nums, target):\n    lo, hi = 0, len(nums) - 1\n    while lo <= hi:\n        mid = lo + (hi - lo) // 2\n        if nums[mid] == target: return mid\n        if nums[mid] < target: lo = mid + 1\n        else: hi = mid - 1\n    return -1',
      },
      pythonTestHarness: '''
assert search([-1,0,3,5,9,12], 9) == 4
assert search([-1,0,3,5,9,12], 2) == -1
assert search([5], 5) == 0
print("ACCEPTED: 3/3 binary search tests passed!")''',
      jsTestHarness: '''
if (search([-1,0,3,5,9,12],9)===4 && search([-1,0,3,5,9,12],2)===-1)
  console.log("ACCEPTED: 2/2 binary search tests passed!");
else { console.error("Wrong Answer"); process.exit(1); }''',
      hints: ['Halve [low, high] on every comparison!'],
      editorial: 'Sorted order allows discarding half the search space each step, yielding O(log n) runtime.',
      timeComplexity: 'O(log n)',
      spaceComplexity: 'O(1)',
      diagramKey: 'bigo_curves',
      xpReward: 45,
    ),
  ];

  static const List<String> allTopics = [
    'All',
    'Array',
    'String',
    'Hash Table',
    'Two Pointers',
    'Sliding Window',
    'Stack',
    'Queue',
    'Binary Search',
    'Dynamic Programming',
    'Greedy',
    'Backtracking',
    'Sorting',
    'Heap',
    'Prefix Sum',
    'Matrix',
    'Linked List',
    'Trees',
    'Graphs',
    'Recursion',
    'Bit Manipulation',
    'Math',
  ];

  static int countByDifficulty(String diff) =>
      problems.where((p) => p.difficulty == diff).length;

  static int countByTopic(String topic) =>
      problems.where((p) => p.topics.contains(topic)).length;
}
