import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../data/visualizer_presets.dart';
import '../models/skill_models.dart';
import '../services/python_tracer.dart';
import '../theme/app_theme.dart';
import '../widgets/code_block.dart';

class VisualExplainerView extends StatefulWidget {
  final String initialPresetId;
  const VisualExplainerView({
    super.key,
    this.initialPresetId = 'sum_list',
  });

  @override
  State<VisualExplainerView> createState() => _VisualExplainerViewState();
}

class _VisualExplainerViewState extends State<VisualExplainerView> {
  late VisualizerPreset _preset;
  int _stepIndex = 0;
  Timer? _timer;
  bool _playing = false;
  late TextEditingController _customCtrl;
  bool _showCustomEditor = false;

  @override
  void initState() {
    super.initState();
    _preset = VisualizerPresets.byId(widget.initialPresetId);
    _customCtrl = TextEditingController(text: '''numbers = [10, 20, 30, 40]
total = 0

for n in numbers:
    total += n

print("Sum:", total)''');
  }

  @override
  void dispose() {
    _timer?.cancel();
    _customCtrl.dispose();
    super.dispose();
  }

  void _stop() {
    _timer?.cancel();
    _timer = null;
    if (_playing) setState(() => _playing = false);
  }

  void _togglePlay() {
    if (_playing) {
      _stop();
      return;
    }
    if (_stepIndex >= _preset.steps.length - 1) {
      setState(() => _stepIndex = 0);
    }
    setState(() => _playing = true);
    _timer = Timer.periodic(const Duration(milliseconds: 1150), (_) {
      if (!mounted) return;
      if (_stepIndex + 1 < _preset.steps.length) {
        setState(() => _stepIndex++);
      } else {
        _stop();
      }
    });
  }

  void _selectPreset(VisualizerPreset preset) {
    _stop();
    setState(() {
      _preset = preset;
      _stepIndex = 0;
      _showCustomEditor = false;
    });
  }

