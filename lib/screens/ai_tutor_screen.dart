import 'package:material_ui/material_ui.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';

class AiTutorScreen extends StatefulWidget {
  final AppState appState;
  const AiTutorScreen({super.key, required this.appState});

  @override
  State<AiTutorScreen> createState() => _AiTutorScreenState();
}

class _AiTutorScreenState extends State<AiTutorScreen> {
  final TextEditingController _inputCtrl = TextEditingController();
  final ScrollController _scrollCtrl = ScrollController();
  String _mode = 'Explain Simply';

  static const _modes = [
    'Explain Simply',
    'Real-World Example',
    'Step-by-Step',
    'Quiz Me',
    'Weak Areas',
    'Mock Interview',
    'Study Plan',
  ];

  @override
  void dispose() {
    _inputCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _send([String? overrideText]) {
    final text = (overrideText ?? _inputCtrl.text).trim();
    if (text.isEmpty) return;
    _inputCtrl.clear();
    widget.appState.sendTutorMessage(text, mode: _mode).then((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent + 160,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.appState;
    final ctxSkill = s.tutorContextSkill;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('AI Personal Tutor'),
            Text(
              s.hasLiveApiKey
                  ? 'Live ${s.apiProvider.toUpperCase()} Connected'
                  : 'Smart Adaptive Engine (Offline Ready)',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: s.hasLiveApiKey ? AppColors.success : AppColors.accent,
              ),
            ),
          ],
        ),
        actions: [
          PopupMenuButton<String>(
            tooltip: 'Switch skill context',
            icon: const Icon(Icons.tune_rounded),
            onSelected: s.setTutorContextSkill,
            itemBuilder: (_) => s.allSkills
                .map((sk) => PopupMenuItem(
                      value: sk.id,
                      child: Row(
                        children: [
                          if (sk.id == ctxSkill.id)
                            const Icon(Icons.check_rounded, size: 16, color: AppColors.primary)
                          else
                            const SizedBox(width: 16),
                          const SizedBox(width: 8),
                          Text(sk.title),
                        ],
                      ),
                    ))
                .toList(),
          ),
          IconButton(
            tooltip: 'Clear chat',
            onPressed: s.clearChat,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          // Active context strip + teaching mode chips
          Container(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Context: ${ctxSkill.title} · Weak areas: ${s.weakTopics.isEmpty ? "None" : s.weakTopics.take(2).join(", ")}',
                  style: TextStyle(fontSize: 11.5, color: context.textMuted, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 34,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _modes.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 7),
                    itemBuilder: (ctx, i) {
                      final m = _modes[i];
                      final selected = m == _mode;
                      return ChoiceChip(
                        label: Text(m),
                        visualDensity: VisualDensity.compact,
                        selected: selected,
                        selectedColor: AppColors.primary,
                        labelStyle: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: selected ? Colors.white : context.textPrimary,
                        ),
                        onSelected: (_) => setState(() => _mode = m),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          // Messages
          Expanded(
            child: ListView.builder(
              controller: _scrollCtrl,
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
              itemCount: s.chatMessages.length + (s.tutorBusy ? 1 : 0),
              itemBuilder: (ctx, i) {
                if (i == s.chatMessages.length) {
                  return Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                        color: context.cardBg,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: context.borderColor),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                          SizedBox(width: 10),
                          Text('Thinking like a great teacher…', style: TextStyle(fontSize: 12.5)),
                        ],
                      ),
                    ),
                  );
                }

                final msg = s.chatMessages[i];
                final isUser = msg.isUser;
                return Align(
                  alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    constraints: BoxConstraints(maxWidth: MediaQuery.of(ctx).size.width * 0.84),
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      gradient: isUser ? AppColors.brandGradient : null,
                      color: isUser ? null : context.cardBg,
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(18),
                        topRight: const Radius.circular(18),
                        bottomLeft: Radius.circular(isUser ? 18 : 4),
                        bottomRight: Radius.circular(isUser ? 4 : 18),
                      ),
                      border: isUser ? null : Border.all(color: context.borderColor),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (!isUser && msg.modeTag != null) ...[
                          Text(
                            msg.modeTag!.toUpperCase(),
                            style: const TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.9,
                              color: AppColors.accent,
                            ),
                          ),
                          const SizedBox(height: 5),
                        ],
                        _RichMessageText(
                          text: msg.content,
                          color: isUser ? Colors.white : context.textPrimary,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // Quick prompt row
          if (s.chatMessages.length <= 2)
            SizedBox(
              height: 36,
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                scrollDirection: Axis.horizontal,
                children: [
                  'Explain Newton’s third law simply',
                  'Walk me through Two Sum',
                  'Give me a 7-day study plan',
                  'Quiz me on my weak areas',
                ].map((q) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ActionChip(
                      label: Text(q, style: const TextStyle(fontSize: 11.5)),
                      visualDensity: VisualDensity.compact,
                      onPressed: () => _send(q),
                    ),
                  );
                }).toList(),
              ),
            ),

          // Input bar
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
              decoration: BoxDecoration(
                color: context.cardBg,
                border: Border(top: BorderSide(color: context.borderColor)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _inputCtrl,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _send(),
                      decoration: const InputDecoration(
                        hintText: 'Ask any doubt, topic, or code question…',
                        contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    style: IconButton.styleFrom(backgroundColor: AppColors.primary),
                    onPressed: s.tutorBusy ? null : () => _send(),
                    icon: const Icon(Icons.send_rounded, color: Colors.white),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RichMessageText extends StatelessWidget {
  final String text;
  final Color color;
  const _RichMessageText({required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    final cleaned = text
        .replaceAll('### ', '')
        .replaceAll('**', '')
        .replaceAll('```python\n', '')
        .replaceAll('```', '');
    return Text(
      cleaned,
      style: TextStyle(fontSize: 13.5, height: 1.45, color: color),
    );
  }
}
