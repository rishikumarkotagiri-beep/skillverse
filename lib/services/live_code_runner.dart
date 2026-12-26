import 'dart:convert';
import 'package:http/http.dart' as http;

class CodeRunResult {
  final bool success;
  final String stdout;
  final String stderr;
  final String compilerError;
  final int exitCode;
  final int elapsedMs;
  final String compiler;

  const CodeRunResult({
    required this.success,
    required this.stdout,
    required this.stderr,
    required this.compilerError,
    required this.exitCode,
    required this.elapsedMs,
    required this.compiler,
  });
}

/// Real remote multi-language code execution powered by Wandbox (zero API key required).
/// Supports Python 3.15, JavaScript (Node 20), Java 22, and C++ (GCC 13).
class LiveCodeRunner {
  static const Map<String, String> compilers = {
    'Python': 'cpython-3.15.2',
    'JavaScript': 'nodejs-20.17.0',
    'Java': 'openjdk-jdk-22+36',
    'C++': 'gcc-13.2.0',
  };

  static Future<CodeRunResult> execute({
    required String language,
    required String code,
    String stdin = '',
  }) async {
    final compiler = compilers[language] ?? 'cpython-3.15.2';
    final sw = Stopwatch()..start();

    try {
      final uri = Uri.parse('https://wandbox.org/api/compile.json');
      final payload = <String, dynamic>{
        'compiler': compiler,
        'code': code,
      };
      if (stdin.isNotEmpty) {
        payload['stdin'] = stdin;
      }

      final res = await http
          .post(
            uri,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode(payload),
          )
          .timeout(const Duration(seconds: 22));
      sw.stop();

      if (res.statusCode != 200) {
        return CodeRunResult(
          success: false,
          stdout: '',
          stderr: 'Sandbox returned HTTP ${res.statusCode}. Please try again.',
          compilerError: '',
          exitCode: -1,
          elapsedMs: sw.elapsedMilliseconds,
          compiler: compiler,
        );
      }

      final data = jsonDecode(res.body) as Map<String, dynamic>;
      final statusStr = (data['status']?.toString()) ?? '1';
      final exitCode = int.tryParse(statusStr) ?? 1;
      final out = (data['program_output'] as String?) ?? '';
      final err = (data['program_error'] as String?) ?? '';
      final compErr = (data['compiler_error'] as String?) ?? '';

      return CodeRunResult(
        success: exitCode == 0 && compErr.isEmpty,
        stdout: out,
        stderr: err,
        compilerError: compErr,
        exitCode: exitCode,
        elapsedMs: sw.elapsedMilliseconds,
        compiler: compiler,
      );
    } catch (e) {
      sw.stop();
      return CodeRunResult(
        success: false,
        stdout: '',
        stderr: 'Could not reach code sandbox. Check your internet connection and retry.',
        compilerError: '',
        exitCode: -1,
        elapsedMs: sw.elapsedMilliseconds,
        compiler: compiler,
      );
    }
  }
}
