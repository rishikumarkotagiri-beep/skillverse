import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';

class CodeBlock extends StatelessWidget {
  final String code;
  final String language;
  final int? activeLine; // 1-indexed optional highlight for Visual Code Explainer
  final bool showCopy;

  const CodeBlock({
    super.key,
    required this.code,
    this.language = 'python',
    this.activeLine,
    this.showCopy = true,
  });

  @override
  Widget build(BuildContext context) {
    final lines = code.replaceAll('\r\n', '\n').split('\n');
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF0A0D18),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.darkBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: const BoxDecoration(
              color: Color(0xFF13182B),
              borderRadius: BorderRadius.vertical(top: Radius.circular(15)),
              border: Border(bottom: BorderSide(color: AppColors.darkBorder)),
            ),
            child: Row(
              children: [
                const _Dot(color: Color(0xFFF43F5E)),
                const SizedBox(width: 6),
                const _Dot(color: Color(0xFFF59E0B)),
                const SizedBox(width: 6),
                const _Dot(color: Color(0xFF22C55E)),
                const SizedBox(width: 10),
                Text(
                  language.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.0,
                    color: AppColors.darkTextMuted,
                  ),
                ),
                const Spacer(),
                if (showCopy)
                  InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () {
                      Clipboard.setData(ClipboardData(text: code));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Code copied to clipboard'),
                          duration: Duration(seconds: 1),
                        ),
                      );
                    },
                    child: const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      child: Row(
                        children: [
                          Icon(Icons.copy_rounded, size: 13, color: AppColors.accent),
                          SizedBox(width: 4),
                          Text(
                            'Copy',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColors.accent,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = 0; i < lines.length; i++)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2.5),
                      color: activeLine == (i + 1)
                          ? AppColors.primary.withValues(alpha: 0.28)
                          : Colors.transparent,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: 26,
                            child: Text(
                              '${i + 1}',
                              textAlign: TextAlign.right,
                              style: TextStyle(
                                fontFamily: 'monospace',
                                fontSize: 12,
                                color: activeLine == (i + 1)
                                    ? AppColors.accent
                                    : const Color(0xFF566080),
                                fontWeight: activeLine == (i + 1)
                                    ? FontWeight.w700
                                    : FontWeight.w400,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            lines[i].isEmpty ? ' ' : lines[i],
                            style: TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 12.5,
                              height: 1.4,
                              color: activeLine == (i + 1)
                                  ? Colors.white
                                  : const Color(0xFFE2E8F0),
                              fontWeight: activeLine == (i + 1)
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                            ),
                          ),
                          if (activeLine == (i + 1)) ...[
                            const SizedBox(width: 10),
                            const Icon(
                              Icons.arrow_back_rounded,
                              size: 13,
                              color: AppColors.accent,
                            ),
                          ],
                        ],
                      ),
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

class _Dot extends StatelessWidget {
  final Color color;
  const _Dot({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}