  void _runCustomCode() {
    _stop();
    final traced = PythonTracer.trace(_customCtrl.text);
    setState(() {
      _preset = traced;
      _stepIndex = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final step = _preset.steps[_stepIndex.clamp(0, _preset.steps.length - 1)];
    final total = _preset.steps.length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        // Preset pills
        SizedBox(
          height: 36,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              ...VisualizerPresets.presets.map((p) {
                final selected = p.id == _preset.id && !_showCustomEditor;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(p.title),
                    selected: selected,
                    selectedColor: AppColors.primary,
                    labelStyle: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: selected ? Colors.white : context.textPrimary,
                    ),
                    onSelected: (_) => _selectPreset(p),
                  ),
                );
              }),
              ChoiceChip(
                avatar: const Icon(Icons.edit_note_rounded, size: 16),
                label: const Text('Custom Python'),
                selected: _showCustomEditor,
                selectedColor: AppColors.accentDeep,
                labelStyle: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: _showCustomEditor ? Colors.white : context.textPrimary,
                ),
                onSelected: (_) {
                  _stop();
                  setState(() => _showCustomEditor = true);
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        if (_showCustomEditor) ...[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Safe In-App Python Subset Tracer',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 13.5,
                      color: context.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Supports variables, lists, arithmetic, +=/-=, for loops, range(), and print().',
                    style: TextStyle(fontSize: 11.5, color: context.textMuted),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _customCtrl,
                    maxLines: 7,
                    style: const TextStyle(fontFamily: 'monospace', fontSize: 12.5),
                  ),
                  const SizedBox(height: 10),
                  FilledButton.icon(
                    onPressed: _runCustomCode,
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: const Text('Trace Step-by-Step'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],

        // Step Header Banner
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: context.isDark
                  ? [const Color(0xFF1A1740), const Color(0xFF0E253A)]
                  : [const Color(0xFFEDE9FE), const Color(0xFFE0F2FE)],
            ),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.primary.withValues(alpha: 0.35)),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '${_stepIndex + 1} / $total',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      step.phaseTitle,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                        color: context.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      step.explanation,
                      style: TextStyle(fontSize: 12.5, color: context.textMuted, height: 1.35),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Highlighted CodeBlock
        CodeBlock(
          code: _preset.code,
          language: _preset.language,
          activeLine: step.lineNumber,
          showCopy: true,
        ),
        const SizedBox(height: 10),

        // Playback controls
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Column(
              children: [
                Slider(
                  value: _stepIndex.toDouble(),
                  min: 0,
                  max: (total - 1).clamp(1, 999).toDouble(),
                  divisions: total > 1 ? total - 1 : 1,
                  onChanged: total > 1
                      ? (v) {
                          _stop();
                          setState(() => _stepIndex = v.round());
                        }
                      : null,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    IconButton(
                      tooltip: 'Reset',
                      onPressed: () {
                        _stop();
                        setState(() => _stepIndex = 0);
                      },
                      icon: const Icon(Icons.replay_rounded),
                    ),
                    IconButton.filledTonal(
                      tooltip: 'Previous step',
                      onPressed: _stepIndex > 0
                          ? () {
                              _stop();
                              setState(() => _stepIndex--);
                            }
                          : null,
                      icon: const Icon(Icons.chevron_left_rounded),
                    ),
                    FilledButton.icon(
                      onPressed: _togglePlay,
                      icon: Icon(_playing ? Icons.pause_rounded : Icons.play_arrow_rounded),
                      label: Text(_playing ? 'Pause' : 'Play'),
                    ),
                    IconButton.filledTonal(
                      tooltip: 'Next step',
                      onPressed: _stepIndex < total - 1
                          ? () {
                              _stop();
                              setState(() => _stepIndex++);
                            }
                          : null,
                      icon: const Icon(Icons.chevron_right_rounded),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),

        // Array / Memory Boxes Visualizer
        if (step.arrayValues != null && step.arrayValues!.isNotEmpty) ...[
          Text(
            'Data Structure View',
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
              color: context.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: List.generate(step.arrayValues!.length, (i) {
                final isMid = step.highlightMid == i;
                final isA = step.highlightIndexA == i;
                final isB = step.highlightIndexB == i;
                Color border = context.borderColor;
                Color fill = context.cardBg;
                String? badge;
                if (isMid) {
                  border = AppColors.success;
                  fill = AppColors.success.withValues(alpha: 0.22);
                  badge = 'mid';
                } else if (isA && isB) {
                  border = AppColors.accent;
                  fill = AppColors.accent.withValues(alpha: 0.2);
                  badge = 'L/R';
                } else if (isA) {
                  border = AppColors.primaryBright;
                  fill = AppColors.primary.withValues(alpha: 0.22);
                  badge = 'ptr';
                } else if (isB) {
                  border = AppColors.warning;
                  fill = AppColors.warning.withValues(alpha: 0.2);
                  badge = 'hi';
                }
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Column(
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        constraints: const BoxConstraints(minWidth: 50),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                        decoration: BoxDecoration(
                          color: fill,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: border, width: badge != null ? 2 : 1),
                        ),
                        child: Text(
                          step.arrayValues![i],
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'monospace',
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
                            color: context.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        badge ?? '[$i]',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: badge != null ? FontWeight.w800 : FontWeight.w500,
                          color: badge != null ? border : context.textMuted,
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: 14),
        ],

        // Live Variable Inspector
        Text(
          'Variables in Memory',
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w800,
            color: context.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: step.variables.isEmpty
              ? [Text('No variables assigned yet.', style: TextStyle(color: context.textMuted))]
              : step.variables.entries.map((e) {
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: context.cardBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.accent.withValues(alpha: 0.4)),
                    ),
                    child: RichText(
                      text: TextSpan(
                        style: TextStyle(fontFamily: 'monospace', fontSize: 12.5, color: context.textPrimary),
                        children: [
                          TextSpan(
                            text: '${e.key} = ',
                            style: const TextStyle(color: AppColors.accent, fontWeight: FontWeight.w700),
                          ),
                          TextSpan(text: e.value),
                        ],
                      ),
                    ),
                  );
                }).toList(),
        ),
        const SizedBox(height: 14),

        // Call Stack & Console Output side-by-side
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.layers_rounded, size: 15, color: AppColors.primaryBright),
                          SizedBox(width: 6),
                          Text('Call Stack', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ...step.stackFrames.reversed.map(
                        (f) => Container(
                          width: double.infinity,
                          margin: const EdgeInsets.only(bottom: 5),
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            f,
                            style: const TextStyle(fontFamily: 'monospace', fontSize: 11.5),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.terminal_rounded, size: 15, color: AppColors.success),
                          SizedBox(width: 6),
                          Text('Console Output', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      if (step.outputLines.isEmpty)
                        Text('(no output yet)',
                            style: TextStyle(fontFamily: 'monospace', fontSize: 11.5, color: context.textMuted))
                      else
                        ...step.outputLines.map(
                          (o) => Text(
                            '> $o',
                            style: const TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 12,
                              color: AppColors.success,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
