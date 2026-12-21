import 'package:material_ui/material_ui.dart';

import '../controllers/auth_controller.dart';
import '../controllers/session.dart';
import 'home_screen.dart';
import 'profile_screen.dart';
import 'reports_screen.dart';
import 'visits_screen.dart';

/// The signed-in app: four tabs with a bottom navigation bar.
class MainShell extends StatefulWidget {
  const MainShell({super.key, required this.auth});
  final AuthController auth;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> with WidgetsBindingObserver {
  late final Session _session;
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
    _session.dispose();
    super.dispose();
  }

  void _openTab(int index) => setState(() => _tab = index);

  @override
  Widget build(BuildContext context) => Scaffold(
    body: IndexedStack(
      index: _tab,
      children: [
        HomeScreen(session: _session, onOpenTab: _openTab),
        VisitsScreen(session: _session),
        ReportsScreen(session: _session),
        ProfileScreen(session: _session),
      ],
    ),
    bottomNavigationBar: DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
      ),
      child: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: _openTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'الرئيسية',
          ),
          NavigationDestination(
            icon: Icon(Icons.assignment_outlined),
            selectedIcon: Icon(Icons.assignment),
            label: 'المهام',
          ),
          NavigationDestination(
            icon: Icon(Icons.description_outlined),
            selectedIcon: Icon(Icons.description),
            label: 'المحاضر',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'حسابي',
          ),
        ],
      ),
    ),
  );
}
