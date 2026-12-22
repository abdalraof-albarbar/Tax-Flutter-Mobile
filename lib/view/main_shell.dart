import 'package:material_ui/material_ui.dart';

import '../controllers/auth_controller.dart';
import '../controllers/session.dart';
import 'home_screen.dart';
import 'profile_screen.dart';
import 'reports_screen.dart';
import 'theme.dart';
import 'visits_screen.dart';

/// The signed-in app: four tabs. Phones get a bottom navigation bar,
/// tablets a navigation rail at the side.
class MainShell extends StatefulWidget {
  const MainShell({super.key, required this.auth});
  final AuthController auth;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _Tab {
  const _Tab(this.label, this.icon, this.selectedIcon);
  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

const _tabs = [
  _Tab('الرئيسية', Icons.home_outlined, Icons.home_rounded),
  _Tab('المهام', Icons.assignment_outlined, Icons.assignment_rounded),
  _Tab('المحاضر', Icons.description_outlined, Icons.description_rounded),
  _Tab('حسابي', Icons.person_outline_rounded, Icons.person_rounded),
];

class _MainShellState extends State<MainShell>
    with WidgetsBindingObserver, SingleTickerProviderStateMixin {
  late final Session _session;
  late final AnimationController _fade = AnimationController(
    vsync: this,
    duration: AppMotion.normal,
    value: 1,
  );
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    _session = Session.create(widget.auth);
    _session.visits.load();
    _session.location.check();
    WidgetsBinding.instance.addObserver(this);
  }

  /// Coming back from the phone settings: GPS may have been turned on.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _session.location.check();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _fade.dispose();
    _session.dispose();
    super.dispose();
  }

  void _openTab(int index) {
    if (index == _tab) return;
    setState(() => _tab = index);
    if (!MediaQuery.disableAnimationsOf(context)) _fade.forward(from: 0.4);
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= AppBreakpoints.tablet;
    final pages = FadeTransition(
      opacity: CurvedAnimation(parent: _fade, curve: AppMotion.curve),
      child: IndexedStack(
        index: _tab,
        children: [
          HomeScreen(session: _session, onOpenTab: _openTab),
          VisitsScreen(session: _session),
          ReportsScreen(session: _session),
          ProfileScreen(session: _session),
        ],
      ),
    );
    if (wide) {
      return Scaffold(
        body: Row(
          children: [
            SafeArea(
              right: false,
              left: false,
              child: NavigationRail(
                selectedIndex: _tab,
                onDestinationSelected: _openTab,
                groupAlignment: -0.85,
                leading: const Padding(
                  padding: EdgeInsets.only(bottom: AppSpacing.md),
                  child: Icon(
                    Icons.account_balance_outlined,
                    color: AppColors.primary,
                  ),
                ),
                destinations: [
                  for (final t in _tabs)
                    NavigationRailDestination(
                      icon: Icon(t.icon),
                      selectedIcon: Icon(t.selectedIcon),
                      label: Text(t.label),
                    ),
                ],
              ),
            ),
            const VerticalDivider(width: 1),
            Expanded(child: pages),
          ],
        ),
      );
    }
    return Scaffold(
      body: pages,
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: NavigationBar(
          selectedIndex: _tab,
          onDestinationSelected: _openTab,
          destinations: [
            for (final t in _tabs)
              NavigationDestination(
                icon: Icon(t.icon),
                selectedIcon: Icon(t.selectedIcon),
                label: t.label,
              ),
          ],
        ),
      ),
    );
  }
}
