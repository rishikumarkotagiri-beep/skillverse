import 'package:material_ui/material_ui.dart';
import '../state/app_state.dart';
import 'ai_tutor_screen.dart';
import 'code_hub_screen.dart';
import 'home_dashboard_screen.dart';
import 'learn_universe_screen.dart';
import 'profile_screen.dart';

class AppShell extends StatelessWidget {
  final AppState appState;
  const AppShell({super.key, required this.appState});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (ctx, _) {
        final screens = [
          HomeDashboardScreen(appState: appState),
          LearnUniverseScreen(appState: appState),
          CodeHubScreen(appState: appState),
          AiTutorScreen(appState: appState),
          ProfileScreen(appState: appState),
        ];

        return Scaffold(
          body: IndexedStack(
            index: appState.currentTabIndex,
            children: screens,
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: appState.currentTabIndex,
            onDestinationSelected: appState.setTab,
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home_rounded),
                label: 'Home',
              ),
              NavigationDestination(
                icon: Icon(Icons.menu_book_outlined),
                selectedIcon: Icon(Icons.menu_book_rounded),
                label: 'Learn',
              ),
              NavigationDestination(
                icon: Icon(Icons.code_rounded),
                selectedIcon: Icon(Icons.terminal_rounded),
                label: 'Code',
              ),
              NavigationDestination(
                icon: Icon(Icons.smart_toy_outlined),
                selectedIcon: Icon(Icons.smart_toy_rounded),
                label: 'AI Tutor',
              ),
              NavigationDestination(
                icon: Icon(Icons.person_outline_rounded),
                selectedIcon: Icon(Icons.person_rounded),
                label: 'Profile',
              ),
            ],
          ),
        );
      },
    );
  }
}
