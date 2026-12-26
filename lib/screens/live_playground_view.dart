import 'package:material_ui/material_ui.dart';
import '../services/live_code_runner.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';

class LivePlaygroundView extends StatefulWidget {
  final AppState appState;
  const LivePlaygroundView({super.key, required this.appState});

  @override
  State<LivePlaygroundView> createState() => _LivePlaygroundViewState();
}

class _LivePlaygroundViewState extends State<LivePlaygroundView> {
  static const _templates = <String, String>{
    'Python': '''# Live Python 3.15 Sandbox
nums = [10, 20, 30, 40]
print("Numbers:", nums)
print("Total:", sum(nums))
print("Squares:", [x * x for x in nums])''',
    'JavaScript': '''// Live Node.js 20 Sandbox
const nums = [10, 20, 30, 40];
console.log("Numbers:", nums);
console.log("Total:", nums.reduce((a, b) => a + b, 0));''',
    'Java': '''// Live Java 22 Sandbox
public class prog {
    public static void main(String[] args) {
        int[] nums = {10, 20, 30, 40};
        int sum = 0;
        for (int n : nums) sum += n;
        System.out.println("Total: " + sum);
    }
}''',
    'C++': '''// Live GCC 13 C++ Sandbox
#include <iostream>
#include <vector>
int main() {
    std::vector<int> nums = {10, 20, 30, 40};
    int sum = 0;
    for (int n : nums) sum += n;
    std::cout << "Total: " << sum << std::endl;
    return 0;
}''',
  };

  String _lang = 'Python';
  late TextEditingController _codeCtrl;
  final TextEditingController _stdinCtrl = TextEditingController();
  bool _running = false;
  CodeRunResult? _result;

  @override
  void initState() {
    super.initState();
    _codeCtrl = TextEditingController(text: _templates[_lang]);
  }

  @override
  void dispose() {
    _codeCtrl.dispose();
    _stdinCtrl.dispose();
    super.dispose();
  }

  Future<void> _run() async {
    setState(() {
      _running = true;
      _result = null;
    });
    final res = await LiveCodeRunner.execute(
      language: _lang,
      code: _codeCtrl.text,
      stdin: _stdinCtrl.text,
    );
    if (!mounted) return;
    setState(() {
      _result = res;
      _running = false;
    });
    if (res.success) {
      widget.appState.recordLiveCodeRun();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
      children: [
        Row(
          children: [
            const Icon(Icons.bolt_rounded, color: AppColors.success, size: 18),
            const SizedBox(width: 6),
            Text(
              'Real Cloud Sandbox (Wandbox)',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: context.textPrimary),
            ),
            const Spacer(),
            DropdownButton<String>(
              value: _lang,
              underline: const SizedBox.shrink(),
              items: _templates.keys
                  .map((l) => DropdownMenuItem(value: l, child: Text(l)))
                  .toList(),
              onChanged: (v) {
                if (v == null) return;
                setState(() {
                  _lang = v;
                  _codeCtrl.text = _templates[v]!;
                  _result = null;
                });
              },
            ),
          ],
        ),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFF0A0D18),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.darkBorder),
          ),
          padding: const EdgeInsets.all(12),
          child: TextField(
            controller: _codeCtrl,
            maxLines: 12,
            style: const TextStyle(
              fontFamily: 'monospace',
              fontSize: 12.5,
              color: Color(0xFFE2E8F0),
              height: 1.45,
            ),
            decoration: const InputDecoration(
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              filled: false,
              contentPadding: EdgeInsets.zero,
            ),
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _stdinCtrl,
          decoration: const InputDecoration(
            hintText: 'Optional stdin input...',
            labelText: 'Standard Input (optional)',
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 48,
          child: FilledButton.icon(
            onPressed: _running ? null : _run,
            icon: _running
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                : const Icon(Icons.play_arrow_rounded),
            label: Text(_running ? 'Executing on $_lang…' : 'Run Real $_lang Code (+10 XP)'),
          ),
        ),
        if (_result != null) ...[
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFF0A0D18),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: _result!.success ? AppColors.success : AppColors.danger,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      _result!.success ? Icons.check_circle_rounded : Icons.error_outline_rounded,
                      color: _result!.success ? AppColors.success : AppColors.danger,
                      size: 18,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      _result!.success ? 'Output (Exit 0)' : 'Error (Exit ${_result!.exitCode})',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: _result!.success ? AppColors.success : AppColors.danger,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${_result!.elapsedMs} ms · ${_result!.compiler}',
                      style: const TextStyle(color: AppColors.darkTextMuted, fontSize: 10.5),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (_result!.stdout.isNotEmpty)
                  SelectableText(
                    _result!.stdout,
                    style: const TextStyle(fontFamily: 'monospace', fontSize: 12.5, color: Color(0xFF86EFAC)),
                  ),
                if (_result!.compilerError.isNotEmpty)
                  SelectableText(
                    _result!.compilerError,
                    style: const TextStyle(fontFamily: 'monospace', fontSize: 12, color: Color(0xFFFCA5A5)),
                  ),
                if (_result!.stderr.isNotEmpty)
                  SelectableText(
                    _result!.stderr,
                    style: const TextStyle(fontFamily: 'monospace', fontSize: 12, color: Color(0xFFFCA5A5)),
                  ),
                if (_result!.stdout.isEmpty && _result!.stderr.isEmpty && _result!.compilerError.isEmpty)
                  const Text('(Program exited with no output)',
                      style: TextStyle(fontFamily: 'monospace', fontSize: 12, color: AppColors.darkTextMuted)),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
