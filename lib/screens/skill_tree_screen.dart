import 'package:material_ui/material_ui.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/progress_ring.dart';
import '../widgets/skill_icons.dart';
import 'skill_workspace_screen.dart';

class SkillTreeScreen extends StatelessWidget {
  final AppState appState;
  const SkillTreeScreen({super.key, required this.appState});

  static const _nodes = [
    _TreeNode(id: 'python', label: 'Python', x: 0.5, y: 0.08, parents: []),
    _TreeNode(id: 'sql', label: 'SQL & DB', x: 0.2, y: 0.26, parents: ['python']),
    _TreeNode(id: 'dsa', label: 'DSA', x: 0.5, y: 0.28, parents: ['python']),
    _TreeNode(id: 'java_js', label: 'JS & React', x: 0.8, y: 0.26, parents: ['python']),
    _TreeNode(id: 'playwright', label: 'Automation', x: 0.78, y: 0.52, parents: ['dsa', 'java_js']),
    _TreeNode(id: 'ai_ml', label: 'AI & ML', x: 0.34, y: 0.54, parents: ['sql', 'dsa']),
    _TreeNode(id: 'genai', label: 'GenAI & Agents', x: 0.34, y: 0.78, parents: ['ai_ml']),
    _TreeNode(id: 'physics', label: 'Physics Lab', x: 0.76, y: 0.78, parents: []),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Interactive Skill Tree')),
      body: ListenableBuilder(
        listenable: appState,
        builder: (ctx, _) {
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: Text(
                  'Tap any node to inspect mastery, prerequisites, and launch its workspace.',
                  style: TextStyle(fontSize: 12.5, color: context.textMuted),
                ),
              ),
              Expanded(
                child: LayoutBuilder(
                  builder: (ctx, constraints) {
                    final w = constraints.maxWidth;
                    final h = constraints.maxHeight;
                    return Stack(
                      children: [
                        CustomPaint(
                          size: Size(w, h),
                          painter: _EdgePainter(
                            nodes: _nodes,
                            appState: appState,
                            isDark: context.isDark,
                          ),
                        ),
                        ..._nodes.map((n) {
                          final sk = appState.getSkill(n.id);
                          final mastery = appState.skillMasteryPercent(n.id);
                          final accent = Color(sk.colorValue);
                          final left = (n.x * w) - 48;
                          final top = (n.y * h) - 40;
                          return Positioned(
                            left: left.clamp(8.0, w - 104.0),
                            top: top.clamp(8.0, h - 98.0),
                            child: GestureDetector(
                              onTap: () => _showNodeSheet(context, n, mastery, accent),
                              child: SizedBox(
                                width: 96,
                                child: Column(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(6),
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: context.cardBg,
                                        boxShadow: [
                                          BoxShadow(
                                            color: accent.withValues(alpha: 0.35),
                                            blurRadius: 14,
                                          ),
                                        ],
                                      ),
                                      child: ProgressRing(
                                        progress: mastery / 100,
                                        size: 56,
                                        strokeWidth: 5,
                                        color: accent,
                                        child: Icon(
                                          skillIconFor(sk.iconKey),
                                          color: accent,
                                          size: 22,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    Text(
                                      n.label,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w800,
                                        color: context.textPrimary,
                                      ),
                                    ),
                                    Text(
                                      '$mastery% mastered',
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: mastery >= 70 ? AppColors.success : context.textMuted,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }),
                      ],
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showNodeSheet(
    BuildContext context,
    _TreeNode node,
    int mastery,
    Color accent,
  ) {
    final sk = appState.getSkill(node.id);
    showModalBottomSheet(
      context: context,
      backgroundColor: context.cardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ProgressRing(
                  progress: mastery / 100,
                  size: 54,
                  strokeWidth: 5,
                  color: accent,
                  child: Text('$mastery%', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12)),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(sk.title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                      Text(sk.level, style: TextStyle(fontSize: 12, color: context.textMuted)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(sk.tagline, style: TextStyle(color: context.textPrimary, height: 1.4)),
            if (node.parents.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                'Prerequisites: ${node.parents.map((p) => appState.getSkill(p).title).join(" → ")}',
                style: TextStyle(fontSize: 12, color: AppColors.accent, fontWeight: FontWeight.w600),
              ),
            ],
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: FilledButton(
                onPressed: () {
                  Navigator.of(ctx).pop();
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => SkillWorkspaceScreen(appState: appState, skillId: sk.id),
                    ),
                  );
                },
                child: const Text('Open Skill Workspace'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TreeNode {
  final String id;
  final String label;
  final double x;
  final double y;
  final List<String> parents;

  const _TreeNode({
    required this.id,
    required this.label,
    required this.x,
    required this.y,
    required this.parents,
  });
}

class _EdgePainter extends CustomPainter {
  final List<_TreeNode> nodes;
  final AppState appState;
  final bool isDark;

  _EdgePainter({
    required this.nodes,
    required this.appState,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final map = {for (final n in nodes) n.id: n};
    for (final node in nodes) {
      final childPt = Offset(node.x * size.width, node.y * size.height - 6);
      for (final pId in node.parents) {
        final parent = map[pId];
        if (parent == null) continue;
        final parentPt = Offset(parent.x * size.width, parent.y * size.height - 6);
        final active = appState.skillMasteryPercent(pId) >= 35;
        final paint = Paint()
          ..color = active
              ? AppColors.accent.withValues(alpha: 0.75)
              : (isDark ? AppColors.darkBorder : AppColors.lightBorder)
          ..strokeWidth = active ? 2.5 : 1.6
          ..style = PaintingStyle.stroke;

        final path = Path()
          ..moveTo(parentPt.dx, parentPt.dy)
          ..cubicTo(
            parentPt.dx,
            (parentPt.dy + childPt.dy) / 2,
            childPt.dx,
            (parentPt.dy + childPt.dy) / 2,
            childPt.dx,
            childPt.dy,
          );
        canvas.drawPath(path, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _EdgePainter old) => true;
}
