import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:maxx/core/theme/maxx_theme.dart';

class MainShell extends StatelessWidget {
  const MainShell({required this.shell, super.key});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final colors = context.maxx;
    return Scaffold(
      body: shell,
      bottomNavigationBar: NavigationBar(
        backgroundColor: colors.bgSurface,
        indicatorColor: colors.gold.withValues(alpha: 0.2),
        selectedIndex: shell.currentIndex,
        onDestinationSelected: (index) => shell.goBranch(
          index,
          initialLocation: index == shell.currentIndex,
        ),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
          NavigationDestination(
            icon: Icon(Icons.track_changes),
            label: 'Train',
          ),
          NavigationDestination(
            icon: Icon(Icons.self_improvement_outlined),
            label: 'Mind',
          ),
          NavigationDestination(
            icon: Icon(Icons.insights_outlined),
            label: 'Track',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
