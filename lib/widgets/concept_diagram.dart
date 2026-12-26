import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../services/live_knowledge_service.dart';
import '../theme/app_theme.dart';

/// Strict allowlist of 100% factually accurate, custom-painted animated diagrams.
/// Any key NOT in this set is NEVER rendered as a fake/unrelated placeholder.
const Set<String> kVerifiedDiagramKeys = {
  'place_value',
  'number_line',
  'fraction_bar',
  'rect_area_perimeter',
  'simple_circuit',
  'ohms_law',
  'light_shadow',
  'mirror_concave',
  'lens_convex',
  'magnet_poles',
  'photosynthesis',
  'ph_scale',
  'cell_structure',
  'wave',
  'pythagoras',
  'trig_triangle',
  'parabola',
  'newtons_third_law',
  'pressure_force',
  'atom_bohr',
  'pn_junction',
  'matrix_grid',
  'osi_layers',
  'compiler_phases',
  'cpu_scheduling',
  'flip_flop_clock',
  'sql_pipeline',
  'array_memory',
  'two_sum_hashmap',
  'linked_list',
  'stack_queue',
  'binary_tree',
  'hash_table',
  'bigo_curves',
  'rag_pipeline',
  'optical_fiber',
  'sets_venn',
  'circle_tangent',
  'heart_circulation',
  'probability_dice',
  'cartesian_plane',
};

/// Crisp, accurately labeled, smoothly ANIMATED educational diagram card.
/// Shows ONLY verified matching diagrams (never unrelated fallback boxes!).
/// If `diagramKey` is null/empty, renders only the optional Real Wikipedia Photo card.
class ConceptDiagramCard extends StatefulWidget {
  final String? diagramKey;
  final String? caption;
  final String? wikiLookupTitle;

  const ConceptDiagramCard({
    super.key,
    this.diagramKey,
    this.caption,
    this.wikiLookupTitle,
  });

  static bool hasValidDiagram(String? key) =>
      key != null && key.isNotEmpty && kVerifiedDiagramKeys.contains(key);

  @override
  State<ConceptDiagramCard> createState() => _ConceptDiagramCardState();
}

