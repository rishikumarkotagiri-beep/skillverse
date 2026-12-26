import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../services/live_knowledge_service.dart';
import '../theme/app_theme.dart';

/// Crisp custom-painted educational diagram + optional live Wikipedia image!
/// Gives every Physics, Chemistry, Biology, Maths, and CS/DSA topic a genuine
/// visual explanation right inside the lesson reader.
class ConceptDiagramCard extends StatefulWidget {
  final String diagramKey;
  final String? caption;
  final String? wikiLookupTitle;

  const ConceptDiagramCard({
    super.key,
    required this.diagramKey,
    this.caption,
    this.wikiLookupTitle,
  });

  @override
  State<ConceptDiagramCard> createState() => _ConceptDiagramCardState();
}

class _ConceptDiagramCardState extends State<ConceptDiagramCard> {
  String? _imageUrl;
  bool _showPhoto = false;
  bool _loadingPhoto = false;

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
        const SnackBar(content: Text('No extra photo found — showing vector diagram.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF0C1020),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 10, 6),
            child: Row(
              children: [
                const Icon(Icons.image_outlined, size: 16, color: AppColors.accent),
                const SizedBox(width: 6),
                const Text(
                  'VISUAL EXPLANATION',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.0,
                    color: AppColors.accent,
                  ),
                ),
                const Spacer(),
                if (widget.wikiLookupTitle != null && widget.wikiLookupTitle!.isNotEmpty)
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
                        : Icon(_showPhoto ? Icons.draw_rounded : Icons.photo_library_outlined, size: 14),
                    label: Text(
                      _showPhoto ? 'Diagram' : 'Real Photo',
                      style: const TextStyle(fontSize: 11),
                    ),
                  ),
              ],
            ),
          ),
          if (_showPhoto && _imageUrl != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  _imageUrl!,
                  height: 185,
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => SizedBox(
                    height: 170,
                    child: CustomPaint(painter: _ConceptPainter(widget.diagramKey)),
                  ),
                ),
              ),
            )
          else
            SizedBox(
              height: 175,
              width: double.infinity,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: CustomPaint(
                  painter: _ConceptPainter(widget.diagramKey),
                ),
              ),
            ),
          if (widget.caption != null && widget.caption!.isNotEmpty)
            Container(
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
              child: Text(
                widget.caption!,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 11.5, color: Color(0xFFB3BDE0), height: 1.35),
              ),
            ),
        ],
      ),
    );
  }
}

class _ConceptPainter extends CustomPainter {
  final String keyName;
  _ConceptPainter(this.keyName);

