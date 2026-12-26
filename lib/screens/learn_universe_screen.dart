import 'package:material_ui/material_ui.dart';
import '../services/live_knowledge_service.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/progress_ring.dart';
import '../widgets/skill_icons.dart';
import 'article_reader_screen.dart';
import 'live_quiz_screen.dart';
import 'skill_workspace_screen.dart';

class LearnUniverseScreen extends StatefulWidget {
  final AppState appState;
  const LearnUniverseScreen({super.key, required this.appState});

  @override
  State<LearnUniverseScreen> createState() => _LearnUniverseScreenState();
}

class _LearnUniverseScreenState extends State<LearnUniverseScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  static const _feedTags = ['programming', 'python', 'ai', 'javascript', 'sql', 'devops', 'webdev', 'beginners'];

  String _selectedTag = 'programming';
  String _query = '';
  List<LiveArticle> _articles = [];
  List<LiveSearchHit> _wikiHits = [];
  bool _loadingArticles = true;
  bool _searchingWiki = false;

  @override
  void initState() {
    super.initState();
    _loadFeed();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadFeed() async {
    setState(() => _loadingArticles = true);
    final items = await LiveKnowledgeService.fetchDevArticles(tag: _selectedTag, perPage: 8);
    if (!mounted) return;
    setState(() {
      _articles = items;
      _loadingArticles = false;
    });
  }

  Future<void> _searchLive(String raw) async {
    final q = raw.trim();
    if (q.isEmpty) {
      setState(() => _wikiHits = []);
      return;
    }
    setState(() => _searchingWiki = true);
    final hits = await LiveKnowledgeService.searchTopics(q, limit: 6);
    if (!mounted) return;
    setState(() {
      _wikiHits = hits;
      _searchingWiki = false;
    });
  }

  Future<void> _buildLiveWorkspace(String topic) async {
    final clean = topic.trim();
    if (clean.isEmpty) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        content: Row(
          children: [
            const CircularProgressIndicator(),
            const SizedBox(width: 16),
            Expanded(child: Text('Building real workspace for "$clean"…')),
          ],
        ),
      ),
    );

    final skill = await widget.appState.buildLiveSkillWorkspace(clean);
    if (!mounted) return;
    Navigator.of(context, rootNavigator: true).pop();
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
        title: const Text('Course Universe'),
        actions: [
          TextButton.icon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => LiveQuizScreen(appState: s)),
            ),
            icon: const Icon(Icons.quiz_rounded, size: 18),
            label: const Text('Live Quiz'),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadFeed,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
          children: [
            TextField(
              controller: _searchCtrl,
              textInputAction: TextInputAction.search,
              onChanged: (v) => setState(() => _query = v),
              onSubmitted: _searchLive,
              decoration: InputDecoration(
                hintText: 'Search Wikipedia & live topics (any subject)…',
                prefixIcon: const Icon(Icons.public_rounded),
                suffixIcon: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_query.isNotEmpty)
                      IconButton(
                        icon: const Icon(Icons.clear_rounded, size: 18),
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() {
                            _query = '';
                            _wikiHits = [];
                          });
                        },
                      ),
                    IconButton(
                      tooltip: 'Search live',
                      icon: const Icon(Icons.search_rounded, color: AppColors.accent),
                      onPressed: () => _searchLive(_query),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),

            if (_query.trim().isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: FilledButton.icon(
                  onPressed: () => _buildLiveWorkspace(_query),
                  icon: const Icon(Icons.auto_awesome_rounded),
                  label: Text('Build Live Workspace for "${_query.trim()}"'),
                ),
              ),

            if (_searchingWiki)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Center(child: CircularProgressIndicator()),
              ),

            if (_wikiHits.isNotEmpty) ...[
              Text('Live Search Results',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: context.textPrimary)),
              const SizedBox(height: 8),
              ..._wikiHits.map((h) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Card(
                      child: ListTile(
                        onTap: () => _buildLiveWorkspace(h.title),
                        leading: const Icon(Icons.auto_stories_rounded, color: AppColors.accent),
                        title: Text(h.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                        subtitle: Text(h.snippet, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11.5)),
                        trailing: const Text('Build', style: TextStyle(color: AppColors.primaryBright, fontWeight: FontWeight.w800)),
                      ),
                    ),
                  )),
              const SizedBox(height: 14),
            ],

            // Saved Live + Core Workspaces
            Text('Your Skill Workspaces',
                style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800, color: context.textPrimary)),
            const SizedBox(height: 8),
            SizedBox(
              height: 126,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: s.allSkills.length,
                separatorBuilder: (_, _) => const SizedBox(width: 10),
                itemBuilder: (ctx, i) {
                  final sk = s.allSkills[i];
                  final accent = Color(sk.colorValue);
                  final pct = s.skillCompletion(sk.id);
                  return InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => SkillWorkspaceScreen(appState: s, skillId: sk.id)),
                    ),
                    child: Container(
                      width: 152,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: context.cardBg,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: context.borderColor),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(skillIconFor(sk.iconKey), color: accent, size: 20),
                              const Spacer(),
                              if (sk.isAiGenerated)
                                const Text('LIVE', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: AppColors.success)),
                            ],
                          ),
                          const Spacer(),
                          Text(sk.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800)),
                          const SizedBox(height: 6),
                          ProgressRing(
                            progress: pct,
                            size: 24,
                            strokeWidth: 3,
                            color: accent,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 18),

            // Live Dev.to Articles by Tag
            Row(
              children: [
                Text('Live Tutorials Feed',
                    style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800, color: context.textPrimary)),
                const Spacer(),
                Text('Dev.to API', style: TextStyle(fontSize: 11, color: context.textMuted)),
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 36,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _feedTags.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (ctx, i) {
                  final tag = _feedTags[i];
                  final selected = tag == _selectedTag;
                  return ChoiceChip(
                    label: Text('#$tag'),
                    selected: selected,
                    selectedColor: AppColors.primary,
                    labelStyle: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: selected ? Colors.white : context.textPrimary,
                    ),
                    onSelected: (_) {
                      setState(() => _selectedTag = tag);
                      _loadFeed();
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: 12),

            if (_loadingArticles)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 28),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_articles.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text('No live tutorials loaded right now. Check internet and pull to refresh.',
                      style: TextStyle(color: context.textMuted)),
                ),
              )
            else
              ..._articles.map((art) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Card(
                      child: ListTile(
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => ArticleReaderScreen(appState: s, article: art),
                          ),
                        ),
                        title: Text(art.title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            '${art.author} · ${art.readingMinutes}m · ${art.description}',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 11.5, color: context.textMuted),
                          ),
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                      ),
                    ),
                  )),
          ],
        ),
      ),
    );
  }
}
