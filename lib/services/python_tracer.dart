import '../models/skill_models.dart';

/// Safe, pure-Dart step-by-step tracer for simple Python snippets
/// (assignments, numeric/list literals, +=, -=, arithmetic, for loops, print).
/// Runs completely in-app with no OS process or shell execution.
class PythonTracer {
  static const int _maxSteps = 80;

  static VisualizerPreset trace(String source, {String title = 'Custom Python Trace'}) {
    final lines = source.replaceAll('\r\n', '\n').split('\n');
    final steps = <TraceStep>[];
    final env = <String, dynamic>{};
    final output = <String>[];

    int i = 0;
    while (i < lines.length && steps.length < _maxSteps) {
      final raw = lines[i];
      final trimmed = raw.trim();
      final lineNo = i + 1;

      if (trimmed.isEmpty || trimmed.startsWith('#')) {
        i++;
        continue;
      }

      // Simple for loop: for <var> in <iterable>:
      final forMatch = RegExp(r'^for\s+([a-zA-Z_]\w*)\s+in\s+(.+):$').firstMatch(trimmed);
      if (forMatch != null) {
        final loopVar = forMatch.group(1)!;
        final iterExpr = forMatch.group(2)!.trim();
        final baseIndent = _indentOf(raw);
        final bodyStart = i + 1;
        var bodyEnd = bodyStart;
        while (bodyEnd < lines.length) {
          final bRaw = lines[bodyEnd];
          if (bRaw.trim().isEmpty || bRaw.trim().startsWith('#')) {
            bodyEnd++;
            continue;
          }
          if (_indentOf(bRaw) > baseIndent) {
            bodyEnd++;
          } else {
            break;
          }
        }

        final iterable = _evalIterable(iterExpr, env);
        var iterIdx = 0;
        for (final item in iterable) {
          if (steps.length >= _maxSteps) break;
          env[loopVar] = item;
          final arr = iterable.length <= 10 ? iterable.map((e) => e.toString()).toList() : null;
          steps.add(TraceStep(
            lineNumber: lineNo,
            variables: _snapshot(env),
            outputLines: List.from(output),
            arrayValues: arr,
            highlightIndexA: arr != null ? iterIdx : null,
            phaseTitle: 'Loop iteration ${iterIdx + 1}',
            explanation: 'Assign $loopVar = ${_fmt(item)} from `$iterExpr`.',
          ));

          for (var b = bodyStart; b < bodyEnd && steps.length < _maxSteps; b++) {
            final bTrim = lines[b].trim();
            if (bTrim.isEmpty || bTrim.startsWith('#')) continue;
            final step = _execSimple(bTrim, b + 1, env, output,
                arrayValues: arr, highlightIndexA: arr != null ? iterIdx : null);
            if (step != null) steps.add(step);
          }
          iterIdx++;
        }
        i = bodyEnd;
        continue;
      }

      final step = _execSimple(trimmed, lineNo, env, output);
      if (step != null) {
        steps.add(step);
      }
      i++;
    }

    if (steps.isEmpty) {
      steps.add(const TraceStep(
        lineNumber: 1,
        variables: {},
        phaseTitle: 'No executable lines',
        explanation: 'Add simple assignments, lists, a for-loop, or print() statements to trace step by step.',
      ));
    }

    return VisualizerPreset(
      id: 'custom_python',
      title: title,
      subtitle: 'Live in-app Python subset execution trace (${steps.length} steps)',
      language: 'python',
      code: source,
      steps: steps,
    );
  }

