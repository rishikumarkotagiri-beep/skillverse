import 'package:material_ui/material_ui.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import 'ai_tutor_screen.dart';
import 'home_dashboard_screen.dart';
import 'leetcode_hub_screen.dart';
import 'profile_screen.dart';
import 'syllabus_hub_screen.dart';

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
          SyllabusHubScreen(appState: appState),
          LeetCodeHubScreen(appState: appState),
          AiTutorScreen(appState: appState),
          ProfileScreen(appState: appState),
        ];

        final bodyStack = IndexedStack(
          index: appState.currentTabIndex,
          children: screens,
        );

        return LayoutBuilder(
          builder: (context, constraints) {
            final isDesktop = constraints.maxWidth >= 820;

            if (isDesktop) {
              return Scaffold(
                body: Row(
                  children: [
                    NavigationRail(
                      extended: constraints.maxWidth >= 1120,
                      selectedIndex: appState.currentTabIndex,
                      onDestinationSelected: appState.setTab,
                      backgroundColor: context.cardBg,
                      leading: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 8),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                gradient: AppColors.brandGradient,
                                borderRadius: BorderRadius.circular(11),
                              ),
                              child: const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 20),
                            ),
                            if (constraints.maxWidth >= 1120) ...[
                              const SizedBox(width: 10),
                              Text(
                                'SKILLVERSE',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 1.0,
                                  color: context.textPrimary,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      destinations: const [
                        NavigationRailDestination(
                          icon: Icon(Icons.home_outlined),
                          selectedIcon: Icon(Icons.home_rounded),
                          label: Text('Home'),
                        ),
                        NavigationRailDestination(
                          icon: Icon(Icons.school_outlined),
                          selectedIcon: Icon(Icons.school_rounded),
                          label: Text('Syllabus'),
                        ),
                        NavigationRailDestination(
                          icon: Icon(Icons.code_rounded),
                          selectedIcon: Icon(Icons.terminal_rounded),
                          label: Text('LeetCode'),
                        ),
                        NavigationRailDestination(
                          icon: Icon(Icons.smart_toy_outlined),
                          selectedIcon: Icon(Icons.smart_toy_rounded),
                          label: Text('AI Tutor'),
                        ),
                        NavigationRailDestination(
                          icon: Icon(Icons.person_outline_rounded),
                          selectedIcon: Icon(Icons.person_rounded),
                          label: Text('Profile'),
                        ),
                      ],
                    ),
                    VerticalDivider(thickness: 1, width: 1, color: context.borderColor),
                    Expanded(
                      child: Align(
                        alignment: Alignment.topCenter,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 1120),
                          child: bodyStack,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }

            return Scaffold(
              body: bodyStack,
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
                    icon: Icon(Icons.school_outlined),
                    selectedIcon: Icon(Icons.school_rounded),
                    label: 'Syllabus',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.code_rounded),
                    selectedIcon: Icon(Icons.terminal_rounded),
                    label: 'LeetCode',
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
      },
    );
  }
}
