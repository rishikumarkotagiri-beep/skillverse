import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import 'skill_workspace_screen.dart';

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
          _scrollCtrl.position.maxScrollExtent + 220,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _openWorkspaceFor(String query) async {
    final skill = await widget.appState.buildLiveSkillWorkspace(query);
    if (!mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SkillWorkspaceScreen(appState: widget.appState, skillId: skill.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.appState;
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('AI Personal Tutor'),
            Text(
              s.hasLiveApiKey
                  ? 'Connected: ${s.apiProvider.toUpperCase()}'
                  : 'Live AI + Web Knowledge · Free & Active',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.success,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Clear chat',
            onPressed: s.clearChat,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          SizedBox(
            height: 40,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 14),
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
          const Divider(height: 1),

          Expanded(
            child: ListView.builder(
              controller: _scrollCtrl,
              padding: const EdgeInsets.all(14),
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
                          SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2)),
                          SizedBox(width: 10),
                          Text('Searching live AI & web knowledge…', style: TextStyle(fontSize: 12.5)),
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
                    constraints: BoxConstraints(maxWidth: MediaQuery.of(ctx).size.width * 0.86),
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
                              letterSpacing: 0.8,
                              color: AppColors.success,
                            ),
                          ),
                          const SizedBox(height: 5),
                        ],
                        SelectableText(
                          msg.content.replaceAll('**', '').replaceAll('### ', ''),
                          style: TextStyle(
                            fontSize: 13.5,
                            height: 1.48,
                            color: isUser ? Colors.white : context.textPrimary,
                          ),
                        ),
                        if (!isUser && msg.referenceLinks.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: msg.referenceLinks.take(3).map((link) {
                              return ActionChip(
                                visualDensity: VisualDensity.compact,
                                avatar: const Icon(Icons.open_in_new_rounded, size: 13, color: AppColors.accent),
                                label: Text(
                                  link.key.length > 32 ? '${link.key.substring(0, 32)}…' : link.key,
                                  style: const TextStyle(fontSize: 10.5),
                                ),
                                onPressed: () => launchUrl(
                                  Uri.parse(link.value),
                                  mode: LaunchMode.externalApplication,
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                        if (isUser) ...[
                          const SizedBox(height: 6),
                          GestureDetector(
                            onTap: () => _openWorkspaceFor(msg.content),
                            child: const Text(
                              '↗ Open as Live Workspace',
                              style: TextStyle(color: Colors.white70, fontSize: 10.5, fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          if (s.chatMessages.length <= 2)
            SizedBox(
              height: 36,
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                scrollDirection: Axis.horizontal,
                children: [
                  'What is Quantum Computing?',
                  'Explain Newton third law',
                  'Python decorators explained',
                  'What are Black Holes?',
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
                        hintText: 'Ask anything — no API key needed…',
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
