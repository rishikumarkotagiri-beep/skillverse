import 'package:material_ui/material_ui.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/progress_ring.dart';
import 'admin_console_screen.dart';
import 'settings_screen.dart';
import 'skill_tree_screen.dart';

class ProfileScreen extends StatelessWidget {
  final AppState appState;
  const ProfileScreen({super.key, required this.appState});

  @override
  Widget build(BuildContext context) {
    final s = appState;
    final badges = [
      _Badge('7-Day Streak', Icons.local_fire_department_rounded, AppColors.warning, s.streakDays >= 7),
      _Badge('Code Solver', Icons.code_rounded, AppColors.accent, s.solvedProblems.isNotEmpty),
      _Badge('Quiz Ace', Icons.workspace_premium_rounded, AppColors.success,
          s.bestQuizScores.values.any((v) => v >= 80)),
      _Badge('AI Explorer', Icons.auto_awesome_rounded, AppColors.primaryBright, s.customSkills.isNotEmpty),
      _Badge('Project Builder', Icons.rocket_launch_rounded, const Color(0xFFEC4899),
          s.completedProjects.isNotEmpty),
      _Badge('Level 3+', Icons.bolt_rounded, AppColors.warning, s.level >= 3),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile & Growth'),
        actions: [
          IconButton(
            tooltip: 'Settings',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => SettingsScreen(appState: s)),
            ),
            icon: const Icon(Icons.settings_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
        children: [
          // Profile Card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: AppColors.brandGradient,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: Colors.white.withValues(alpha: 0.22),
                      child: Text(
                        s.userName.isNotEmpty ? s.userName[0].toUpperCase() : 'S',
                        style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.userName,
                            style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800),
                          ),
                          Text(
                            '${s.learnerTrack} · ${s.careerGoal}',
                            style: const TextStyle(color: Colors.white70, fontSize: 12),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.22),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'LVL ${s.level}',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 12),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _HeroStat(value: '${s.xp}', label: 'XP'),
                    _HeroStat(value: '${s.streakDays}d', label: 'Streak'),
                    _HeroStat(value: '${s.completedLessons.length}', label: 'Lessons'),
                    _HeroStat(value: '${s.solvedProblems.length}', label: 'Solved'),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Quick Nav Tiles (Skill Tree, Certificate, Admin Console)
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.account_tree_rounded, color: AppColors.accent),
                  title: const Text('Interactive Skill Tree', style: TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: const Text('Visual dependency map & mastery rings'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => SkillTreeScreen(appState: s)),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.workspace_premium_rounded, color: AppColors.warning),
                  title: const Text('View Mastery Certificate', style: TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text('Career Readiness Score: ${s.careerReadinessScore}%'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _showCertificate(context, s),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.admin_panel_settings_rounded, color: AppColors.success),
                  title: const Text('Admin & Health Console', style: TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: const Text('Feature flags, metrics & diagnostics'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => AdminConsoleScreen(appState: s)),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.tune_rounded, color: AppColors.primaryBright),
                  title: const Text('Settings & Live AI Key', style: TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: const Text('Theme, daily goals, API key & export'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => SettingsScreen(appState: s)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          Text('Achievements & Badges',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: context.textPrimary)),
          const SizedBox(height: 10),
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            children: badges.map((b) {
              return Opacity(
                opacity: b.unlocked ? 1 : 0.42,
                child: Card(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(b.icon, color: b.unlocked ? b.color : context.textMuted, size: 28),
                      const SizedBox(height: 6),
                      Text(
                        b.label,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 18),

          Text('Career Readiness Breakdown',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: context.textPrimary)),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  ProgressRing(
                    progress: s.careerReadinessScore / 100,
                    size: 74,
                    strokeWidth: 7,
                    color: AppColors.success,
                    child: Text(
                      '${s.careerReadinessScore}%',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(s.careerGoal, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                        const SizedBox(height: 4),
                        Text(
                          'Complete lessons, pass assessments, and solve CodeArena challenges to raise your verified readiness score.',
                          style: TextStyle(fontSize: 12, color: context.textMuted, height: 1.35),
                        ),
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

  void _showCertificate(BuildContext context, AppState s) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: const LinearGradient(
              colors: [Color(0xFF141830), Color(0xFF0E213B)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            border: Border.all(color: AppColors.warning.withValues(alpha: 0.7), width: 2),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.workspace_premium_rounded, color: AppColors.warning, size: 48),
              const SizedBox(height: 8),
              const Text(
                'SKILLVERSE VERIFIED',
                style: TextStyle(
                  color: AppColors.warning,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.8,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Certificate of Progress',
                style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 12),
              Text(
                s.userName,
                style: const TextStyle(color: AppColors.accent, fontSize: 22, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              Text(
                'Track: ${s.careerGoal}\nReadiness Score: ${s.careerReadinessScore}% · ${s.xp} XP · Level ${s.level}',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70, fontSize: 12.5, height: 1.45),
              ),
              const SizedBox(height: 14),
              Text(
                'ID: SV-${s.xp + 1024}-${s.level}026',
                style: const TextStyle(fontFamily: 'monospace', color: Colors.white54, fontSize: 11),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('Close'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroStat extends StatelessWidget {
  final String value;
  final String label;
  const _HeroStat({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900)),
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 11)),
      ],
    );
  }
}

class _Badge {
  final String label;
  final IconData icon;
  final Color color;
  final bool unlocked;
  const _Badge(this.label, this.icon, this.color, this.unlocked);
}
