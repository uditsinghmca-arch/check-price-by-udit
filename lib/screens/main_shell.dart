import 'package:material_ui/material_ui.dart';

import '../services/share_intent_service.dart';
import '../state/app_state.dart';
import 'alerts_screen.dart';
import 'home_screen.dart';
import 'search_compare_screen.dart';
import 'settings_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  final _shareService = ShareIntentService();
  bool _shareBound = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_shareBound) {
      _shareBound = true;
      _shareService.listen((sharedText) {
        if (!mounted) return;
        AppStateScope.of(context).runSearch(sharedText, switchToCompare: true);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Comparing shared link/product: "$sharedText"'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final triggered = state.triggeredAlertCount;

    return Scaffold(
      body: IndexedStack(
        index: state.activeTab,
        children: const [
          HomeScreen(),
          SearchCompareScreen(),
          AlertsScreen(),
          SettingsScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: state.activeTab,
        onDestinationSelected: state.setTab,
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore_rounded),
            label: 'Discover',
          ),
          const NavigationDestination(
            icon: Icon(Icons.compare_arrows_rounded),
            selectedIcon: Icon(Icons.compare_arrows_rounded),
            label: 'Compare',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: triggered > 0,
              label: Text('$triggered'),
              child: const Icon(Icons.notifications_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: triggered > 0,
              label: Text('$triggered'),
              child: const Icon(Icons.notifications_rounded),
            ),
            label: 'Alerts',
          ),
          const NavigationDestination(
            icon: Icon(Icons.tune_rounded),
            selectedIcon: Icon(Icons.tune_rounded),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
