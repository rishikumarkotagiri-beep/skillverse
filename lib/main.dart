import 'package:material_ui/material_ui.dart';
import 'screens/app_shell.dart';
import 'screens/auth_screen.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final appState = AppState();
  appState.load();
  runApp(SkillverseApp(appState: appState));
}

class SkillverseApp extends StatelessWidget {
  final AppState appState;
  const SkillverseApp({super.key, required this.appState});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (ctx, _) {
        return MaterialApp(
          title: 'SKILLVERSE',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: appState.isDarkMode ? ThemeMode.dark : ThemeMode.light,
          home: appState.isLoading
              ? const Scaffold(body: Center(child: CircularProgressIndicator()))
              : (appState.isLoggedIn
                  ? AppShell(appState: appState)
                  : AuthScreen(appState: appState)),
        );
      },
    );
  }
}