  void _label(Canvas canvas, String text, Offset pos, Color color,
      {double size = 11, bool bold = false, bool center = true}) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: size,
          fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final dx = center ? pos.dx - tp.width / 2 : pos.dx;
    tp.paint(canvas, Offset(dx, pos.dy - tp.height / 2));
  }

  void _arrow(Canvas canvas, Offset from, Offset to, Color color, {double stroke = 2.5}) {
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
    final head = Path()
      ..moveTo(to.dx, to.dy)
      ..lineTo(p1.dx, p1.dy)
      ..moveTo(to.dx, to.dy)
      ..lineTo(p2.dx, p2.dy);
    canvas.drawPath(head, paint);
  }

  void _box(Canvas canvas, Rect r, Color fill, Color border, String text, {Color textColor = Colors.white, double fontSize = 11}) {
    final rr = RRect.fromRectAndRadius(r, const Radius.circular(8));
    canvas.drawRRect(rr, Paint()..color = fill);
    canvas.drawRRect(rr, Paint()..color = border..style = PaintingStyle.stroke..strokeWidth = 1.6);
    _label(canvas, text, r.center, textColor, size: fontSize, bold: true);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    switch (keyName) {
      case 'newtons_third_law':
        _box(canvas, Rect.fromLTWH(w * 0.14, h * 0.34, w * 0.24, h * 0.32),
            const Color(0xFF3B2E7A), AppColors.primaryBright, 'Object A\n(Foot)', fontSize: 11);
        _box(canvas, Rect.fromLTWH(w * 0.62, h * 0.34, w * 0.24, h * 0.32),
            const Color(0xFF103854), AppColors.accent, 'Object B\n(Wall)', fontSize: 11);
        _arrow(canvas, Offset(w * 0.38, h * 0.44), Offset(w * 0.61, h * 0.44), AppColors.warning, stroke: 3);
        _label(canvas, 'Action: F(A→B)', Offset(w * 0.5, h * 0.30), AppColors.warning, size: 10.5, bold: true);
        _arrow(canvas, Offset(w * 0.62, h * 0.58), Offset(w * 0.39, h * 0.58), AppColors.success, stroke: 3);
        _label(canvas, 'Reaction: -F(B→A)', Offset(w * 0.5, h * 0.74), AppColors.success, size: 10.5, bold: true);
        _label(canvas, 'Acts on DIFFERENT bodies → NEVER cancels', Offset(w * 0.5, h * 0.90), Colors.white70, size: 10);
        break;

      case 'ohms_law':
        final loop = Rect.fromLTWH(w * 0.18, h * 0.22, w * 0.64, h * 0.56);
        canvas.drawRRect(RRect.fromRectAndRadius(loop, const Radius.circular(14)),
            Paint()..color = AppColors.accent.withValues(alpha: 0.7)..style = PaintingStyle.stroke..strokeWidth = 2.5);
        _box(canvas, Rect.fromLTWH(w * 0.08, h * 0.38, w * 0.20, h * 0.24),
            const Color(0xFF3E290D), AppColors.warning, 'Battery\nV', fontSize: 11);
        _box(canvas, Rect.fromLTWH(w * 0.72, h * 0.38, w * 0.20, h * 0.24),
            const Color(0xFF42192A), AppColors.danger, 'Resistor\nR (Ω)', fontSize: 11);
        _arrow(canvas, Offset(w * 0.38, h * 0.22), Offset(w * 0.60, h * 0.22), AppColors.success, stroke: 3);
        _label(canvas, 'Current I (Amps)', Offset(w * 0.5, h * 0.11), AppColors.success, size: 11, bold: true);
        _label(canvas, 'V = I × R', Offset(w * 0.5, h * 0.50), Colors.white, size: 18, bold: true);
        _label(canvas, 'I = V / R   |   R = V / I', Offset(w * 0.5, h * 0.89), Colors.white70, size: 11);
        break;

      case 'atom_bohr':
        final c = Offset(w * 0.5, h * 0.5);
        for (final r in [h * 0.22, h * 0.36, h * 0.45]) {
          canvas.drawCircle(c, r,
              Paint()..color = AppColors.accent.withValues(alpha: 0.38)..style = PaintingStyle.stroke..strokeWidth = 1.4);
        }
        canvas.drawCircle(c, 18, Paint()..color = AppColors.danger);
        _label(canvas, 'p⁺ n⁰', c, Colors.white, size: 10, bold: true);
        for (final pt in [
          Offset(c.dx + h * 0.22, c.dy),
          Offset(c.dx - h * 0.22, c.dy),
          Offset(c.dx, c.dy - h * 0.36),
          Offset(c.dx + h * 0.36, c.dy),
          Offset(c.dx - h * 0.36, c.dy),
          Offset(c.dx, c.dy + h * 0.36),
          Offset(c.dx + h * 0.32, c.dy - h * 0.31),
        ]) {
          canvas.drawCircle(pt, 5, Paint()..color = AppColors.success);
        }
        _label(canvas, 'Nucleus', Offset(w * 0.15, h * 0.20), AppColors.danger, size: 11, bold: true);
        _label(canvas, 'Electrons (e⁻)', Offset(w * 0.83, h * 0.20), AppColors.success, size: 11, bold: true);
        _label(canvas, 'Shells: K(2), L(8), M(18)', Offset(w * 0.5, h * 0.94), Colors.white70, size: 10);
        break;

      case 'ph_scale':
        final bar = Rect.fromLTWH(w * 0.08, h * 0.36, w * 0.84, h * 0.20);
        final grad = const LinearGradient(colors: [
          Color(0xFFEF4444),
          Color(0xFFF59E0B),
          Color(0xFFFACC15),
          Color(0xFF22C55E),
          Color(0xFF06B6D4),
          Color(0xFF3B82F6),
          Color(0xFF7C3AED),
        ]).createShader(bar);
        canvas.drawRRect(RRect.fromRectAndRadius(bar, const Radius.circular(10)), Paint()..shader = grad);
        _label(canvas, '0  (Strong Acid)', Offset(w * 0.16, h * 0.23), const Color(0xFFEF4444), size: 10.5, bold: true);
        _label(canvas, '7 Neutral', Offset(w * 0.50, h * 0.23), AppColors.success, size: 11, bold: true);
        _label(canvas, '14 (Strong Base)', Offset(w * 0.83, h * 0.23), const Color(0xFF9B82FF), size: 10.5, bold: true);
        _label(canvas, 'Lemon ~2', Offset(w * 0.18, h * 0.70), Colors.white70, size: 10);
        _label(canvas, 'Water 7', Offset(w * 0.50, h * 0.70), Colors.white, size: 10, bold: true);
        _label(canvas, 'Soap ~10', Offset(w * 0.74, h * 0.70), Colors.white70, size: 10);
        break;

      case 'photosynthesis':
        _box(canvas, Rect.fromLTWH(w * 0.05, h * 0.18, w * 0.24, h * 0.24),
            const Color(0xFF172554), AppColors.accent, 'CO₂ + H₂O\n(Inputs)', fontSize: 10.5);
        _box(canvas, Rect.fromLTWH(w * 0.05, h * 0.56, w * 0.24, h * 0.24),
            const Color(0xFF422006), AppColors.warning, 'Sunlight\n(Energy)', fontSize: 10.5);
        _box(canvas, Rect.fromLTWH(w * 0.38, h * 0.30, w * 0.24, h * 0.40),
            const Color(0xFF064E3B), AppColors.success, 'Chloroplast\n(Chlorophyll)', fontSize: 10.5);
        _box(canvas, Rect.fromLTWH(w * 0.71, h * 0.30, w * 0.24, h * 0.40),
            const Color(0xFF3B1D60), AppColors.primaryBright, 'Glucose\n+ O₂ Out', fontSize: 11);
        _arrow(canvas, Offset(w * 0.29, h * 0.32), Offset(w * 0.38, h * 0.44), AppColors.accent);
        _arrow(canvas, Offset(w * 0.29, h * 0.68), Offset(w * 0.38, h * 0.56), AppColors.warning);
        _arrow(canvas, Offset(w * 0.62, h * 0.50), Offset(w * 0.71, h * 0.50), AppColors.success);
        break;

      case 'cell_structure':
        final outer = Rect.fromLTWH(w * 0.14, h * 0.14, w * 0.72, h * 0.72);
        canvas.drawRRect(RRect.fromRectAndRadius(outer, const Radius.circular(36)),
            Paint()..color = const Color(0xFF0D2B24));
        canvas.drawRRect(RRect.fromRectAndRadius(outer, const Radius.circular(36)),
            Paint()..color = AppColors.success..style = PaintingStyle.stroke..strokeWidth = 3);
        canvas.drawCircle(Offset(w * 0.42, h * 0.50), 26, Paint()..color = AppColors.primary.withValues(alpha: 0.75));
        _label(canvas, 'Nucleus\n(DNA)', Offset(w * 0.42, h * 0.50), Colors.white, size: 9.5, bold: true);
        canvas.drawOval(Rect.fromCenter(center: Offset(w * 0.70, h * 0.36), width: 42, height: 22),
            Paint()..color = AppColors.warning);
        _label(canvas, 'Mitochondria', Offset(w * 0.70, h * 0.52), AppColors.warning, size: 9.5, bold: true);
        canvas.drawOval(Rect.fromCenter(center: Offset(w * 0.68, h * 0.68), width: 32, height: 18),
            Paint()..color = AppColors.accent.withValues(alpha: 0.7));
        _label(canvas, 'Vacuole', Offset(w * 0.68, h * 0.68), Colors.white, size: 9);
        _label(canvas, 'Cell Membrane', Offset(w * 0.50, h * 0.08), AppColors.success, size: 10, bold: true);
        break;

      case 'pythagoras':
      case 'trig_triangle':
        final a = Offset(w * 0.24, h * 0.76);
        final b = Offset(w * 0.74, h * 0.76);
        final c = Offset(w * 0.74, h * 0.20);
        final tri = Path()..moveTo(a.dx, a.dy)..lineTo(b.dx, b.dy)..lineTo(c.dx, c.dy)..close();
        canvas.drawPath(tri, Paint()..color = AppColors.primary.withValues(alpha: 0.2));
        canvas.drawPath(tri, Paint()..color = AppColors.accent..style = PaintingStyle.stroke..strokeWidth = 2.6);
        canvas.drawRect(Rect.fromLTWH(b.dx - 14, b.dy - 14, 14, 14),
            Paint()..color = AppColors.warning..style = PaintingStyle.stroke..strokeWidth = 1.8);
        _label(canvas, 'Base (b)', Offset((a.dx + b.dx) / 2, h * 0.86), Colors.white, size: 11, bold: true);
        _label(canvas, 'Height (a)', Offset(w * 0.84, h * 0.48), AppColors.success, size: 11, bold: true);
        _label(canvas, 'Hypotenuse (c)', Offset(w * 0.37, h * 0.42), AppColors.warning, size: 11, bold: true);
        _label(canvas, keyName == 'trig_triangle' ? 'sin θ = a/c  ·  cos θ = b/c' : 'a² + b² = c²',
            Offset(w * 0.36, h * 0.16), AppColors.primaryBright, size: 12, bold: true);
        break;

      case 'parabola':
        canvas.drawLine(Offset(w * 0.12, h * 0.72), Offset(w * 0.88, h * 0.72),
            Paint()..color = Colors.white38..strokeWidth = 1.5);
        canvas.drawLine(Offset(w * 0.50, h * 0.10), Offset(w * 0.50, h * 0.88),
            Paint()..color = Colors.white38..strokeWidth = 1.5);
        final path = Path();
        for (var i = -50; i <= 50; i++) {
          final xNorm = i / 50.0;
          final px = w * 0.50 + xNorm * w * 0.32;
          final py = h * 0.82 - (xNorm * xNorm) * h * 0.68;
          if (i == -50) {
            path.moveTo(px, py);
          } else {
            path.lineTo(px, py);
          }
        }
        canvas.drawPath(path, Paint()..color = AppColors.accent..style = PaintingStyle.stroke..strokeWidth = 3);
        canvas.drawCircle(Offset(w * 0.50, h * 0.82), 5, Paint()..color = AppColors.warning);
        canvas.drawCircle(Offset(w * 0.38, h * 0.72), 5, Paint()..color = AppColors.success);
        canvas.drawCircle(Offset(w * 0.62, h * 0.72), 5, Paint()..color = AppColors.success);
        _label(canvas, 'y = ax² + bx + c', Offset(w * 0.76, h * 0.18), AppColors.accent, size: 11.5, bold: true);
        _label(canvas, 'Roots (α, β)', Offset(w * 0.24, h * 0.64), AppColors.success, size: 10.5, bold: true);
        _label(canvas, 'Vertex', Offset(w * 0.50, h * 0.92), AppColors.warning, size: 10.5, bold: true);
        break;

      case 'array_memory':
        final vals = ['2', '7', '11', '15', '23'];
        final boxW = (w * 0.78) / vals.length;
        for (var i = 0; i < vals.length; i++) {
          final x = w * 0.11 + i * boxW;
          final hi = i == 0 || i == 1;
          _box(canvas, Rect.fromLTWH(x + 2, h * 0.34, boxW - 4, h * 0.32),
              hi ? AppColors.primary.withValues(alpha: 0.45) : const Color(0xFF171E38),
              hi ? AppColors.accent : AppColors.darkBorder, vals[i], fontSize: 13);
          _label(canvas, '[$i]', Offset(x + boxW / 2, h * 0.74), hi ? AppColors.accent : Colors.white60, size: 10.5);
        }
        _label(canvas, 'Contiguous O(1) Indexed Memory', Offset(w * 0.5, h * 0.16), Colors.white, size: 12, bold: true);
        _label(canvas, 'nums[0] + nums[1] = 9 (Target)', Offset(w * 0.5, h * 0.90), AppColors.success, size: 11, bold: true);
        break;

      case 'linked_list':
        final vals = ['10', '20', '30'];
        final step = w * 0.28;
        for (var i = 0; i < vals.length; i++) {
          final x = w * 0.08 + i * step;
          _box(canvas, Rect.fromLTWH(x, h * 0.36, w * 0.17, h * 0.28),
              const Color(0xFF1E294A), AppColors.primaryBright, '${vals[i]} | •', fontSize: 11.5);
          if (i < vals.length - 1) {
            _arrow(canvas, Offset(x + w * 0.17, h * 0.50), Offset(x + step, h * 0.50), AppColors.accent);
          } else {
            _arrow(canvas, Offset(x + w * 0.17, h * 0.50), Offset(x + w * 0.24, h * 0.50), AppColors.danger);
            _label(canvas, 'NULL', Offset(x + w * 0.29, h * 0.50), AppColors.danger, size: 9.5, bold: true);
          }
        }
        _label(canvas, 'HEAD', Offset(w * 0.165, h * 0.22), AppColors.success, size: 10.5, bold: true);
        _label(canvas, 'Each node points to next → O(1) insert at head', Offset(w * 0.5, h * 0.84), Colors.white70, size: 10.5);
        break;

      case 'stack_queue':
        _box(canvas, Rect.fromLTWH(w * 0.16, h * 0.22, w * 0.22, h * 0.16), const Color(0xFF3B2E7A), AppColors.primaryBright, 'Top: }', fontSize: 10.5);
        _box(canvas, Rect.fromLTWH(w * 0.16, h * 0.40, w * 0.22, h * 0.16), const Color(0xFF232052), AppColors.primary, '[', fontSize: 10.5);
        _box(canvas, Rect.fromLTWH(w * 0.16, h * 0.58, w * 0.22, h * 0.16), const Color(0xFF1A1B3D), AppColors.primary, '(', fontSize: 10.5);
        _label(canvas, 'STACK (LIFO)', Offset(w * 0.27, h * 0.86), AppColors.primaryBright, size: 11, bold: true);

        _box(canvas, Rect.fromLTWH(w * 0.55, h * 0.40, w * 0.12, h * 0.24), const Color(0xFF0E3A4A), AppColors.accent, 'A', fontSize: 11);
        _box(canvas, Rect.fromLTWH(w * 0.68, h * 0.40, w * 0.12, h * 0.24), const Color(0xFF0E3A4A), AppColors.accent, 'B', fontSize: 11);
        _box(canvas, Rect.fromLTWH(w * 0.81, h * 0.40, w * 0.12, h * 0.24), const Color(0xFF0E3A4A), AppColors.accent, 'C', fontSize: 11);
        _arrow(canvas, Offset(w * 0.50, h * 0.52), Offset(w * 0.55, h * 0.52), AppColors.success);
        _label(canvas, 'QUEUE (FIFO)', Offset(w * 0.74, h * 0.86), AppColors.accent, size: 11, bold: true);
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

      case 'bigo_curves':
        canvas.drawLine(Offset(w * 0.12, h * 0.82), Offset(w * 0.90, h * 0.82), Paint()..color = Colors.white38..strokeWidth = 1.5);
        canvas.drawLine(Offset(w * 0.12, h * 0.12), Offset(w * 0.12, h * 0.82), Paint()..color = Colors.white38..strokeWidth = 1.5);
        // O(1)
        canvas.drawLine(Offset(w * 0.12, h * 0.76), Offset(w * 0.88, h * 0.76), Paint()..color = AppColors.success..strokeWidth = 2.4);
        _label(canvas, 'O(1)', Offset(w * 0.82, h * 0.70), AppColors.success, size: 10, bold: true);
        // O(log n)
        final logP = Path()..moveTo(w * 0.12, h * 0.80)..quadraticBezierTo(w * 0.35, h * 0.62, w * 0.88, h * 0.56);
        canvas.drawPath(logP, Paint()..color = AppColors.accent..style = PaintingStyle.stroke..strokeWidth = 2.4);
        _label(canvas, 'O(log n)', Offset(w * 0.80, h * 0.50), AppColors.accent, size: 10, bold: true);
        // O(n)
        canvas.drawLine(Offset(w * 0.12, h * 0.82), Offset(w * 0.82, h * 0.24), Paint()..color = AppColors.warning..strokeWidth = 2.4);
        _label(canvas, 'O(n)', Offset(w * 0.78, h * 0.18), AppColors.warning, size: 10, bold: true);
        // O(n^2)
        final sqP = Path()..moveTo(w * 0.12, h * 0.82)..quadraticBezierTo(w * 0.32, h * 0.65, w * 0.44, h * 0.12);
        canvas.drawPath(sqP, Paint()..color = AppColors.danger..style = PaintingStyle.stroke..strokeWidth = 2.6);
        _label(canvas, 'O(n²)', Offset(w * 0.48, h * 0.16), AppColors.danger, size: 10.5, bold: true);
        _label(canvas, 'Input size (n) →', Offset(w * 0.52, h * 0.92), Colors.white70, size: 10);
        break;

      case 'sql_pipeline':
        final stages = ['FROM', 'WHERE', 'GROUP', 'HAVING', 'SELECT'];
        final sw = (w * 0.90) / stages.length;
        for (var i = 0; i < stages.length; i++) {
          final x = w * 0.05 + i * sw;
          _box(canvas, Rect.fromLTWH(x + 2, h * 0.36, sw - 12, h * 0.28),
              Color.lerp(AppColors.primary, AppColors.success, i / 4)!.withValues(alpha: 0.35),
              Color.lerp(AppColors.primaryBright, AppColors.success, i / 4)!,
              stages[i], fontSize: 10);
          if (i < stages.length - 1) {
            _arrow(canvas, Offset(x + sw - 10, h * 0.50), Offset(x + sw + 2, h * 0.50), Colors.white70, stroke: 2);
          }
        }
        _label(canvas, 'Logical Execution Order (NOT written order!)', Offset(w * 0.5, h * 0.18), AppColors.accent, size: 11, bold: true);
        _label(canvas, 'Then ORDER BY → LIMIT', Offset(w * 0.5, h * 0.80), Colors.white70, size: 10.5);
        break;

      case 'hash_table':
        for (var i = 0; i < 3; i++) {
          final y = h * 0.18 + i * h * 0.24;
          _box(canvas, Rect.fromLTWH(w * 0.10, y, w * 0.18, h * 0.18),
              const Color(0xFF1A2140), AppColors.primaryBright, 'bucket $i', fontSize: 10);
          _arrow(canvas, Offset(w * 0.28, y + h * 0.09), Offset(w * 0.42, y + h * 0.09), AppColors.accent);
          _box(canvas, Rect.fromLTWH(w * 0.42, y, w * 0.46, h * 0.18),
              const Color(0xFF0E303C), AppColors.success,
              i == 0 ? '"key" → val  (O(1))' : (i == 1 ? 'hash(2) → idx 0' : 'hash(7) → idx 1'), fontSize: 10.5);
        }
        _label(canvas, 'Constant Average O(1) Lookup', Offset(w * 0.5, h * 0.92), AppColors.success, size: 10.5, bold: true);
        break;

      case 'wave':
        canvas.drawLine(Offset(w * 0.06, h * 0.50), Offset(w * 0.94, h * 0.50), Paint()..color = Colors.white30..strokeWidth = 1.4);
        final wp = Path();
        for (var x = 0; x <= 100; x++) {
          final px = w * 0.06 + (x / 100) * w * 0.88;
          final py = h * 0.50 - math.sin((x / 100) * 4 * math.pi) * h * 0.26;
          if (x == 0) {
            wp.moveTo(px, py);
          } else {
            wp.lineTo(px, py);
          }
        }
        canvas.drawPath(wp, Paint()..color = AppColors.accent..style = PaintingStyle.stroke..strokeWidth = 3);
        _label(canvas, 'Crest', Offset(w * 0.17, h * 0.17), AppColors.success, size: 10.5, bold: true);
        _label(canvas, 'Trough', Offset(w * 0.39, h * 0.85), AppColors.danger, size: 10.5, bold: true);
        _arrow(canvas, Offset(w * 0.17, h * 0.25), Offset(w * 0.61, h * 0.25), AppColors.warning, stroke: 2);
        _label(canvas, 'Wavelength (λ)', Offset(w * 0.39, h * 0.14), AppColors.warning, size: 10.5, bold: true);
        break;

      default:
        // Clean concept flowchart
        _box(canvas, Rect.fromLTWH(w * 0.08, h * 0.35, w * 0.24, h * 0.30),
            const Color(0xFF28205A), AppColors.primaryBright, 'Concept\n& Theory', fontSize: 11);
        _box(canvas, Rect.fromLTWH(w * 0.38, h * 0.35, w * 0.24, h * 0.30),
            const Color(0xFF10344D), AppColors.accent, 'Formula /\nExample', fontSize: 11);
        _box(canvas, Rect.fromLTWH(w * 0.68, h * 0.35, w * 0.24, h * 0.30),
            const Color(0xFF0A3D2F), AppColors.success, 'Practice\n& Mastery', fontSize: 11);
        _arrow(canvas, Offset(w * 0.32, h * 0.50), Offset(w * 0.38, h * 0.50), AppColors.accent);
        _arrow(canvas, Offset(w * 0.62, h * 0.50), Offset(w * 0.68, h * 0.50), AppColors.success);
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _ConceptPainter old) => old.keyName != keyName;
}
