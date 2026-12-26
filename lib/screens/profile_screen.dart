import 'package:material_ui/material_ui.dart';
import '../data/leetcode_bank.dart';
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
    final user = s.currentUser;
    final lcTotal = LeetCodeBank.problems.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Account'),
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
          // Logged-in User Account Card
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
                        s.userName.isNotEmpty ? s.userName[0].toUpperCase() : 'U',
                        style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(s.userName,
                              style: const TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w800)),
                          Text(
                            user?.email ?? 'Not signed in',
                            style: const TextStyle(color: Colors.white70, fontSize: 12),
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${s.selectedClass} · ${s.careerGoal}',
                            style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w600),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _HeroStat(value: '${s.xp}', label: 'XP'),
                    _HeroStat(value: '${s.completedTopics.length}', label: 'Topics'),
                    _HeroStat(value: '${s.solvedLeetCode.length}/$lcTotal', label: 'LeetCode'),
                    _HeroStat(value: '${s.submissions.length}', label: 'Subs'),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // LeetCode Breakdown
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  ProgressRing(
                    progress: lcTotal == 0 ? 0 : s.solvedLeetCode.length / lcTotal,
                    size: 56,
                    strokeWidth: 5.5,
                    color: AppColors.warning,
                    child: Text('${s.solvedLeetCode.length}', style: const TextStyle(fontWeight: FontWeight.w900)),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      'Saved on your account:\nEasy: ${s.leetCodeEasySolved}  •  Medium: ${s.leetCodeMediumSolved}  •  Hard: ${s.leetCodeHardSolved}',
                      style: TextStyle(fontSize: 12.5, height: 1.5, color: context.textPrimary),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Menu Options
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.account_tree_rounded, color: AppColors.accent),
                  title: const Text('Interactive Skill Tree', style: TextStyle(fontWeight: FontWeight.w700)),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => SkillTreeScreen(appState: s)),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.workspace_premium_rounded, color: AppColors.warning),
                  title: const Text('View Progress Certificate', style: TextStyle(fontWeight: FontWeight.w700)),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _showCertificate(context, s),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.admin_panel_settings_rounded, color: AppColors.success),
                  title: const Text('Admin & Health Console', style: TextStyle(fontWeight: FontWeight.w700)),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => AdminConsoleScreen(appState: s)),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.tune_rounded, color: AppColors.primaryBright),
                  title: const Text('Settings & Data Export', style: TextStyle(fontWeight: FontWeight.w700)),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => SettingsScreen(appState: s)),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.logout_rounded, color: AppColors.danger),
                  title: const Text('Sign Out / Switch Account',
                      style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.danger)),
                  subtitle: const Text('Your progress stays safely saved for next sign-in'),
                  onTap: () async {
                    await s.signOut();
                  },
                ),
              ],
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
            gradient: const LinearGradient(colors: [Color(0xFF141830), Color(0xFF0E213B)]),
            border: Border.all(color: AppColors.warning, width: 2),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.workspace_premium_rounded, color: AppColors.warning, size: 46),
              const SizedBox(height: 8),
              const Text('SKILLVERSE CERTIFICATE',
                  style: TextStyle(color: AppColors.warning, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.6)),
              const SizedBox(height: 10),
              Text(s.userName,
                  style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900)),
              const SizedBox(height: 6),
              Text(
                '${s.selectedClass}\nTopics Mastered: ${s.completedTopics.length} · LeetCode Solved: ${s.solvedLeetCode.length}\n${s.xp} XP · Level ${s.level}',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70, fontSize: 12.5, height: 1.5),
              ),
              const SizedBox(height: 14),
              FilledButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Close')),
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
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w900)),
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 11)),
      ],
    );
  }
}
