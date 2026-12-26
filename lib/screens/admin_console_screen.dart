import 'package:material_ui/material_ui.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';

class AdminConsoleScreen extends StatelessWidget {
  final AppState appState;
  const AdminConsoleScreen({super.key, required this.appState});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Admin & Health Console')),
      body: ListenableBuilder(
        listenable: appState,
        builder: (ctx, _) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: AppColors.emeraldCyanGradient,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.verified_user_rounded, color: Colors.white, size: 30),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'All Systems Operational',
                            style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800),
                          ),
                          Text(
                            'Live: Wikipedia · Dev.to · Wandbox · OpenTrivia · AI Tutor',
                            style: TextStyle(color: Colors.white70, fontSize: 11.5),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 1.75,
                children: [
                  _KpiCard(
                    label: 'Total Skills',
                    value: '${appState.allSkills.length}',
                    color: AppColors.primaryBright,
                  ),
                  _KpiCard(
                    label: 'AI-Generated',
                    value: '${appState.customSkills.length}',
                    color: AppColors.accent,
                  ),
                  _KpiCard(
                    label: 'Lessons Done',
                    value: '${appState.completedLessons.length}/${appState.totalLessonsCount}',
                    color: AppColors.success,
                  ),
                  _KpiCard(
                    label: 'API Status',
                    value: appState.hasLiveApiKey ? 'Live' : 'Offline',
                    color: appState.hasLiveApiKey ? AppColors.success : AppColors.warning,
                  ),
                ],
              ),
              const SizedBox(height: 18),

              Text(
                'Feature Flags',
                style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800, color: context.textPrimary),
              ),
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: appState.featureFlags.entries.map((e) {
                    return SwitchListTile(
                      title: Text(e.key, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
                      value: e.value,
                      onChanged: (v) => appState.toggleFeatureFlag(e.key, v),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 18),

              Text(
                'Platform Audit & Safety Checks',
                style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800, color: context.textPrimary),
              ),
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: const [
                    ListTile(
                      leading: Icon(Icons.security_rounded, color: AppColors.success),
                      title: Text('Code Execution Sandbox', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
                      subtitle: Text('Pure-Dart safe subset interpreter — zero OS shell execution'),
                    ),
                    Divider(height: 1),
                    ListTile(
                      leading: Icon(Icons.key_rounded, color: AppColors.accent),
                      title: Text('Credential Hygiene', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
                      subtitle: Text('No hardcoded API keys in repo; keys remain on-device only'),
                    ),
                    Divider(height: 1),
                    ListTile(
                      leading: Icon(Icons.sync_rounded, color: AppColors.primaryBright),
                      title: Text('Data Export & Account Control', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
                      subtitle: Text('JSON export and full local reset available in Settings'),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _KpiCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _KpiCard({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(label, style: TextStyle(fontSize: 11.5, color: context.textMuted)),
            const SizedBox(height: 4),
            Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: color)),
          ],
        ),
      ),
    );
  }
}