  static TraceStep? _execSimple(
    String trimmed,
    int lineNo,
    Map<String, dynamic> env,
    List<String> output, {
    List<String>? arrayValues,
    int? highlightIndexA,
  }) {
    // print(...)
    final printMatch = RegExp(r'^print\((.*)\)$').firstMatch(trimmed);
    if (printMatch != null) {
      final argStr = printMatch.group(1)!.trim();
      final parts = _splitTopLevel(argStr, ',');
      final rendered = parts.map((p) => _fmtRaw(_evalExpr(p.trim(), env))).join(' ');
      output.add(rendered);
      return TraceStep(
        lineNumber: lineNo,
        variables: _snapshot(env),
        outputLines: List.from(output),
        arrayValues: arrayValues ?? _firstListSnapshot(env),
        highlightIndexA: highlightIndexA,
        phaseTitle: 'Print output',
        explanation: 'Writes "$rendered" to the console.',
      );
    }

    // Augmented assignment: x += expr / x -= expr / x *= expr
    final augMatch = RegExp(r'^([a-zA-Z_]\w*)\s*(\+=|-=|\*=)\s*(.+)$').firstMatch(trimmed);
    if (augMatch != null) {
      final name = augMatch.group(1)!;
      final op = augMatch.group(2)!;
      final rhs = _evalExpr(augMatch.group(3)!.trim(), env);
      final prev = env[name] ?? 0;
      num next = 0;
      if (prev is num && rhs is num) {
        if (op == '+=') next = prev + rhs;
        if (op == '-=') next = prev - rhs;
        if (op == '*=') next = prev * rhs;
        env[name] = next;
      }
      return TraceStep(
        lineNumber: lineNo,
        variables: _snapshot(env),
        outputLines: List.from(output),
        arrayValues: arrayValues ?? _firstListSnapshot(env),
        highlightIndexA: highlightIndexA,
        phaseTitle: 'Update $name',
        explanation: '$name updated via `$op`: ${_fmt(prev)} → ${_fmt(env[name])}.',
      );
    }

    // Assignment: x = expr
    final assignMatch = RegExp(r'^([a-zA-Z_]\w*)\s*=\s*(.+)$').firstMatch(trimmed);
    if (assignMatch != null && !trimmed.contains('==')) {
      final name = assignMatch.group(1)!;
      final expr = assignMatch.group(2)!.trim();
      final val = _evalExpr(expr, env);
      env[name] = val;
      return TraceStep(
        lineNumber: lineNo,
        variables: _snapshot(env),
        outputLines: List.from(output),
        arrayValues: val is List
            ? val.take(10).map((e) => e.toString()).toList()
            : (arrayValues ?? _firstListSnapshot(env)),
        highlightIndexA: highlightIndexA,
        phaseTitle: 'Assign $name',
        explanation: 'Bind variable `$name` to ${_fmt(val)}.',
      );
    }

    return TraceStep(
      lineNumber: lineNo,
      variables: _snapshot(env),
      outputLines: List.from(output),
      arrayValues: arrayValues ?? _firstListSnapshot(env),
      highlightIndexA: highlightIndexA,
      phaseTitle: 'Inspect line $lineNo',
      explanation: 'Evaluated `$trimmed` (advanced syntax shown in step preview).',
    );
  }

  static List<dynamic> _evalIterable(String expr, Map<String, dynamic> env) {
    final rangeMatch = RegExp(r'^range\((.+)\)$').firstMatch(expr);
    if (rangeMatch != null) {
      final args = _splitTopLevel(rangeMatch.group(1)!, ',')
          .map((a) => (_evalExpr(a.trim(), env) as num?)?.toInt() ?? 0)
          .toList();
      int start = 0, stop = 0, step = 1;
      if (args.length == 1) {
        stop = args[0];
      } else if (args.length >= 2) {
        start = args[0];
        stop = args[1];
        if (args.length >= 3 && args[2] != 0) step = args[2];
      }
      final out = <int>[];
      if (step > 0) {
        for (var k = start; k < stop && out.length < 20; k += step) {
          out.add(k);
        }
      } else {
        for (var k = start; k > stop && out.length < 20; k += step) {
          out.add(k);
        }
      }
      return out;
    }
    final val = _evalExpr(expr, env);
    if (val is List) return val;
    if (val is String) return val.split('');
    return const [];
  }

