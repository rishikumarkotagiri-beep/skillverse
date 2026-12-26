import 'package:material_ui/material_ui.dart';
import '../services/auth_service.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';

class AuthScreen extends StatefulWidget {
  final AppState appState;
  const AuthScreen({super.key, required this.appState});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool _isSignUp = true;
  bool _obscure = true;
  bool _busy = false;
  String? _error;

  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _goalCtrl = TextEditingController();
  String _selectedClass = 'Class 10';

  static const _classOptions = [
    'Class 6',
    'Class 7',
    'Class 8',
    'Class 9',
    'Class 10',
    'Class 11 (Inter 1st)',
    'Class 12 (Inter 2nd)',
    'B.Tech CSE (JNTUH)',
    'B.Tech ECE (JNTUH)',
    'College / Career',
  ];

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _goalCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _busy = true;
      _error = null;
    });

    final AuthResult res;
    if (_isSignUp) {
      res = await AuthService.signUp(
        name: _nameCtrl.text,
        email: _emailCtrl.text,
        password: _passCtrl.text,
        selectedClass: _selectedClass,
        goal: _goalCtrl.text,
      );
    } else {
      res = await AuthService.signIn(
        email: _emailCtrl.text,
        password: _passCtrl.text,
      );
    }

    if (!mounted) return;
    if (res.ok && res.user != null) {
      await widget.appState.attachUser(res.user!);
    } else {
      setState(() {
        _error = res.error ?? 'Authentication failed.';
        _busy = false;
      });
    }
  }

  Future<void> _guest() async {
    setState(() => _busy = true);
    final guest = await AuthService.continueAsGuest(selectedClass: _selectedClass);
    if (!mounted) return;
    await widget.appState.attachUser(guest);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(22),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                Container(
                  width: 66,
                  height: 66,
                  decoration: BoxDecoration(
                    gradient: AppColors.brandGradient,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.45),
                        blurRadius: 24,
                      ),
                    ],
                  ),
                  child: const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 34),
                ),
                const SizedBox(height: 14),
                Text(
                  'SKILLVERSE',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.5,
                    color: context.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Class 6–12 Syllabus · Diagrams · LeetCode · AI Tutor',
                  style: TextStyle(fontSize: 12.5, color: context.textMuted),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 22),

                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(value: false, label: Text('Sign In')),
                    ButtonSegment(value: true, label: Text('Create Account')),
                  ],
                  selected: {_isSignUp},
                  onSelectionChanged: (sel) => setState(() {
                    _isSignUp = sel.first;
                    _error = null;
                  }),
                ),
                const SizedBox(height: 18),

                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (_isSignUp) ...[
                          TextField(
                            controller: _nameCtrl,
                            textCapitalization: TextCapitalization.words,
                            decoration: const InputDecoration(
                              labelText: 'Full Name',
                              prefixIcon: Icon(Icons.person_outline_rounded),
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                        TextField(
                          controller: _emailCtrl,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(
                            labelText: 'Email Address',
                            prefixIcon: Icon(Icons.email_outlined),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _passCtrl,
                          obscureText: _obscure,
                          decoration: InputDecoration(
                            labelText: 'Password (min 6 chars)',
                            prefixIcon: const Icon(Icons.lock_outline_rounded),
                            suffixIcon: IconButton(
                              icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                              onPressed: () => setState(() => _obscure = !_obscure),
                            ),
                          ),
                        ),
                        if (_isSignUp) ...[
                          const SizedBox(height: 12),
                          DropdownButtonFormField<String>(
                            initialValue: _selectedClass,
                            isExpanded: true,
                            decoration: const InputDecoration(
                              labelText: 'Your Class / Track',
                              prefixIcon: Icon(Icons.school_outlined),
                            ),
                            items: _classOptions
                                .map((c) => DropdownMenuItem(
                                      value: c,
                                      child: Text(c, overflow: TextOverflow.ellipsis),
                                    ))
                                .toList(),
                            onChanged: (v) {
                              if (v != null) setState(() => _selectedClass = v);
                            },
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _goalCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Goal (optional, e.g. Board 95%, SDE Role)',
                              prefixIcon: Icon(Icons.flag_outlined),
                            ),
                          ),
                        ],
                        if (_error != null) ...[
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppColors.danger.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              _error!,
                              style: const TextStyle(color: AppColors.danger, fontSize: 12.5, fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                        const SizedBox(height: 16),
                        SizedBox(
                          height: 48,
                          child: FilledButton(
                            onPressed: _busy ? null : _submit,
                            child: _busy
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                  )
                                : Text(
                                    _isSignUp ? 'Create Account & Start' : 'Sign In',
                                    style: const TextStyle(fontWeight: FontWeight.w800),
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                TextButton.icon(
                  onPressed: _busy ? null : _guest,
                  icon: const Icon(Icons.rocket_launch_outlined, size: 18),
                  label: const Text('Continue as Guest'),
                ),
                const SizedBox(height: 8),
                Text(
                  'Accounts & progress are saved securely on this device using salted SHA-256 hashing. Switch or sign out anytime in Profile.',
                  style: TextStyle(fontSize: 11, color: context.textMuted),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
        ),
      ),
    );
  }
}
