import 'package:material_ui/material_ui.dart';

IconData skillIconFor(String key) {
  switch (key) {
    case 'code':
      return Icons.code_rounded;
    case 'account_tree':
      return Icons.account_tree_rounded;
    case 'storage':
      return Icons.storage_rounded;
    case 'psychology':
      return Icons.psychology_rounded;
    case 'auto_awesome':
      return Icons.auto_awesome_rounded;
    case 'bug_report':
      return Icons.bug_report_rounded;
    case 'web':
      return Icons.web_rounded;
    case 'science':
      return Icons.science_rounded;
    case 'calculate':
      return Icons.calculate_rounded;
    default:
      return Icons.school_rounded;
  }
}

Color difficultyColor(String difficulty) {
  switch (difficulty.toLowerCase()) {
    case 'easy':
      return const Color(0xFF22C55E);
    case 'medium':
      return const Color(0xFFF59E0B);
    case 'hard':
      return const Color(0xFFF43F5E);
    default:
      return const Color(0xFF38BDF8);
  }
}
