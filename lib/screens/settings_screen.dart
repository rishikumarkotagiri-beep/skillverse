import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';

class SettingsScreen extends StatefulWidget {
  final AppState appState;
  const SettingsScreen({super.key, required this.appState});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late TextEditingController _nameCtrl;
  late TextEditingController _goalCtrl;
  late TextEditingController _apiKeyCtrl;
  late String _provider;
  late String _track;
  late double _dailyMins;

  @override
  void initState() {
    super.initState();
    final s = widget.appState;
    _nameCtrl = TextEditingController(text: s.userName);
    _goalCtrl = TextEditingController(text: s.careerGoal);
    _apiKeyCtrl = TextEditingController(text: s.apiKey);
    _provider = s.apiProvider;
    _track = s.learnerTrack;
    _dailyMins = s.dailyGoalMinutes.toDouble();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _goalCtrl.dispose();
    _apiKeyCtrl.dispose();
    super.dispose();
  }

  void _save() {
    widget.appState.updateProfile(
      userName: _nameCtrl.text,
      learnerTrack: _track,
      careerGoal: _goalCtrl.text,
      dailyGoalMinutes: _dailyMins.round(),
    );
    widget.appState.updateAiSettings(
      provider: _provider,
      apiKey: _apiKeyCtrl.text,
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Settings saved on device!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.appState;
    return Scaffold(
      appBar: AppBar(title: const Text('Settings & AI Key')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: SwitchListTile(
              title: const Text('Dark Cosmic Theme', style: TextStyle(fontWeight: FontWeight.w700)),
              subtitle: const Text('Switch between obsidian dark and crisp light mode'),
              value: s.isDarkMode,
              onChanged: (_) => s.toggleTheme(),
            ),
          ),
          const SizedBox(height: 14),

          Text('Learner Profile', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: context.textPrimary)),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: _nameCtrl,
                    decoration: const InputDecoration(labelText: 'Display Name'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _goalCtrl,
                    decoration: const InputDecoration(labelText: 'Career / Exam Goal'),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: _track,
                    decoration: const InputDecoration(labelText: 'Primary Track'),
                    items: const [
                      DropdownMenuItem(value: 'School (Class 1–12)', child: Text('School (Class 1–12)')),
                      DropdownMenuItem(value: 'College & Career', child: Text('College & Career')),
                      DropdownMenuItem(value: 'Working Professional', child: Text('Working Professional')),
                      DropdownMenuItem(value: 'Everyone — Global', child: Text('Everyone — Global')),
                    ],
                    onChanged: (v) {
                      if (v != null) setState(() => _track = v);
                    },
                  ),
                  const SizedBox(height: 14),
                  Text('Daily Study Target: ${_dailyMins.round()} min',
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  Slider(
                    value: _dailyMins,
                    min: 15,
                    max: 120,
                    divisions: 7,
                    onChanged: (v) => setState(() => _dailyMins = v),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          Text('Optional Live AI Engine', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: context.textPrimary)),
          const SizedBox(height: 4),
          Text(
            'Leave blank to use SKILLVERSE’s smart offline tutor. Keys stay strictly on your device.',
            style: TextStyle(fontSize: 12, color: context.textMuted),
          ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  DropdownButtonFormField<String>(
                    initialValue: _provider,
                    decoration: const InputDecoration(labelText: 'AI Provider'),
                    items: const [
                      DropdownMenuItem(value: 'gemini', child: Text('Google Gemini (gemini-2.5-flash)')),
                      DropdownMenuItem(value: 'openai', child: Text('OpenAI (gpt-4o-mini)')),
                    ],
                    onChanged: (v) {
                      if (v != null) setState(() => _provider = v);
                    },
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _apiKeyCtrl,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'API Key (Optional)',
                      hintText: 'Stored locally only',
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          SizedBox(
            height: 48,
            child: FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.save_rounded),
              label: const Text('Save Changes', style: TextStyle(fontWeight: FontWeight.w700)),
            ),
          ),
          const SizedBox(height: 16),

          OutlinedButton.icon(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: s.exportJson()));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Learning profile JSON copied to clipboard')),
              );
            },
            icon: const Icon(Icons.download_rounded),
            label: const Text('Export Learning Data (JSON)'),
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Reset All Progress?'),
                  content: const Text('This clears completed lessons, XP, custom skills, and chat history on this device.'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                    FilledButton(
                      style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
                      onPressed: () => Navigator.pop(ctx, true),
                      child: const Text('Reset'),
                    ),
                  ],
                ),
              );
              if (confirm == true) {
                await s.resetAllProgress();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Progress reset cleanly.')),
                  );
                }
              }
            },
            icon: const Icon(Icons.delete_outline_rounded),
            label: const Text('Reset All Progress'),
          ),
        ],
      ),
    );
  }
}
