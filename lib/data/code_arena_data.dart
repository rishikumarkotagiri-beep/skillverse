import '../models/skill_models.dart';

class CodeArenaData {
  static const List<CodingProblem> problems = [
    CodingProblem(
      id: 'two_sum',
      title: 'Two Sum',
      difficulty: 'Easy',
      topic: 'Arrays & Hashing',
      skillId: 'dsa',
      xpReward: 50,
      companies: ['Google', 'Amazon', 'Microsoft'],
      isDaily: true,
      description:
          'Given an array of integers `nums` and an integer `target`, return indices of the two numbers such that they add up to `target`.\n\nYou may assume each input has exactly one solution, and you may not use the same element twice.',
      examples: [
        'Input: nums = [2, 7, 11, 15], target = 9\nOutput: [0, 1]\nExplanation: nums[0] + nums[1] == 9',
        'Input: nums = [3, 2, 4], target = 6\nOutput: [1, 2]',
      ],
      constraints: [
        '2 <= nums.length <= 10^4',
        '-10^9 <= nums[i] <= 10^9',
        'Only one valid answer exists.',
      ],
      starterCode: {
        'Python': '''def two_sum(nums, target):
    seen = {}
    for i, n in enumerate(nums):
        comp = target - n
        if comp in seen:
            return [seen[comp], i]
        seen[n] = i
    return []''',
        'JavaScript': '''function twoSum(nums, target) {
  const seen = new Map();
  for (let i = 0; i < nums.length; i++) {
    const comp = target - nums[i];
    if (seen.has(comp)) return [seen.get(comp), i];
    seen.set(nums[i], i);
  }
  return [];
}''',
        'Java': '''int[] twoSum(int[] nums, int target) {
    Map<Integer, Integer> seen = new HashMap<>();
    for (int i = 0; i < nums.length; i++) {
        int comp = target - nums[i];
        if (seen.containsKey(comp)) {
            return new int[]{seen.get(comp), i};
        }
        seen.put(nums[i], i);
    }
    return new int[]{};
}''',
        'C++': '''vector<int> twoSum(vector<int>& nums, int target) {
    unordered_map<int, int> seen;
    for (int i = 0; i < nums.size(); i++) {
        int comp = target - nums[i];
        if (seen.count(comp)) return {seen[comp], i};
        seen[nums[i]] = i;
    }
    return {};
}''',
      },
      hints: [
        'Brute force checks every pair (i, j) in O(n²). Can you avoid the inner loop?',
        'For each number n, you only need to know if (target - n) was seen earlier.',
        'Store each visited number’s index in a Hash Map for O(1) lookup.',
      ],
      optimalApproach:
          'Single-pass Hash Map: maintain value → index as you iterate. For every element, compute complement = target - n and check the map before inserting.',
      timeComplexity: 'O(n)',
      spaceComplexity: 'O(n)',
      testCases: [
        CodeTestCase(inputLabel: 'nums=[2,7,11,15], target=9', expectedOutput: '[0, 1]'),
        CodeTestCase(inputLabel: 'nums=[3,2,4], target=6', expectedOutput: '[1, 2]'),
        CodeTestCase(inputLabel: 'nums=[3,3], target=6', expectedOutput: '[0, 1]', isHidden: true),
      ],
      solutionKeywords: ['seen', 'for', 'target', 'return'],
    ),
    CodingProblem(
      id: 'valid_parens',
      title: 'Valid Parentheses',
      difficulty: 'Easy',
      topic: 'Stack',
      skillId: 'dsa',
      xpReward: 50,
      companies: ['Meta', 'Amazon', 'Bloomberg'],
      description:
          'Given a string `s` containing just the characters `(`, `)`, `{`, `}`, `[` and `]`, determine if the input string is valid.\n\nBrackets must close in the correct order and match the same type.',
      examples: [
        'Input: s = "()[]{}"\nOutput: true',
        'Input: s = "(]"\nOutput: false',
      ],
      constraints: ['1 <= s.length <= 10^4', 's consists only of parentheses characters.'],
      starterCode: {
        'Python': '''def is_valid(s):
    stack = []
    pairs = {')': '(', ']': '[', '}': '{'}
    for ch in s:
        if ch in pairs:
            if not stack or stack.pop() != pairs[ch]:
                return False
        else:
            stack.append(ch)
    return len(stack) == 0''',
        'JavaScript': '''function isValid(s) {
  const stack = [];
  const pairs = { ')': '(', ']': '[', '}': '{' };
  for (const ch of s) {
    if (pairs[ch]) {
      if (stack.pop() !== pairs[ch]) return false;
    } else {
      stack.push(ch);
    }
  }
  return stack.length === 0;
}''',
        'Java': '''boolean isValid(String s) {
    Deque<Character> stack = new ArrayDeque<>();
    // Push openers, pop and verify closers
    return stack.isEmpty();
}''',
        'C++': '''bool isValid(string s) {
    stack<char> st;
    // Push openers, pop and verify closers
    return st.empty();
}''',
      },
      hints: [
        'Think LIFO: the last opening bracket must be closed first.',
        'Map closing brackets to their expected opening partner.',
        'Remember to verify the stack is EMPTY at the very end.',
      ],
      optimalApproach:
          'Push opening brackets onto a stack. On each closing bracket, pop the top and verify it matches. Return true only if no mismatch occurred and the stack is empty.',
      timeComplexity: 'O(n)',
      spaceComplexity: 'O(n)',
      testCases: [
        CodeTestCase(inputLabel: 's = "()[]{}"', expectedOutput: 'true'),
        CodeTestCase(inputLabel: 's = "(]"', expectedOutput: 'false'),
        CodeTestCase(inputLabel: 's = "([{}])"', expectedOutput: 'true', isHidden: true),
      ],
      solutionKeywords: ['stack', 'pop', 'return'],
    ),
    CodingProblem(
      id: 'binary_search_p',
      title: 'Binary Search',
      difficulty: 'Easy',
      topic: 'Binary Search',
      skillId: 'dsa',
      xpReward: 45,
      companies: ['Google', 'Apple', 'Adobe'],
      description:
          'Given a sorted array of distinct integers `nums` and a `target`, write a function that searches `target` in `nums`. If found return its index, otherwise return `-1`. You must write an O(log n) algorithm.',
      examples: [
        'Input: nums = [-1, 0, 3, 5, 9, 12], target = 9\nOutput: 4',
        'Input: nums = [-1, 0, 3, 5, 9, 12], target = 2\nOutput: -1',
      ],
      constraints: ['1 <= nums.length <= 10^4', 'nums is sorted in ascending order.'],
      starterCode: {
        'Python': '''def search(nums, target):
    low, high = 0, len(nums) - 1
    while low <= high:
        mid = (low + high) // 2
        if nums[mid] == target:
            return mid
        elif nums[mid] < target:
            low = mid + 1
        else:
            high = mid - 1
    return -1''',
        'JavaScript': '''function search(nums, target) {
  let low = 0, high = nums.length - 1;
  while (low <= high) {
    const mid = Math.floor((low + high) / 2);
    if (nums[mid] === target) return mid;
    if (nums[mid] < target) low = mid + 1;
    else high = mid - 1;
  }
  return -1;
}''',
        'Java': '''int search(int[] nums, int target) {
    int low = 0, high = nums.length - 1;
    while (low <= high) {
        int mid = low + (high - low) / 2;
        if (nums[mid] == target) return mid;
        if (nums[mid] < target) low = mid + 1;
        else high = mid - 1;
    }
    return -1;
}''',
        'C++': '''int search(vector<int>& nums, int target) {
    int low = 0, high = (int)nums.size() - 1;
    while (low <= high) {
        int mid = low + (high - low) / 2;
        if (nums[mid] == target) return mid;
        if (nums[mid] < target) low = mid + 1;
        else high = mid - 1;
    }
    return -1;
}''',
      },
      hints: [
        'Use two pointers low = 0 and high = len(nums) - 1.',
        'Compare nums[mid] with target and discard the half that cannot contain target.',
      ],
      optimalApproach:
          'Iteratively halve the sorted search space [low, high]. Return mid on exact match; otherwise shift low or high past mid.',
      timeComplexity: 'O(log n)',
      spaceComplexity: 'O(1)',
      testCases: [
        CodeTestCase(inputLabel: 'nums=[-1,0,3,5,9,12], target=9', expectedOutput: '4'),
        CodeTestCase(inputLabel: 'nums=[-1,0,3,5,9,12], target=2', expectedOutput: '-1'),
        CodeTestCase(inputLabel: 'nums=[5], target=5', expectedOutput: '0', isHidden: true),
      ],
      solutionKeywords: ['while', 'mid', 'low', 'high', 'return'],
    ),
    CodingProblem(
      id: 'max_subarray',
      title: 'Maximum Subarray (Kadane)',
      difficulty: 'Medium',
      topic: 'Dynamic Programming',
      skillId: 'dsa',
      xpReward: 100,
      companies: ['Amazon', 'LinkedIn', 'Flipkart'],
      description:
          'Given an integer array `nums`, find the contiguous subarray with the largest sum and return its sum.',
      examples: [
        'Input: nums = [-2, 1, -3, 4, -1, 2, 1, -5, 4]\nOutput: 6\nExplanation: [4, -1, 2, 1] has sum 6.',
      ],
      constraints: ['1 <= nums.length <= 10^5', '-10^4 <= nums[i] <= 10^4'],
      starterCode: {
        'Python': '''def max_subarray(nums):
    current = best = nums[0]
    for n in nums[1:]:
        current = max(n, current + n)
        best = max(best, current)
    return best''',
        'JavaScript': '''function maxSubArray(nums) {
  let cur = nums[0], best = nums[0];
  for (let i = 1; i < nums.length; i++) {
    cur = Math.max(nums[i], cur + nums[i]);
    best = Math.max(best, cur);
  }
  return best;
}''',
        'Java': '''int maxSubArray(int[] nums) {
    int cur = nums[0], best = nums[0];
    for (int i = 1; i < nums.length; i++) {
        cur = Math.max(nums[i], cur + nums[i]);
        best = Math.max(best, cur);
    }
    return best;
}''',
        'C++': '''int maxSubArray(vector<int>& nums) {
    int cur = nums[0], best = nums[0];
    for (int i = 1; i < nums.size(); i++) {
        cur = max(nums[i], cur + nums[i]);
        best = max(best, cur);
    }
    return best;
}''',
      },
      hints: [
        'If the running sum drops below starting fresh at nums[i], reset to nums[i].',
        'Track both current subarray sum and global best sum.',
      ],
      optimalApproach:
          'Kadane’s Algorithm: at each step decide whether to extend the previous subarray or start a new one at n.',
      timeComplexity: 'O(n)',
      spaceComplexity: 'O(1)',
      testCases: [
        CodeTestCase(inputLabel: 'nums=[-2,1,-3,4,-1,2,1,-5,4]', expectedOutput: '6'),
        CodeTestCase(inputLabel: 'nums=[1]', expectedOutput: '1'),
        CodeTestCase(inputLabel: 'nums=[-3,-1,-2]', expectedOutput: '-1', isHidden: true),
      ],
      solutionKeywords: ['max', 'for', 'return'],
    ),
    CodingProblem(
      id: 'merge_intervals',
      title: 'Merge Intervals',
      difficulty: 'Medium',
      topic: 'Sorting & Intervals',
      skillId: 'dsa',
      xpReward: 110,
      companies: ['Google', 'Uber', 'Salesforce'],
      description:
          'Given an array of intervals `[start, end]`, merge all overlapping intervals and return an array of the non-overlapping intervals covering all input ranges.',
      examples: [
        'Input: intervals = [[1,3],[2,6],[8,10],[15,18]]\nOutput: [[1,6],[8,10],[15,18]]',
      ],
      constraints: ['1 <= intervals.length <= 10^4'],
      starterCode: {
        'Python': '''def merge(intervals):
    intervals.sort(key=lambda x: x[0])
    merged = [intervals[0]]
    for start, end in intervals[1:]:
        if start <= merged[-1][1]:
            merged[-1][1] = max(merged[-1][1], end)
        else:
            merged.append([start, end])
    return merged''',
        'JavaScript': '''function merge(intervals) {
  intervals.sort((a, b) => a[0] - b[0]);
  const res = [intervals[0]];
  for (const [s, e] of intervals.slice(1)) {
    const last = res[res.length - 1];
    if (s <= last[1]) last[1] = Math.max(last[1], e);
    else res.push([s, e]);
  }
  return res;
}''',
        'Java': '''// Sort by start time, merge if cur.start <= last.end''',
        'C++': '''// Sort by start time, merge if cur[0] <= last[1]''',
      },
      hints: [
        'Sorting intervals by start time guarantees overlaps appear next to each other.',
        'Compare cur.start with last.end.',
      ],
      optimalApproach:
          'Sort by start time, then scan linearly merging whenever the next interval starts at or before the previous ends.',
      timeComplexity: 'O(n log n)',
      spaceComplexity: 'O(n)',
      testCases: [
        CodeTestCase(inputLabel: '[[1,3],[2,6],[8,10]]', expectedOutput: '[[1,6],[8,10]]'),
        CodeTestCase(inputLabel: '[[1,4],[4,5]]', expectedOutput: '[[1,5]]'),
      ],
      solutionKeywords: ['sort', 'for', 'max', 'return'],
    ),
    CodingProblem(
      id: 'lru_cache',
      title: 'LRU Cache Design',
      difficulty: 'Hard',
      topic: 'System & Data Structures',
      skillId: 'dsa',
      xpReward: 180,
      companies: ['Google', 'Meta', 'Stripe'],
      description:
          'Design a data structure following Least Recently Used (LRU) eviction. Both `get(key)` and `put(key, value)` must run in O(1) average time.',
      examples: [
        'put(1,1), put(2,2), get(1)->1, put(3,3) evicts 2, get(2)->-1',
      ],
      constraints: ['1 <= capacity <= 3000'],
      starterCode: {
        'Python': '''from collections import OrderedDict

class LRUCache:
    def __init__(self, capacity: int):
        self.cap = capacity
        self.cache = OrderedDict()

    def get(self, key: int) -> int:
        if key not in self.cache:
            return -1
        self.cache.move_to_end(key)
        return self.cache[key]

    def put(self, key: int, value: int) -> None:
        if key in self.cache:
            self.cache.move_to_end(key)
        self.cache[key] = value
        if len(self.cache) > self.cap:
            self.cache.popitem(last=False)''',
        'JavaScript': '''class LRUCache {
  constructor(capacity) {
    this.cap = capacity;
    this.map = new Map();
  }
  get(key) {
    if (!this.map.has(key)) return -1;
    const val = this.map.get(key);
    this.map.delete(key);
    this.map.set(key, val);
    return val;
  }
  put(key, val) {
    if (this.map.has(key)) this.map.delete(key);
    this.map.set(key, val);
    if (this.map.size > this.cap) {
      this.map.delete(this.map.keys().next().value);
    }
  }
}''',
        'Java': '''// Use LinkedHashMap or HashMap + Doubly Linked List''',
        'C++': '''// Use unordered_map + std::list splice for O(1)''',
      },
      hints: [
        'You need O(1) key lookup AND O(1) move-to-front/evict-oldest.',
        'Combine a Hash Map with a Doubly Linked List (or OrderedDict / JS Map).',
      ],
      optimalApproach:
          'Hash map storing node pointers into a doubly linked list. Every access moves the node to MRU end; overflow evicts LRU head in O(1).',
      timeComplexity: 'O(1)',
      spaceComplexity: 'O(capacity)',
      testCases: [
        CodeTestCase(inputLabel: 'cap=2, put(1,1), put(2,2), get(1)', expectedOutput: '1'),
        CodeTestCase(inputLabel: 'cap=2, put(3,3), get(2)', expectedOutput: '-1', isHidden: true),
      ],
      solutionKeywords: ['class', 'get', 'put', 'cache', 'return'],
    ),
  ];

  static const List<Map<String, dynamic>> leaderboardSeed = [
    {'name': 'Ananya Rao', 'xp': 4820, 'solved': 74, 'streak': 31},
    {'name': 'Karthik Nair', 'xp': 4150, 'solved': 63, 'streak': 19},
    {'name': 'Meera Patel', 'xp': 3690, 'solved': 58, 'streak': 24},
    {'name': 'Rohan Verma', 'xp': 2940, 'solved': 42, 'streak': 14},
    {'name': 'Sneha Iyer', 'xp': 2410, 'solved': 37, 'streak': 11},
  ];
}