  static dynamic _evalExpr(String expr, Map<String, dynamic> env) {
    if (expr.isEmpty) return '';
    // String literal
    if ((expr.startsWith('"') && expr.endsWith('"')) ||
        (expr.startsWith("'") && expr.endsWith("'"))) {
      return expr.substring(1, expr.length - 1);
    }
    // Boolean
    if (expr == 'True') return true;
    if (expr == 'False') return false;
    // List literal
    if (expr.startsWith('[') && expr.endsWith(']')) {
      final inner = expr.substring(1, expr.length - 1).trim();
      if (inner.isEmpty) return <dynamic>[];
      return _splitTopLevel(inner, ',')
          .map((e) => _evalExpr(e.trim(), env))
          .toList();
    }
    // len(...)
    final lenMatch = RegExp(r'^len\((.+)\)$').firstMatch(expr);
    if (lenMatch != null) {
      final v = _evalExpr(lenMatch.group(1)!.trim(), env);
      if (v is List) return v.length;
      if (v is String) return v.length;
      return 0;
    }
    // sum(...)
    final sumMatch = RegExp(r'^sum\((.+)\)$').firstMatch(expr);
    if (sumMatch != null) {
      final v = _evalExpr(sumMatch.group(1)!.trim(), env);
      if (v is List) {
        return v.fold<num>(0, (a, b) => a + (b is num ? b : 0));
      }
      return 0;
    }
    // Numeric literal
    final asInt = int.tryParse(expr);
    if (asInt != null) return asInt;
    final asDouble = double.tryParse(expr);
    if (asDouble != null) return asDouble;
    // Variable lookup
    if (env.containsKey(expr)) return env[expr];

    // Binary + - * // / % (left-to-right simple precedence)
    for (final op in ['+', '-']) {
      final parts = _splitBinaryOp(expr, op);
      if (parts != null) {
        final l = _evalExpr(parts.$1, env);
        final r = _evalExpr(parts.$2, env);
        if (l is num && r is num) return op == '+' ? l + r : l - r;
        if (op == '+') return '${_fmtRaw(l)}${_fmtRaw(r)}';
      }
    }
    for (final op in ['//', '*', '/', '%']) {
      final parts = _splitBinaryOp(expr, op);
      if (parts != null) {
        final l = _evalExpr(parts.$1, env);
        final r = _evalExpr(parts.$2, env);
        if (l is num && r is num) {
          if (op == '*') return l * r;
          if (r != 0) {
            if (op == '//') return l ~/ r;
            if (op == '/') return l / r;
            if (op == '%') return l % r;
          }
        }
      }
    }
    return expr;
  }

  static (String, String)? _splitBinaryOp(String expr, String op) {
    var depth = 0;
    var inStr = false;
    String quote = '';
    for (var i = expr.length - 1; i >= 0; i--) {
      final ch = expr[i];
      if ((ch == '"' || ch == "'") && (i == 0 || expr[i - 1] != '\\')) {
        if (!inStr) {
          inStr = true;
          quote = ch;
        } else if (quote == ch) {
          inStr = false;
        }
      }
      if (inStr) continue;
      if (ch == ']' || ch == ')') depth++;
      if (ch == '[' || ch == '(') depth--;
      if (depth == 0 && i >= op.length && expr.substring(i - op.length + 1, i + 1) == op) {
        final left = expr.substring(0, i - op.length + 1).trim();
        final right = expr.substring(i + 1).trim();
        if (left.isNotEmpty && right.isNotEmpty) {
          // Guard against unary '-' inside numbers or operators
          if (op == '-' && (left.endsWith('+') || left.endsWith('*') || left.endsWith('/'))) {
            continue;
          }
          // Avoid splitting '//' when checking '/'
          if (op == '/' && (left.endsWith('/') || right.startsWith('/'))) continue;
          return (left, right);
        }
      }
    }
    return null;
  }

  static List<String> _splitTopLevel(String input, String sep) {
    final res = <String>[];
    var buf = StringBuffer();
    var depth = 0;
    var inStr = false;
    String quote = '';
    for (var i = 0; i < input.length; i++) {
      final ch = input[i];
      if ((ch == '"' || ch == "'") && (i == 0 || input[i - 1] != '\\')) {
        if (!inStr) {
          inStr = true;
          quote = ch;
        } else if (quote == ch) {
          inStr = false;
        }
      }
      if (!inStr) {
        if (ch == '[' || ch == '(' || ch == '{') depth++;
        if (ch == ']' || ch == ')' || ch == '}') depth--;
      }
      if (ch == sep && depth == 0 && !inStr) {
        res.add(buf.toString());
        buf = StringBuffer();
      } else {
        buf.write(ch);
      }
    }
    if (buf.isNotEmpty) res.add(buf.toString());
    return res;
  }

  static int _indentOf(String line) {
    var count = 0;
    for (var i = 0; i < line.length; i++) {
      if (line[i] == ' ') {
        count++;
      } else if (line[i] == '\t') {
        count += 4;
      } else {
        break;
      }
    }
    return count;
  }

  static Map<String, String> _snapshot(Map<String, dynamic> env) {
    return env.map((k, v) => MapEntry(k, _fmt(v)));
  }

  static List<String>? _firstListSnapshot(Map<String, dynamic> env) {
    for (final v in env.values) {
      if (v is List && v.isNotEmpty && v.length <= 10) {
        return v.map((e) => e.toString()).toList();
      }
    }
    return null;
  }

  static String _fmt(dynamic v) {
    if (v is String) return "'$v'";
    if (v is List) return '[${v.map(_fmt).join(', ')}]';
    return v.toString();
  }

  static String _fmtRaw(dynamic v) {
    if (v is List) return '[${v.map(_fmt).join(', ')}]';
    return v.toString();
  }
}