class _ConceptDiagramCardState extends State<ConceptDiagramCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim;
  String? _imageUrl;
  bool _showPhoto = false;
  bool _loadingPhoto = false;
  bool _paused = false;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3600),
    )..repeat();
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  void _togglePause() {
    setState(() {
      _paused = !_paused;
      if (_paused) {
        _anim.stop();
      } else {
        _anim.repeat();
      }
    });
  }

  Future<void> _fetchPhoto() async {
    if (_imageUrl != null) {
      setState(() => _showPhoto = !_showPhoto);
      return;
    }
    final title = widget.wikiLookupTitle;
    if (title == null || title.isEmpty) return;
    setState(() => _loadingPhoto = true);
    final article = await LiveKnowledgeService.fetchWikiArticle(title);
    if (!mounted) return;
    setState(() {
      _loadingPhoto = false;
      _imageUrl = article?.thumbnailUrl;
      if (_imageUrl != null) _showPhoto = true;
    });
    if (_imageUrl == null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No verified photo found on Wikipedia for this topic.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasDiagram = ConceptDiagramCard.hasValidDiagram(widget.diagramKey);
    final hasWiki = widget.wikiLookupTitle != null && widget.wikiLookupTitle!.trim().isNotEmpty;

    // Never show an empty or misleading diagram box!
    if (!hasDiagram && !hasWiki) {
      return const SizedBox.shrink();
    }

    // If no custom vector diagram matches this topic, show a compact verified-photo launcher
    if (!hasDiagram && hasWiki && !_showPhoto) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: BoxDecoration(
          color: context.cardElevated,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: context.borderColor),
        ),
        child: Row(
          children: [
            const Icon(Icons.photo_library_outlined, size: 19, color: AppColors.accent),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Load verified reference image from Wikipedia for "${widget.wikiLookupTitle}"',
                style: TextStyle(fontSize: 12, color: context.textMuted),
              ),
            ),
            TextButton(
              onPressed: _loadingPhoto ? null : _fetchPhoto,
              child: _loadingPhoto
                  ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('Load Image'),
            ),
          ],
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF0A0F1F),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.accent.withValues(alpha: 0.38)),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.14),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 8, 4),
            child: Row(
              children: [
                const Icon(Icons.auto_graph_rounded, size: 16, color: AppColors.accent),
                const SizedBox(width: 6),
                Text(
                  _showPhoto ? 'VERIFIED WIKIPEDIA IMAGE' : 'ANIMATED CONCEPT DIAGRAM',
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.9,
                    color: AppColors.accent,
                  ),
                ),
                const Spacer(),
                if (hasDiagram && !_showPhoto)
                  IconButton(
                    tooltip: _paused ? 'Play animation' : 'Pause animation',
                    visualDensity: VisualDensity.compact,
                    onPressed: _togglePause,
                    icon: Icon(
                      _paused ? Icons.play_arrow_rounded : Icons.pause_rounded,
                      size: 18,
                      color: AppColors.accent,
                    ),
                  ),
                if (hasWiki)
                  TextButton.icon(
                    style: TextButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                    ),
                    onPressed: _loadingPhoto ? null : _fetchPhoto,
                    icon: _loadingPhoto
                        ? const SizedBox(
                            width: 12,
                            height: 12,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Icon(
                            _showPhoto && hasDiagram ? Icons.draw_rounded : Icons.photo_outlined,
                            size: 14,
                          ),
                    label: Text(
                      _showPhoto ? (hasDiagram ? 'Diagram' : 'Hide') : 'Photo',
                      style: const TextStyle(fontSize: 11),
                    ),
                  ),
              ],
            ),
          ),
          if (_showPhoto && _imageUrl != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.network(
                  _imageUrl!,
                  height: 205,
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => const SizedBox(
                    height: 100,
                    child: Center(
                      child: Text(
                        'Could not load external image.',
                        style: TextStyle(color: Colors.white60, fontSize: 12),
                      ),
                    ),
                  ),
                ),
              ),
            )
          else if (hasDiagram)
            SizedBox(
              height: 196,
              width: double.infinity,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                child: AnimatedBuilder(
                  animation: _anim,
                  builder: (_, _) => CustomPaint(
                    painter: _ConceptPainter(widget.diagramKey!, _anim.value),
                  ),
                ),
              ),
            ),
          if (widget.caption != null && widget.caption!.isNotEmpty)
            Container(
              padding: const EdgeInsets.fromLTRB(14, 4, 14, 12),
              child: Text(
                widget.caption!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 11.5,
                  color: Color(0xFFB3BDE0),
                  height: 1.35,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ConceptPainter extends CustomPainter {
  final String keyName;
  final double t; // 0..1 animation phase

  _ConceptPainter(this.keyName, this.t);

  void _label(
    Canvas canvas,
    String text,
    Offset pos,
    Color color, {
    double size = 11,
    bool bold = false,
    bool center = true,
  }) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: size,
          fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
          height: 1.2,
        ),
      ),
      textAlign: center ? TextAlign.center : TextAlign.left,
      textDirection: TextDirection.ltr,
    )..layout();
    final dx = center ? pos.dx - tp.width / 2 : pos.dx;
    tp.paint(canvas, Offset(dx, pos.dy - tp.height / 2));
  }

  void _arrow(Canvas canvas, Offset from, Offset to, Color color, {double stroke = 2.4}) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = stroke
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(from, to, paint);
    final angle = math.atan2(to.dy - from.dy, to.dx - from.dx);
    const len = 8.0;
    final p1 = Offset(to.dx - len * math.cos(angle - 0.5), to.dy - len * math.sin(angle - 0.5));
    final p2 = Offset(to.dx - len * math.cos(angle + 0.5), to.dy - len * math.sin(angle + 0.5));
    canvas.drawPath(
      Path()
        ..moveTo(to.dx, to.dy)
        ..lineTo(p1.dx, p1.dy)
        ..moveTo(to.dx, to.dy)
        ..lineTo(p2.dx, p2.dy),
      paint,
    );
  }

  void _box(
    Canvas canvas,
    Rect r,
    Color fill,
    Color border,
    String text, {
    Color textColor = Colors.white,
    double fontSize = 10.5,
    double radius = 8,
  }) {
    final rr = RRect.fromRectAndRadius(r, Radius.circular(radius));
    canvas.drawRRect(rr, Paint()..color = fill);
    canvas.drawRRect(
      rr,
      Paint()
        ..color = border
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );
    _label(canvas, text, r.center, textColor, size: fontSize, bold: true);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final pulse = 0.5 + 0.5 * math.sin(t * 2 * math.pi);

    switch (keyName) {
      case 'place_value':
        final labels = ['Cr', 'TL', 'L', 'TTh', 'Th', 'H', 'T', 'O'];
        final digits = ['1', '2', '3', '4', '5', '6', '7', '8'];
        final bw = (w * 0.90) / labels.length;
        _label(canvas, 'Indian Place Value System: 1,23,45,678', Offset(w * 0.5, h * 0.14), AppColors.accent, size: 11.5, bold: true);
        for (var i = 0; i < labels.length; i++) {
          final x = w * 0.05 + i * bw;
          final hi = i == (t * labels.length).floor() % labels.length;
          _box(canvas, Rect.fromLTWH(x + 2, h * 0.28, bw - 4, h * 0.20),
              hi ? AppColors.primary.withValues(alpha: 0.55) : const Color(0xFF17203B),
              hi ? AppColors.accent : AppColors.darkBorder, labels[i], fontSize: 10);
          _box(canvas, Rect.fromLTWH(x + 2, h * 0.51, bw - 4, h * 0.24),
              const Color(0xFF0E162B), hi ? AppColors.success : AppColors.darkBorder, digits[i], fontSize: 13);
        }
        _label(canvas, '1 Crore = 100 Lakhs = 10 Million  |  1 Lakh = 100,000', Offset(w * 0.5, h * 0.89), Colors.white70, size: 10.5);
        break;

      case 'number_line':
        final y = h * 0.52;
        canvas.drawLine(Offset(w * 0.06, y), Offset(w * 0.94, y), Paint()..color = Colors.white70..strokeWidth = 2.2);
        _arrow(canvas, Offset(w * 0.90, y), Offset(w * 0.96, y), AppColors.success);
        _arrow(canvas, Offset(w * 0.10, y), Offset(w * 0.04, y), AppColors.danger);
        for (var v = -4; v <= 4; v++) {
          final x = w * 0.5 + v * (w * 0.095);
          canvas.drawLine(Offset(x, y - 8), Offset(x, y + 8), Paint()..color = v == 0 ? AppColors.warning : Colors.white60..strokeWidth = v == 0 ? 2.6 : 1.5);
          _label(canvas, '$v', Offset(x, y + 22), v < 0 ? AppColors.danger : (v == 0 ? AppColors.warning : AppColors.success), size: 11, bold: true);
        }
        // Moving marker from -2 to +3
        final mx = w * 0.5 + (-2 + 5 * pulse) * (w * 0.095);
        canvas.drawCircle(Offset(mx, y - 20), 6, Paint()..color = AppColors.accent);
        _label(canvas, '← Smaller (Negative)', Offset(w * 0.24, h * 0.20), AppColors.danger, size: 10.5, bold: true);
        _label(canvas, 'Larger (Positive) →', Offset(w * 0.76, h * 0.20), AppColors.success, size: 10.5, bold: true);
        _label(canvas, 'Moving right always increases the value', Offset(w * 0.5, h * 0.87), Colors.white70, size: 10.5);
        break;

      case 'fraction_bar':
        _label(canvas, 'Equivalent Fractions Represent the Same Part', Offset(w * 0.5, h * 0.14), AppColors.accent, size: 11.5, bold: true);
        void drawBar(double y, int parts, int filled, String caption, Color c) {
          final bw = w * 0.66;
          final pw = bw / parts;
          for (var i = 0; i < parts; i++) {
            canvas.drawRect(Rect.fromLTWH(w * 0.08 + i * pw + 1, y, pw - 2, 24),
                Paint()..color = i < filled ? c.withValues(alpha: 0.75) : const Color(0xFF17203B));
            canvas.drawRect(Rect.fromLTWH(w * 0.08 + i * pw + 1, y, pw - 2, 24),
                Paint()..color = Colors.white54..style = PaintingStyle.stroke..strokeWidth = 1.2);
          }
          _label(canvas, caption, Offset(w * 0.85, y + 12), Colors.white, size: 12, bold: true);
        }
        drawBar(h * 0.28, 2, 1, '1/2', AppColors.primary);
        drawBar(h * 0.49, 4, 2, '2/4', AppColors.accent);
        drawBar(h * 0.70, 8, 4, '4/8', AppColors.success);
        _label(canvas, '1/2  =  2/4  =  4/8  =  0.5  =  50%', Offset(w * 0.5, h * 0.91), AppColors.warning, size: 11, bold: true);
        break;

      case 'rect_area_perimeter':
        final rect = Rect.fromLTWH(w * 0.22, h * 0.26, w * 0.56, h * 0.46);
        canvas.drawRect(rect, Paint()..color = AppColors.primary.withValues(alpha: 0.24));
        canvas.drawRect(rect, Paint()..color = AppColors.accent..style = PaintingStyle.stroke..strokeWidth = 3);
        _label(canvas, 'Area = l × b\n(inside surface)', rect.center, Colors.white, size: 12, bold: true);
        _label(canvas, 'Length (l)', Offset(w * 0.50, h * 0.16), AppColors.warning, size: 11.5, bold: true);
        _label(canvas, 'Breadth (b)', Offset(w * 0.87, h * 0.49), AppColors.success, size: 11, bold: true);
        _label(canvas, 'Perimeter = 2(l + b)   [Total outer boundary]', Offset(w * 0.50, h * 0.85), AppColors.accent, size: 11, bold: true);
        break;

      case 'simple_circuit':
        final loop = Rect.fromLTWH(w * 0.18, h * 0.24, w * 0.64, h * 0.52);
        canvas.drawRRect(RRect.fromRectAndRadius(loop, const Radius.circular(14)),
            Paint()..color = AppColors.accent.withValues(alpha: 0.65)..style = PaintingStyle.stroke..strokeWidth = 2.6);
        _box(canvas, Rect.fromLTWH(w * 0.08, h * 0.39, w * 0.20, h * 0.22),
            const Color(0xFF3E290D), AppColors.warning, 'Cell\n+  −', fontSize: 11);
        final bulbCenter = Offset(w * 0.82, h * 0.50);
        canvas.drawCircle(bulbCenter, 22, Paint()..color = AppColors.warning.withValues(alpha: 0.25 + 0.55 * pulse));
        canvas.drawCircle(bulbCenter, 16, Paint()..color = const Color(0xFF282008));
        canvas.drawCircle(bulbCenter, 16, Paint()..color = AppColors.warning..style = PaintingStyle.stroke..strokeWidth = 2);
        _label(canvas, 'Bulb', bulbCenter, Colors.white, size: 10, bold: true);
        // Animated charge dots moving around top wire
        for (var i = 0; i < 4; i++) {
          final f = (t + i / 4) % 1.0;
          canvas.drawCircle(Offset(w * 0.28 + f * w * 0.50, h * 0.24), 4.2, Paint()..color = AppColors.success);
        }
        _box(canvas, Rect.fromLTWH(w * 0.41, h * 0.68, w * 0.18, h * 0.15),
            const Color(0xFF0A3D2F), AppColors.success, 'Switch ON', fontSize: 9.5);
        _label(canvas, 'Closed Loop → Current Flows → Bulb Glows', Offset(w * 0.5, h * 0.12), Colors.white, size: 11, bold: true);
        break;

      case 'ohms_law':
        final loop = Rect.fromLTWH(w * 0.15, h * 0.22, w * 0.44, h * 0.52);
        canvas.drawRRect(RRect.fromRectAndRadius(loop, const Radius.circular(12)),
            Paint()..color = AppColors.accent.withValues(alpha: 0.7)..style = PaintingStyle.stroke..strokeWidth = 2.4);
        _box(canvas, Rect.fromLTWH(w * 0.06, h * 0.37, w * 0.17, h * 0.22),
            const Color(0xFF3E290D), AppColors.warning, 'V\nSource', fontSize: 10);
        _box(canvas, Rect.fromLTWH(w * 0.50, h * 0.37, w * 0.17, h * 0.22),
            const Color(0xFF42192A), AppColors.danger, 'R\n(Ω)', fontSize: 10.5);
        for (var i = 0; i < 3; i++) {
          final f = (t + i / 3) % 1.0;
          canvas.drawCircle(Offset(w * 0.23 + f * w * 0.32, h * 0.22), 4, Paint()..color = AppColors.success);
        }
        _label(canvas, 'I (Amps) →', Offset(w * 0.37, h * 0.12), AppColors.success, size: 10.5, bold: true);
        // Ohm's law triangle on the right
        final top = Offset(w * 0.83, h * 0.22);
        final bl = Offset(w * 0.70, h * 0.70);
        final br = Offset(w * 0.96, h * 0.70);
        final tri = Path()..moveTo(top.dx, top.dy)..lineTo(bl.dx, bl.dy)..lineTo(br.dx, br.dy)..close();
        canvas.drawPath(tri, Paint()..color = AppColors.primary.withValues(alpha: 0.28));
        canvas.drawPath(tri, Paint()..color = AppColors.primaryBright..style = PaintingStyle.stroke..strokeWidth = 2);
        canvas.drawLine(Offset(w * 0.765, h * 0.46), Offset(w * 0.895, h * 0.46), Paint()..color = Colors.white70..strokeWidth = 1.6);
        canvas.drawLine(Offset(w * 0.83, h * 0.46), Offset(w * 0.83, h * 0.70), Paint()..color = Colors.white70..strokeWidth = 1.6);
        _label(canvas, 'V', Offset(w * 0.83, h * 0.37), AppColors.warning, size: 14, bold: true);
        _label(canvas, 'I', Offset(w * 0.785, h * 0.58), AppColors.success, size: 13, bold: true);
        _label(canvas, 'R', Offset(w * 0.875, h * 0.58), AppColors.danger, size: 13, bold: true);
        _label(canvas, 'V = I × R    |    I = V / R    |    R = V / I', Offset(w * 0.50, h * 0.87), Colors.white, size: 11, bold: true);
        break;

      case 'light_shadow':
        // Torch emitting straight rays blocked by opaque object
        canvas.drawCircle(Offset(w * 0.14, h * 0.48), 14, Paint()..color = AppColors.warning);
        _label(canvas, 'Light\nSource', Offset(w * 0.14, h * 0.72), AppColors.warning, size: 10, bold: true);
        // Opaque block
        _box(canvas, Rect.fromLTWH(w * 0.44, h * 0.34, w * 0.08, h * 0.28),
            const Color(0xFF334155), Colors.white70, '', fontSize: 10);
        _label(canvas, 'Opaque\nObject', Offset(w * 0.48, h * 0.72), Colors.white70, size: 10);
        // Screen
        canvas.drawRect(Rect.fromLTWH(w * 0.82, h * 0.14, 10, h * 0.70), Paint()..color = const Color(0xFF475569));
        // Shadow zone
        canvas.drawRect(Rect.fromLTWH(w * 0.82, h * 0.22, 10, h * 0.52), Paint()..color = const Color(0xFF020617));
        _label(canvas, 'Shadow', Offset(w * 0.91, h * 0.48), Colors.white60, size: 9.5, bold: true);
        // Straight rays
        final rayPaint = Paint()..color = AppColors.warning.withValues(alpha: 0.75)..strokeWidth = 1.8;
        canvas.drawLine(Offset(w * 0.16, h * 0.48), Offset(w * 0.82, h * 0.22), rayPaint);
        canvas.drawLine(Offset(w * 0.16, h * 0.48), Offset(w * 0.82, h * 0.74), rayPaint);
        // Animated ray photons
        canvas.drawCircle(Offset(w * 0.16 + t * w * 0.28, h * 0.48), 3.5, Paint()..color = Colors.white);
        _label(canvas, 'Light travels in straight lines → Shadow forms behind opaque object', Offset(w * 0.48, h * 0.11), Colors.white, size: 10.5, bold: true);
        break;

      case 'mirror_concave':
        final axisY = h * 0.52;
        canvas.drawLine(Offset(w * 0.08, axisY), Offset(w * 0.88, axisY), Paint()..color = Colors.white38..strokeWidth = 1.3);
        // Concave mirror arc
        final arcRect = Rect.fromCenter(center: Offset(w * 0.50, axisY), width: w * 0.68, height: h * 1.15);
        canvas.drawArc(arcRect, -0.58, 1.16, false, Paint()..color = AppColors.accent..style = PaintingStyle.stroke..strokeWidth = 3.5);
        final pPt = Offset(w * 0.84, axisY);
        final fPt = Offset(w * 0.60, axisY);
        final cPt = Offset(w * 0.36, axisY);
        for (final pt in [(cPt, 'C'), (fPt, 'F'), (pPt, 'P')]) {
          canvas.drawCircle(pt.$1, 3.5, Paint()..color = Colors.white);
          _label(canvas, pt.$2, Offset(pt.$1.dx, axisY + 14), Colors.white, size: 10.5, bold: true);
        }
        // Parallel incoming ray hitting mirror then reflecting through Focus F
        final hitY = h * 0.30;
        _arrow(canvas, Offset(w * 0.12, hitY), Offset(w * 0.80, hitY), AppColors.warning, stroke: 2.2);
        _arrow(canvas, Offset(w * 0.80, hitY), Offset(w * 0.34, h * 0.78), AppColors.success, stroke: 2.2);
        _label(canvas, 'Parallel Ray', Offset(w * 0.34, h * 0.22), AppColors.warning, size: 10, bold: true);
        _label(canvas, 'Reflects through Focus (F)', Offset(w * 0.58, h * 0.86), AppColors.success, size: 10.5, bold: true);
        _label(canvas, 'Concave Mirror: 1/f = 1/v + 1/u', Offset(w * 0.45, h * 0.11), Colors.white, size: 11, bold: true);
        break;

      case 'lens_convex':
        final axisY = h * 0.52;
        canvas.drawLine(Offset(w * 0.06, axisY), Offset(w * 0.94, axisY), Paint()..color = Colors.white38..strokeWidth = 1.3);
        // Convex lens shape
        canvas.drawOval(Rect.fromCenter(center: Offset(w * 0.50, axisY), width: 26, height: h * 0.66),
            Paint()..color = AppColors.accent.withValues(alpha: 0.28));
        canvas.drawOval(Rect.fromCenter(center: Offset(w * 0.50, axisY), width: 26, height: h * 0.66),
            Paint()..color = AppColors.accent..style = PaintingStyle.stroke..strokeWidth = 2.2);
        final fRight = Offset(w * 0.78, axisY);
        canvas.drawCircle(fRight, 4, Paint()..color = AppColors.warning);
        _label(canvas, 'F₂', Offset(fRight.dx, axisY + 15), AppColors.warning, size: 10.5, bold: true);
        _label(canvas, 'O', Offset(w * 0.50, axisY + 15), Colors.white, size: 10, bold: true);
        // Converging rays
        _arrow(canvas, Offset(w * 0.10, h * 0.30), Offset(w * 0.50, h * 0.30), AppColors.warning, stroke: 2);
        _arrow(canvas, Offset(w * 0.50, h * 0.30), Offset(w * 0.90, h * 0.62), AppColors.success, stroke: 2);
        _arrow(canvas, Offset(w * 0.10, h * 0.74), Offset(w * 0.50, h * 0.74), AppColors.warning, stroke: 2);
        _arrow(canvas, Offset(w * 0.50, h * 0.74), Offset(w * 0.90, h * 0.42), AppColors.success, stroke: 2);
        _label(canvas, 'Convex Lens Converges Parallel Rays at F₂  |  1/f = 1/v − 1/u', Offset(w * 0.50, h * 0.11), Colors.white, size: 10.5, bold: true);
        break;

      case 'magnet_poles':
        // Magnetic field curves from N to S
        for (final dy in [0.24, 0.40]) {
          final topCurve = Path()
            ..moveTo(w * 0.32, h * 0.46)
            ..quadraticBezierTo(w * 0.50, h * (0.46 - dy * 1.6), w * 0.68, h * 0.46);
          final botCurve = Path()
            ..moveTo(w * 0.32, h * 0.58)
            ..quadraticBezierTo(w * 0.50, h * (0.58 + dy * 1.6), w * 0.68, h * 0.58);
          canvas.drawPath(topCurve, Paint()..color = AppColors.accent.withValues(alpha: 0.65)..style = PaintingStyle.stroke..strokeWidth = 1.8);
          canvas.drawPath(botCurve, Paint()..color = AppColors.accent.withValues(alpha: 0.65)..style = PaintingStyle.stroke..strokeWidth = 1.8);
        }
        _box(canvas, Rect.fromLTWH(w * 0.26, h * 0.42, w * 0.24, h * 0.20), const Color(0xFF7F1D1D), AppColors.danger, 'N', fontSize: 16, radius: 4);
        _box(canvas, Rect.fromLTWH(w * 0.50, h * 0.42, w * 0.24, h * 0.20), const Color(0xFF1E3A8A), AppColors.info, 'S', fontSize: 16, radius: 4);
        _label(canvas, 'Field Lines: N → S Outside  |  Like Poles Repel, Unlike Attract', Offset(w * 0.50, h * 0.12), Colors.white, size: 10.5, bold: true);
        break;

      case 'optical_fiber':
        // Core + Cladding TIR bouncing laser beam
        canvas.drawRect(Rect.fromLTWH(w * 0.08, h * 0.24, w * 0.84, h * 0.52), Paint()..color = const Color(0xFF1E293B));
        canvas.drawRect(Rect.fromLTWH(w * 0.08, h * 0.34, w * 0.84, h * 0.32), Paint()..color = const Color(0xFF0C4A6E));
        final ray = Path()
          ..moveTo(w * 0.08, h * 0.50)
          ..lineTo(w * 0.28, h * 0.34)
          ..lineTo(w * 0.48, h * 0.66)
          ..lineTo(w * 0.68, h * 0.34)
          ..lineTo(w * 0.90, h * 0.64);
        canvas.drawPath(ray, Paint()..color = AppColors.warning..style = PaintingStyle.stroke..strokeWidth = 2.6);
        _label(canvas, 'Cladding (n₂ < n₁)', Offset(w * 0.50, h * 0.18), Colors.white70, size: 10, bold: true);
        _label(canvas, 'Core (n₁) — Total Internal Reflection', Offset(w * 0.50, h * 0.50), Colors.white, size: 10, bold: true);
        _label(canvas, 'Numerical Aperture: NA = √(n₁² − n₂²)', Offset(w * 0.50, h * 0.86), AppColors.accent, size: 11, bold: true);
        break;

      case 'newtons_third_law':
        final shift = 6 * math.sin(t * 2 * math.pi);
        _box(canvas, Rect.fromLTWH(w * 0.12 - shift * 0.5, h * 0.34, w * 0.24, h * 0.32),
            const Color(0xFF3B2E7A), AppColors.primaryBright, 'Object A\n(Hand/Foot)', fontSize: 10.5);
        _box(canvas, Rect.fromLTWH(w * 0.64 + shift * 0.5, h * 0.34, w * 0.24, h * 0.32),
            const Color(0xFF103854), AppColors.accent, 'Object B\n(Wall/Ball)', fontSize: 10.5);
        _arrow(canvas, Offset(w * 0.37, h * 0.43), Offset(w * 0.62, h * 0.43), AppColors.warning, stroke: 3);
        _label(canvas, 'Action: F(A→B)', Offset(w * 0.50, h * 0.28), AppColors.warning, size: 10.5, bold: true);
        _arrow(canvas, Offset(w * 0.63, h * 0.57), Offset(w * 0.38, h * 0.57), AppColors.success, stroke: 3);
        _label(canvas, 'Reaction: −F(B→A)', Offset(w * 0.50, h * 0.72), AppColors.success, size: 10.5, bold: true);
        _label(canvas, 'Equal & opposite forces on DIFFERENT bodies → Never cancel', Offset(w * 0.50, h * 0.89), Colors.white70, size: 10);
        break;

      case 'pressure_force':
        _box(canvas, Rect.fromLTWH(w * 0.14, h * 0.54, w * 0.26, h * 0.18), const Color(0xFF1E3A5F), AppColors.accent, 'Large Area A', fontSize: 10);
        _arrow(canvas, Offset(w * 0.27, h * 0.22), Offset(w * 0.27, h * 0.52), AppColors.warning, stroke: 3);
        _label(canvas, 'LOW Pressure', Offset(w * 0.27, h * 0.82), AppColors.success, size: 11, bold: true);

        _box(canvas, Rect.fromLTWH(w * 0.68, h * 0.54, w * 0.08, h * 0.18), const Color(0xFF42192A), AppColors.danger, '', fontSize: 10);
        _arrow(canvas, Offset(w * 0.72, h * 0.22), Offset(w * 0.72, h * 0.52), AppColors.warning, stroke: 3);
        _label(canvas, 'HIGH Pressure', Offset(w * 0.72, h * 0.82), AppColors.danger, size: 11, bold: true);
        _label(canvas, 'Same Force F  →  Smaller Area = Greater Pressure  (P = F / A)', Offset(w * 0.50, h * 0.12), Colors.white, size: 10.5, bold: true);
        break;

      case 'atom_bohr':
        final c = Offset(w * 0.50, h * 0.49);
        final radii = [h * 0.18, h * 0.30, h * 0.40];
        for (final r in radii) {
          canvas.drawCircle(c, r, Paint()..color = AppColors.accent.withValues(alpha: 0.38)..style = PaintingStyle.stroke..strokeWidth = 1.4);
        }
        canvas.drawCircle(c, 16, Paint()..color = AppColors.danger);
        _label(canvas, 'p⁺ n⁰', c, Colors.white, size: 9.5, bold: true);
        // Smoothly orbiting electrons!
        for (var i = 0; i < 2; i++) {
          final a = t * 2 * math.pi + i * math.pi;
          canvas.drawCircle(Offset(c.dx + radii[0] * math.cos(a), c.dy + radii[0] * math.sin(a)), 4.5, Paint()..color = AppColors.success);
        }
        for (var i = 0; i < 6; i++) {
          final a = -t * 1.4 * math.pi + i * (2 * math.pi / 6);
          canvas.drawCircle(Offset(c.dx + radii[1] * math.cos(a), c.dy + radii[1] * math.sin(a)), 4.5, Paint()..color = AppColors.warning);
        }
        _label(canvas, 'Nucleus', Offset(w * 0.17, h * 0.24), AppColors.danger, size: 11, bold: true);
        _label(canvas, 'Electrons (e⁻)', Offset(w * 0.84, h * 0.24), AppColors.success, size: 10.5, bold: true);
        _label(canvas, 'Shell Capacity = 2n²  →  K(2), L(8), M(18)', Offset(w * 0.50, h * 0.93), Colors.white70, size: 10);
        break;

      case 'pn_junction':
        _box(canvas, Rect.fromLTWH(w * 0.10, h * 0.30, w * 0.32, h * 0.38), const Color(0xFF42192A), AppColors.danger, 'P-Type\n(Holes +)', fontSize: 11);
        _box(canvas, Rect.fromLTWH(w * 0.42, h * 0.30, w * 0.16, h * 0.38), const Color(0xFF1E293B), Colors.white54, 'Depletion\nZone', fontSize: 9);
        _box(canvas, Rect.fromLTWH(w * 0.58, h * 0.30, w * 0.32, h * 0.38), const Color(0xFF0C3B5E), AppColors.accent, 'N-Type\n(Electrons −)', fontSize: 11);
        _label(canvas, 'Forward Bias: Conducts (≈0.7V Si)  |  Reverse Bias: Blocks', Offset(w * 0.50, h * 0.15), Colors.white, size: 10.5, bold: true);
        _label(canvas, 'One-way current valve (rectifiers, LEDs, solar cells)', Offset(w * 0.50, h * 0.82), Colors.white70, size: 10.5);
        break;

      case 'ph_scale':
        final bar = Rect.fromLTWH(w * 0.08, h * 0.36, w * 0.84, h * 0.19);
        const grad = LinearGradient(colors: [
          Color(0xFFEF4444),
          Color(0xFFF59E0B),
          Color(0xFFFACC15),
          Color(0xFF22C55E),
          Color(0xFF06B6D4),
          Color(0xFF3B82F6),
          Color(0xFF7C3AED),
        ]);
        canvas.drawRRect(RRect.fromRectAndRadius(bar, const Radius.circular(10)), Paint()..shader = grad.createShader(bar));
        _label(canvas, '0  Strong Acid', Offset(w * 0.18, h * 0.22), const Color(0xFFEF4444), size: 10.5, bold: true);
        _label(canvas, '7 Neutral', Offset(w * 0.50, h * 0.22), AppColors.success, size: 11, bold: true);
        _label(canvas, '14  Strong Base', Offset(w * 0.81, h * 0.22), const Color(0xFF9B82FF), size: 10.5, bold: true);
        _label(canvas, 'Lemon ~2', Offset(w * 0.18, h * 0.68), Colors.white70, size: 10);
        _label(canvas, 'Pure Water 7', Offset(w * 0.50, h * 0.68), Colors.white, size: 10, bold: true);
        _label(canvas, 'Soap ~10', Offset(w * 0.74, h * 0.68), Colors.white70, size: 10);
        _label(canvas, 'pH = −log₁₀[H⁺]   (Lower pH = More Acidic)', Offset(w * 0.50, h * 0.87), AppColors.accent, size: 10.5, bold: true);
        break;

      case 'photosynthesis':
        _box(canvas, Rect.fromLTWH(w * 0.04, h * 0.18, w * 0.24, h * 0.26), const Color(0xFF172554), AppColors.accent, 'CO₂ + H₂O\n(Air & Roots)', fontSize: 10);
        _box(canvas, Rect.fromLTWH(w * 0.04, h * 0.54, w * 0.24, h * 0.24), const Color(0xFF422006), AppColors.warning, 'Sunlight\n(Energy)', fontSize: 10);
        _box(canvas, Rect.fromLTWH(w * 0.37, h * 0.28, w * 0.26, h * 0.42), const Color(0xFF064E3B), AppColors.success, 'Chloroplast\n(Chlorophyll)', fontSize: 10.5);
        _box(canvas, Rect.fromLTWH(w * 0.72, h * 0.28, w * 0.24, h * 0.42), const Color(0xFF3B1D60), AppColors.primaryBright, 'Glucose +\nO₂ Out', fontSize: 10.5);
        _arrow(canvas, Offset(w * 0.28, h * 0.31), Offset(w * 0.37, h * 0.42), AppColors.accent);
        _arrow(canvas, Offset(w * 0.28, h * 0.66), Offset(w * 0.37, h * 0.55), AppColors.warning);
        _arrow(canvas, Offset(w * 0.63, h * 0.49), Offset(w * 0.72, h * 0.49), AppColors.success);
        _label(canvas, '6CO₂ + 6H₂O → C₆H₁₂O₆ + 6O₂', Offset(w * 0.50, h * 0.88), AppColors.success, size: 11, bold: true);
        break;

      case 'cell_structure':
        final outer = Rect.fromLTWH(w * 0.14, h * 0.16, w * 0.72, h * 0.68);
        canvas.drawRRect(RRect.fromRectAndRadius(outer, const Radius.circular(36)), Paint()..color = const Color(0xFF0D2B24));
        canvas.drawRRect(RRect.fromRectAndRadius(outer, const Radius.circular(36)), Paint()..color = AppColors.success..style = PaintingStyle.stroke..strokeWidth = 3);
        canvas.drawCircle(Offset(w * 0.40, h * 0.50), 26, Paint()..color = AppColors.primary.withValues(alpha: 0.78));
        _label(canvas, 'Nucleus\n(DNA)', Offset(w * 0.40, h * 0.50), Colors.white, size: 9.5, bold: true);
        canvas.drawOval(Rect.fromCenter(center: Offset(w * 0.69, h * 0.36), width: 44, height: 22), Paint()..color = AppColors.warning);
        _label(canvas, 'Mitochondria\n(ATP)', Offset(w * 0.69, h * 0.53), AppColors.warning, size: 9, bold: true);
        canvas.drawOval(Rect.fromCenter(center: Offset(w * 0.67, h * 0.70), width: 36, height: 18), Paint()..color = AppColors.accent.withValues(alpha: 0.72));
        _label(canvas, 'Vacuole', Offset(w * 0.67, h * 0.70), Colors.white, size: 8.5, bold: true);
        _label(canvas, 'Cell Membrane  •  Cytoplasm Inside', Offset(w * 0.50, h * 0.08), AppColors.success, size: 10.5, bold: true);
        break;

      case 'heart_circulation':
        _box(canvas, Rect.fromLTWH(w * 0.32, h * 0.32, w * 0.36, h * 0.36), const Color(0xFF501829), AppColors.danger, '4-Chamber\nHuman Heart', fontSize: 11);
        _box(canvas, Rect.fromLTWH(w * 0.04, h * 0.36, w * 0.20, h * 0.28), const Color(0xFF103A4F), AppColors.accent, 'Lungs\n(+O₂)', fontSize: 10.5);
        _box(canvas, Rect.fromLTWH(w * 0.76, h * 0.36, w * 0.20, h * 0.28), const Color(0xFF1A3A2A), AppColors.success, 'Body\nTissues', fontSize: 10.5);
        _arrow(canvas, Offset(w * 0.24, h * 0.44), Offset(w * 0.32, h * 0.44), AppColors.danger);
        _arrow(canvas, Offset(w * 0.32, h * 0.56), Offset(w * 0.24, h * 0.56), AppColors.info);
        _arrow(canvas, Offset(w * 0.68, h * 0.44), Offset(w * 0.76, h * 0.44), AppColors.danger);
        _arrow(canvas, Offset(w * 0.76, h * 0.56), Offset(w * 0.68, h * 0.56), AppColors.info);
        _label(canvas, 'Double Circulation: Oxygenated (Red) & Deoxygenated (Blue)', Offset(w * 0.50, h * 0.14), Colors.white, size: 10.5, bold: true);
        break;

      case 'wave':
        canvas.drawLine(Offset(w * 0.06, h * 0.52), Offset(w * 0.94, h * 0.52), Paint()..color = Colors.white30..strokeWidth = 1.4);
        final wp = Path();
        for (var x = 0; x <= 100; x++) {
          final px = w * 0.06 + (x / 100) * w * 0.88;
          final py = h * 0.52 - math.sin((x / 100) * 4 * math.pi - t * 2 * math.pi) * h * 0.25;
          if (x == 0) {
            wp.moveTo(px, py);
          } else {
            wp.lineTo(px, py);
          }
        }
        canvas.drawPath(wp, Paint()..color = AppColors.accent..style = PaintingStyle.stroke..strokeWidth = 3);
        _label(canvas, 'Crest', Offset(w * 0.19, h * 0.16), AppColors.success, size: 10.5, bold: true);
        _label(canvas, 'Trough', Offset(w * 0.40, h * 0.85), AppColors.danger, size: 10.5, bold: true);
        _label(canvas, 'Speed  v = f × λ   |   Period T = 1 / f', Offset(w * 0.64, h * 0.16), AppColors.warning, size: 10.5, bold: true);
        break;

      case 'pythagoras':
      case 'trig_triangle':
        final a = Offset(w * 0.25, h * 0.76);
        final b = Offset(w * 0.72, h * 0.76);
        final c = Offset(w * 0.72, h * 0.20);
        final tri = Path()..moveTo(a.dx, a.dy)..lineTo(b.dx, b.dy)..lineTo(c.dx, c.dy)..close();
        canvas.drawPath(tri, Paint()..color = AppColors.primary.withValues(alpha: 0.22));
        canvas.drawPath(tri, Paint()..color = AppColors.accent..style = PaintingStyle.stroke..strokeWidth = 2.6);
        canvas.drawRect(Rect.fromLTWH(b.dx - 14, b.dy - 14, 14, 14), Paint()..color = AppColors.warning..style = PaintingStyle.stroke..strokeWidth = 1.8);
        _label(canvas, keyName == 'trig_triangle' ? 'Adjacent (b)' : 'Base (b)', Offset((a.dx + b.dx) / 2, h * 0.86), Colors.white, size: 11, bold: true);
        _label(canvas, keyName == 'trig_triangle' ? 'Opposite (a)' : 'Height (a)', Offset(w * 0.85, h * 0.48), AppColors.success, size: 10.5, bold: true);
        _label(canvas, 'Hypotenuse (c)', Offset(w * 0.35, h * 0.42), AppColors.warning, size: 11, bold: true);
        _label(canvas, keyName == 'trig_triangle' ? 'sin θ = a/c  ·  cos θ = b/c  ·  tan θ = a/b' : 'a² + b² = c²',
            Offset(w * 0.42, h * 0.12), AppColors.primaryBright, size: 11.5, bold: true);
        break;

      case 'parabola':
        canvas.drawLine(Offset(w * 0.10, h * 0.70), Offset(w * 0.90, h * 0.70), Paint()..color = Colors.white38..strokeWidth = 1.5);
        canvas.drawLine(Offset(w * 0.50, h * 0.10), Offset(w * 0.50, h * 0.88), Paint()..color = Colors.white38..strokeWidth = 1.5);
        final path = Path();
        for (var i = -50; i <= 50; i++) {
          final xNorm = i / 50.0;
          final px = w * 0.50 + xNorm * w * 0.30;
          final py = h * 0.82 - (xNorm * xNorm) * h * 0.66;
          if (i == -50) {
            path.moveTo(px, py);
          } else {
            path.lineTo(px, py);
          }
        }
        canvas.drawPath(path, Paint()..color = AppColors.accent..style = PaintingStyle.stroke..strokeWidth = 3);
        canvas.drawCircle(Offset(w * 0.50, h * 0.82), 5, Paint()..color = AppColors.warning);
        canvas.drawCircle(Offset(w * 0.37, h * 0.70), 5, Paint()..color = AppColors.success);
        canvas.drawCircle(Offset(w * 0.63, h * 0.70), 5, Paint()..color = AppColors.success);
        _label(canvas, 'y = ax² + bx + c', Offset(w * 0.76, h * 0.18), AppColors.accent, size: 11.5, bold: true);
        _label(canvas, 'Roots (α, β)', Offset(w * 0.22, h * 0.62), AppColors.success, size: 10.5, bold: true);
        _label(canvas, 'Vertex (−b/2a)', Offset(w * 0.50, h * 0.92), AppColors.warning, size: 10, bold: true);
        break;

      case 'sets_venn':
        canvas.drawCircle(Offset(w * 0.41, h * 0.50), 52, Paint()..color = AppColors.primary.withValues(alpha: 0.36));
        canvas.drawCircle(Offset(w * 0.59, h * 0.50), 52, Paint()..color = AppColors.accent.withValues(alpha: 0.36));
        canvas.drawCircle(Offset(w * 0.41, h * 0.50), 52, Paint()..color = AppColors.primaryBright..style = PaintingStyle.stroke..strokeWidth = 2);
        canvas.drawCircle(Offset(w * 0.59, h * 0.50), 52, Paint()..color = AppColors.accent..style = PaintingStyle.stroke..strokeWidth = 2);
        _label(canvas, 'A − B', Offset(w * 0.31, h * 0.50), Colors.white, size: 11, bold: true);
        _label(canvas, 'A ∩ B', Offset(w * 0.50, h * 0.50), AppColors.warning, size: 11, bold: true);
        _label(canvas, 'B − A', Offset(w * 0.69, h * 0.50), Colors.white, size: 11, bold: true);
        _label(canvas, 'n(A ∪ B) = n(A) + n(B) − n(A ∩ B)', Offset(w * 0.50, h * 0.89), Colors.white, size: 11, bold: true);
        break;

      case 'circle_tangent':
        final c = Offset(w * 0.42, h * 0.50);
        const r = 48.0;
        canvas.drawCircle(c, r, Paint()..color = AppColors.primary.withValues(alpha: 0.16));
        canvas.drawCircle(c, r, Paint()..color = AppColors.accent..style = PaintingStyle.stroke..strokeWidth = 2.4);
        final p = Offset(c.dx + r, c.dy);
        canvas.drawLine(c, p, Paint()..color = AppColors.warning..strokeWidth = 2.2);
        canvas.drawLine(Offset(p.dx, h * 0.14), Offset(p.dx, h * 0.86), Paint()..color = AppColors.success..strokeWidth = 2.6);
        canvas.drawRect(Rect.fromLTWH(p.dx - 10, p.dy - 10, 10, 10), Paint()..color = Colors.white70..style = PaintingStyle.stroke..strokeWidth = 1.4);
        _label(canvas, 'O', Offset(c.dx - 10, c.dy), Colors.white, size: 11, bold: true);
        _label(canvas, 'Radius ⊥ Tangent (90°)', Offset(w * 0.78, h * 0.50), AppColors.success, size: 10.5, bold: true);
        break;

      case 'cartesian_plane':
        canvas.drawLine(Offset(w * 0.12, h * 0.50), Offset(w * 0.88, h * 0.50), Paint()..color = Colors.white54..strokeWidth = 1.5);
        canvas.drawLine(Offset(w * 0.50, h * 0.10), Offset(w * 0.50, h * 0.90), Paint()..color = Colors.white54..strokeWidth = 1.5);
        final p1 = Offset(w * 0.36, h * 0.68);
        final p2 = Offset(w * 0.70, h * 0.28);
        canvas.drawLine(p1, p2, Paint()..color = AppColors.warning..strokeWidth = 2.6);
        canvas.drawCircle(p1, 5, Paint()..color = AppColors.accent);
        canvas.drawCircle(p2, 5, Paint()..color = AppColors.success);
        _label(canvas, '(x₁, y₁)', Offset(p1.dx, p1.dy + 16), AppColors.accent, size: 10, bold: true);
        _label(canvas, '(x₂, y₂)', Offset(p2.dx, p2.dy - 14), AppColors.success, size: 10, bold: true);
        _label(canvas, 'd = √((x₂−x₁)² + (y₂−y₁)²)', Offset(w * 0.50, h * 0.92), Colors.white, size: 10.5, bold: true);
        break;

      case 'probability_dice':
        final labels = ['1', '2', '3', '4', '5', '6'];
        final bw = (w * 0.78) / 6;
        for (var i = 0; i < 6; i++) {
          final x = w * 0.11 + i * bw;
          _box(canvas, Rect.fromLTWH(x + 3, h * 0.34, bw - 6, h * 0.28),
              i % 2 == 1 ? AppColors.success.withValues(alpha: 0.3) : const Color(0xFF17203B),
              i % 2 == 1 ? AppColors.success : AppColors.darkBorder, labels[i], fontSize: 13);
        }
        _label(canvas, 'Fair Die Outcomes (Sample Space S = {1,2,3,4,5,6})', Offset(w * 0.50, h * 0.18), Colors.white, size: 10.5, bold: true);
        _label(canvas, 'P(Even) = 3/6 = 1/2   |   0 ≤ P(E) ≤ 1', Offset(w * 0.50, h * 0.80), AppColors.success, size: 11, bold: true);
        break;

      case 'matrix_grid':
        _label(canvas, 'Matrix A (3 × 3)  —  Row i, Column j', Offset(w * 0.50, h * 0.15), AppColors.accent, size: 11, bold: true);
        final vals = [
          ['a₁₁', 'a₁₂', 'a₁₃'],
          ['a₂₁', 'a₂₂', 'a₂₃'],
          ['a₃₁', 'a₃₂', 'a₃₃'],
        ];
        final cw = w * 0.16;
        final ch = h * 0.19;
        final sx = w * 0.50 - 1.5 * cw;
        for (var r = 0; r < 3; r++) {
          for (var c = 0; c < 3; c++) {
            final hi = r == c;
            _box(canvas, Rect.fromLTWH(sx + c * cw + 2, h * 0.26 + r * ch + 2, cw - 4, ch - 4),
                hi ? AppColors.primary.withValues(alpha: 0.45) : const Color(0xFF151C36),
                hi ? AppColors.accent : AppColors.darkBorder, vals[r][c], fontSize: 11);
          }
        }
        _label(canvas, 'Trace = a₁₁ + a₂₂ + a₃₃ = Σλᵢ (Diagonal highlighted)', Offset(w * 0.50, h * 0.90), Colors.white70, size: 10);
        break;

      case 'osi_layers':
        final layers = ['7. Application (HTTP/DNS)', '6. Presentation', '5. Session', '4. Transport (TCP/UDP)', '3. Network (IP)', '2. Data Link (MAC)', '1. Physical (Bits)'];
        final active = (t * layers.length).floor() % layers.length;
        final lh = (h * 0.82) / layers.length;
        for (var i = 0; i < layers.length; i++) {
          final isHi = i == active;
          _box(canvas, Rect.fromLTWH(w * 0.14, h * 0.08 + i * lh + 1, w * 0.72, lh - 3),
              isHi ? AppColors.primary.withValues(alpha: 0.6) : const Color(0xFF161E36),
              isHi ? AppColors.accent : AppColors.darkBorder, layers[i], fontSize: 9.5, radius: 5);
        }
        break;

      case 'compiler_phases':
        final phases = ['Lexer', 'Parser', 'Semantic', 'IR', 'Optimize', 'CodeGen'];
        final bw = (w * 0.90) / phases.length;
        final active = (t * phases.length).floor() % phases.length;
        for (var i = 0; i < phases.length; i++) {
          final x = w * 0.05 + i * bw;
          _box(canvas, Rect.fromLTWH(x + 2, h * 0.36, bw - 10, h * 0.28),
              i == active ? AppColors.success.withValues(alpha: 0.48) : const Color(0xFF17203B),
              i == active ? AppColors.success : AppColors.accent, phases[i], fontSize: 9.2);
          if (i < phases.length - 1) {
            _arrow(canvas, Offset(x + bw - 8, h * 0.50), Offset(x + bw + 2, h * 0.50), Colors.white70, stroke: 1.8);
          }
        }
        _label(canvas, 'Source Code  →  6 Compiler Phases  →  Machine Code', Offset(w * 0.50, h * 0.18), AppColors.accent, size: 11, bold: true);
        _label(canvas, 'Tokens → AST → Type-Checked → TAC → Optimized → Assembly', Offset(w * 0.50, h * 0.80), Colors.white70, size: 9.5);
        break;

      case 'cpu_scheduling':
        final segs = [('P1', 0.26, AppColors.primary), ('P2', 0.18, AppColors.accent), ('P3', 0.24, AppColors.success), ('P1', 0.16, AppColors.warning)];
        var x = w * 0.08;
        for (final seg in segs) {
          final sw = w * seg.$2;
          _box(canvas, Rect.fromLTWH(x, h * 0.36, sw - 2, h * 0.26), seg.$3.withValues(alpha: 0.45), seg.$3, seg.$1, fontSize: 11);
          x += sw;
        }
        _label(canvas, 'CPU Scheduling Gantt Chart (Round Robin)', Offset(w * 0.50, h * 0.18), Colors.white, size: 11, bold: true);
        _label(canvas, '0      4      7     11     13  ms (Time Quantum q)', Offset(w * 0.50, h * 0.72), Colors.white70, size: 10);
        _label(canvas, 'Turnaround = Completion − Arrival  |  Wait = TAT − Burst', Offset(w * 0.50, h * 0.88), AppColors.accent, size: 9.8, bold: true);
        break;

      case 'flip_flop_clock':
        _box(canvas, Rect.fromLTWH(w * 0.36, h * 0.22, w * 0.28, h * 0.52), const Color(0xFF1A2542), AppColors.accent, 'D Flip-Flop\nCLK Edge', fontSize: 11);
        _label(canvas, 'D →', Offset(w * 0.26, h * 0.36), AppColors.warning, size: 12, bold: true);
        _label(canvas, 'CLK →', Offset(w * 0.24, h * 0.60), AppColors.success, size: 11, bold: true);
        _label(canvas, '→ Q', Offset(w * 0.74, h * 0.36), AppColors.accent, size: 12, bold: true);
        _label(canvas, "→ Q'", Offset(w * 0.74, h * 0.60), Colors.white70, size: 11.5, bold: true);
        _label(canvas, 'On rising clock edge: Q(next) = D  (stores 1 bit)', Offset(w * 0.50, h * 0.88), Colors.white70, size: 10.5);
        break;

      case 'array_memory':
        final labels = ['A[0]', 'A[1]', 'A[2]', 'A[3]', 'A[4]'];
        final vals = ['12', '24', '36', '48', '60'];
        final active = (t * labels.length).floor() % labels.length;
        final bw = (w * 0.82) / vals.length;
        for (var i = 0; i < vals.length; i++) {
          final x = w * 0.09 + i * bw;
          final hi = i == active;
          _box(canvas, Rect.fromLTWH(x + 2, h * 0.34, bw - 4, h * 0.30),
              hi ? AppColors.primary.withValues(alpha: 0.5) : const Color(0xFF171E38),
              hi ? AppColors.accent : AppColors.darkBorder, vals[i], fontSize: 12.5);
          _label(canvas, labels[i], Offset(x + bw / 2, h * 0.74), hi ? AppColors.accent : Colors.white60, size: 10);
        }
        _label(canvas, 'Contiguous Memory — Instant O(1) Access by Index', Offset(w * 0.50, h * 0.16), Colors.white, size: 11, bold: true);
        _label(canvas, 'Address(i) = Base + i × element_size', Offset(w * 0.50, h * 0.90), AppColors.success, size: 10.5, bold: true);
        break;

      case 'two_sum_hashmap':
        _box(canvas, Rect.fromLTWH(w * 0.08, h * 0.28, w * 0.38, h * 0.36), const Color(0xFF1A2240), AppColors.accent, 'nums = [2, 7, 11, 15]\ntarget = 9', fontSize: 10.5);
        _arrow(canvas, Offset(w * 0.46, h * 0.46), Offset(w * 0.54, h * 0.46), AppColors.warning);
        _box(canvas, Rect.fromLTWH(w * 0.54, h * 0.28, w * 0.38, h * 0.36), const Color(0xFF0A3D2F), AppColors.success, 'seen = { 2: 0 }\nneed 9−7 = 2 ✓', fontSize: 10.5);
        _label(canvas, 'Two Sum Hash Map → Returns [0, 1] in O(n) Time', Offset(w * 0.50, h * 0.82), AppColors.success, size: 11, bold: true);
        break;

      case 'linked_list':
        final vals = ['10', '20', '30'];
        final active = (t * 3).floor() % 3;
        final step = w * 0.28;
        for (var i = 0; i < vals.length; i++) {
          final x = w * 0.08 + i * step;
          _box(canvas, Rect.fromLTWH(x, h * 0.36, w * 0.17, h * 0.28),
              i == active ? AppColors.primary.withValues(alpha: 0.5) : const Color(0xFF1E294A),
              i == active ? AppColors.accent : AppColors.primaryBright, '${vals[i]} | •', fontSize: 11.5);
          if (i < vals.length - 1) {
            _arrow(canvas, Offset(x + w * 0.17, h * 0.50), Offset(x + step, h * 0.50), AppColors.accent);
          } else {
            _arrow(canvas, Offset(x + w * 0.17, h * 0.50), Offset(x + w * 0.24, h * 0.50), AppColors.danger);
            _label(canvas, 'NULL', Offset(x + w * 0.29, h * 0.50), AppColors.danger, size: 9.5, bold: true);
          }
        }
        _label(canvas, 'HEAD', Offset(w * 0.165, h * 0.22), AppColors.success, size: 10.5, bold: true);
        _label(canvas, 'Nodes chained by next pointers → O(1) insert at HEAD', Offset(w * 0.50, h * 0.84), Colors.white70, size: 10.5);
        break;

      case 'stack_queue':
        _box(canvas, Rect.fromLTWH(w * 0.15, h * 0.22, w * 0.22, h * 0.15), const Color(0xFF3B2E7A), AppColors.primaryBright, 'Top: }', fontSize: 10.5);
        _box(canvas, Rect.fromLTWH(w * 0.15, h * 0.39, w * 0.22, h * 0.15), const Color(0xFF232052), AppColors.primary, '[', fontSize: 10.5);
        _box(canvas, Rect.fromLTWH(w * 0.15, h * 0.56, w * 0.22, h * 0.15), const Color(0xFF1A1B3D), AppColors.primary, '(', fontSize: 10.5);
        _label(canvas, 'STACK (LIFO)', Offset(w * 0.26, h * 0.85), AppColors.primaryBright, size: 11, bold: true);

        _box(canvas, Rect.fromLTWH(w * 0.55, h * 0.38, w * 0.12, h * 0.24), const Color(0xFF0E3A4A), AppColors.accent, 'A', fontSize: 11);
        _box(canvas, Rect.fromLTWH(w * 0.68, h * 0.38, w * 0.12, h * 0.24), const Color(0xFF0E3A4A), AppColors.accent, 'B', fontSize: 11);
        _box(canvas, Rect.fromLTWH(w * 0.81, h * 0.38, w * 0.12, h * 0.24), const Color(0xFF0E3A4A), AppColors.accent, 'C', fontSize: 11);
        _arrow(canvas, Offset(w * 0.49, h * 0.50), Offset(w * 0.55, h * 0.50), AppColors.success);
        _label(canvas, 'QUEUE (FIFO)', Offset(w * 0.74, h * 0.85), AppColors.accent, size: 11, bold: true);
        break;

      case 'binary_tree':
        final root = Offset(w * 0.50, h * 0.20);
        final l = Offset(w * 0.28, h * 0.50);
        final r = Offset(w * 0.72, h * 0.50);
        final ll = Offset(w * 0.16, h * 0.80);
        final lr = Offset(w * 0.40, h * 0.80);
        final rl = Offset(w * 0.60, h * 0.80);
        final rr = Offset(w * 0.84, h * 0.80);
        final edge = Paint()..color = AppColors.accent.withValues(alpha: 0.7)..strokeWidth = 2;
        for (final p in [[root, l], [root, r], [l, ll], [l, lr], [r, rl], [r, rr]]) {
          canvas.drawLine(p[0], p[1], edge);
        }
        for (final n in [
          (root, '8', AppColors.primary),
          (l, '4', AppColors.accentDeep),
          (r, '12', AppColors.accentDeep),
          (ll, '2', AppColors.success),
          (lr, '6', AppColors.success),
          (rl, '10', AppColors.success),
          (rr, '14', AppColors.success),
        ]) {
          canvas.drawCircle(n.$1, 16, Paint()..color = n.$3);
          _label(canvas, n.$2, n.$1, Colors.white, size: 11, bold: true);
        }
        break;

      case 'hash_table':
        for (var i = 0; i < 3; i++) {
          final y = h * 0.18 + i * h * 0.23;
          _box(canvas, Rect.fromLTWH(w * 0.08, y, w * 0.22, h * 0.17), const Color(0xFF1A2140), AppColors.primaryBright, 'bucket $i', fontSize: 10);
          _arrow(canvas, Offset(w * 0.30, y + h * 0.085), Offset(w * 0.42, y + h * 0.085), AppColors.accent);
          _box(canvas, Rect.fromLTWH(w * 0.42, y, w * 0.50, h * 0.17), const Color(0xFF0E303C), AppColors.success,
              i == 0 ? '"age" → 21' : (i == 1 ? '"name" → "Rishi"' : '"score" → 98'), fontSize: 10.5);
        }
        _label(canvas, 'hash(key) % buckets  →  Average O(1) Lookup', Offset(w * 0.50, h * 0.91), AppColors.success, size: 10.5, bold: true);
        break;

      case 'bigo_curves':
        canvas.drawLine(Offset(w * 0.12, h * 0.80), Offset(w * 0.90, h * 0.80), Paint()..color = Colors.white38..strokeWidth = 1.5);
        canvas.drawLine(Offset(w * 0.12, h * 0.12), Offset(w * 0.12, h * 0.80), Paint()..color = Colors.white38..strokeWidth = 1.5);
        canvas.drawLine(Offset(w * 0.12, h * 0.74), Offset(w * 0.88, h * 0.74), Paint()..color = AppColors.success..strokeWidth = 2.4);
        _label(canvas, 'O(1)', Offset(w * 0.82, h * 0.67), AppColors.success, size: 10, bold: true);
        final logP = Path()..moveTo(w * 0.12, h * 0.78)..quadraticBezierTo(w * 0.35, h * 0.60, w * 0.88, h * 0.54);
        canvas.drawPath(logP, Paint()..color = AppColors.accent..style = PaintingStyle.stroke..strokeWidth = 2.4);
        _label(canvas, 'O(log n)', Offset(w * 0.80, h * 0.47), AppColors.accent, size: 10, bold: true);
        canvas.drawLine(Offset(w * 0.12, h * 0.80), Offset(w * 0.82, h * 0.24), Paint()..color = AppColors.warning..strokeWidth = 2.4);
        _label(canvas, 'O(n)', Offset(w * 0.78, h * 0.17), AppColors.warning, size: 10, bold: true);
        final sqP = Path()..moveTo(w * 0.12, h * 0.80)..quadraticBezierTo(w * 0.32, h * 0.64, w * 0.44, h * 0.12);
        canvas.drawPath(sqP, Paint()..color = AppColors.danger..style = PaintingStyle.stroke..strokeWidth = 2.6);
        _label(canvas, 'O(n²)', Offset(w * 0.48, h * 0.16), AppColors.danger, size: 10.5, bold: true);
        _label(canvas, 'Input Size (n) →', Offset(w * 0.52, h * 0.91), Colors.white70, size: 10);
        break;

      case 'sql_pipeline':
        final stages = ['FROM', 'WHERE', 'GROUP', 'HAVING', 'SELECT'];
        final active = (t * stages.length).floor() % stages.length;
        final sw = (w * 0.90) / stages.length;
        for (var i = 0; i < stages.length; i++) {
          final x = w * 0.05 + i * sw;
          final c = Color.lerp(AppColors.primary, AppColors.success, i / 4)!;
          _box(canvas, Rect.fromLTWH(x + 2, h * 0.36, sw - 12, h * 0.28),
              i == active ? c.withValues(alpha: 0.65) : c.withValues(alpha: 0.25), c, stages[i], fontSize: 10);
          if (i < stages.length - 1) {
            _arrow(canvas, Offset(x + sw - 10, h * 0.50), Offset(x + sw + 2, h * 0.50), Colors.white70, stroke: 2);
          }
        }
        _label(canvas, 'SQL Logical Execution Order (NOT Written Order!)', Offset(w * 0.50, h * 0.18), AppColors.accent, size: 10.5, bold: true);
        _label(canvas, 'Then ORDER BY → LIMIT', Offset(w * 0.50, h * 0.80), Colors.white70, size: 10.5);
        break;

      case 'rag_pipeline':
        final stages = ['User\nQuery', 'Vector\nSearch', 'Top-K\nDocs', 'LLM +\nContext', 'Cited\nAnswer'];
        final active = (t * stages.length).floor() % stages.length;
        final bw = (w * 0.92) / stages.length;
        for (var i = 0; i < stages.length; i++) {
          final x = w * 0.04 + i * bw;
          _box(canvas, Rect.fromLTWH(x + 2, h * 0.33, bw - 10, h * 0.32),
              i == active ? AppColors.primary.withValues(alpha: 0.62) : const Color(0xFF17203B),
              i == active ? AppColors.success : AppColors.accent, stages[i], fontSize: 9.2);
          if (i < stages.length - 1) {
            _arrow(canvas, Offset(x + bw - 8, h * 0.49), Offset(x + bw + 2, h * 0.49), Colors.white70, stroke: 1.8);
          }
        }
        _label(canvas, 'RAG Grounds AI Responses on Verified External Evidence', Offset(w * 0.50, h * 0.16), AppColors.accent, size: 10.5, bold: true);
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _ConceptPainter old) =>
      old.keyName != keyName || old.t != t;
}
