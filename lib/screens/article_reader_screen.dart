import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/live_knowledge_service.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';

class ArticleReaderScreen extends StatefulWidget {
  final AppState appState;
  final LiveArticle article;

  const ArticleReaderScreen({
    super.key,
    required this.appState,
    required this.article,
  });

  @override
  State<ArticleReaderScreen> createState() => _ArticleReaderScreenState();
}

class _ArticleReaderScreenState extends State<ArticleReaderScreen> {
  String? _body;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final body = await LiveKnowledgeService.fetchDevArticleBody(widget.article.id);
    if (!mounted) return;
    setState(() {
      _body = body;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final a = widget.article;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Live Guide'),
        actions: [
          IconButton(
            tooltip: 'Open original article',
            onPressed: () => launchUrl(Uri.parse(a.url), mode: LaunchMode.externalApplication),
            icon: const Icon(Icons.open_in_new_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 36),
        children: [
          Text(
            a.title,
            style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800, color: context.textPrimary, height: 1.25),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              Text('By ${a.author}', style: const TextStyle(fontSize: 12, color: AppColors.accent, fontWeight: FontWeight.w700)),
              Text('· ${a.readingMinutes} min read', style: TextStyle(fontSize: 12, color: context.textMuted)),
              ...a.tags.take(3).map((t) => Text('#$t', style: TextStyle(fontSize: 12, color: context.textMuted))),
            ],
          ),
          const SizedBox(height: 16),
          if (_loading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 48),
              child: Center(child: CircularProgressIndicator()),
            )
          else
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: SelectableText(
                  _cleanMarkdown(_body ?? a.description),
                  style: TextStyle(fontSize: 14, height: 1.55, color: context.textPrimary),
                ),
              ),
            ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () {
              widget.appState.setTab(3);
              Navigator.of(context).popUntil((r) => r.isFirst);
              widget.appState.sendTutorMessage('Summarize and explain: ${a.title}', mode: 'Explain Simply');
            },
            icon: const Icon(Icons.smart_toy_rounded),
            label: const Text('Ask AI Tutor About This Guide'),
          ),
        ],
      ),
    );
  }

  String _cleanMarkdown(String md) {
    return md
        .replaceAll(RegExp(r'^---[\s\S]*?---', multiLine: true), '')
        .replaceAll(RegExp(r'!\[[^\]]*\]\([^)]*\)'), '')
        .replaceAll(RegExp(r'\[([^\]]+)\]\([^)]*\)'), r'$1')
        .replaceAll('```', '\n────────────────\n')
        .replaceAll('## ', '\n▸ ')
        .replaceAll('# ', '\n▸ ')
        .replaceAll('**', '')
        .trim();
  }
}
