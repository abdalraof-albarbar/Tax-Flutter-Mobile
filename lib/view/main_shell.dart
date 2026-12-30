import 'package:material_ui/material_ui.dart';

import '../controllers/auth_controller.dart';
import '../controllers/session.dart';
import 'home_screen.dart';
import 'profile_screen.dart';
import 'reports_screen.dart';
import 'theme.dart';
import 'visits_screen.dart';
import 'widgets/app_bottom_nav_bar.dart';
import 'widgets/brand.dart';

/// The signed-in app: four tabs. Phones get the floating bottom bar,
/// tablets a navigation rail at the side.
class MainShell extends StatefulWidget {
  const MainShell({super.key, required this.auth});
  final AuthController auth;

  @override
  State<MainShell> createState() => _MainShellState();
}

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

  /// The tabs, with what waits for the inspector counted on the icons.
  List<AppNavItem> get _items => [
    const AppNavItem(
      label: 'الرئيسية',
      icon: Icons.home_outlined,
      selectedIcon: Icons.home_rounded,
    ),
    AppNavItem(
      label: 'المهام',
      icon: Icons.assignment_outlined,
      selectedIcon: Icons.assignment_rounded,
      count: _session.visits.newCount,
      countLabel: 'مهام جديدة',
    ),
    AppNavItem(
      label: 'المحاضر',
      icon: Icons.description_outlined,
      selectedIcon: Icons.description_rounded,
      count: _session.visits.needsCorrectionCount,
      countLabel: 'تحتاج تصحيح',
    ),
    const AppNavItem(
      label: 'حسابي',
      icon: Icons.person_outline_rounded,
      selectedIcon: Icons.person_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= AppBreakpoints.tablet;
    // Every tab stays alive: its scroll position, search and filter are kept.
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
            ListenableBuilder(
              listenable: _session.visits,
              builder: (context, _) => _rail(),
            ),
            const VerticalDivider(width: 1),
            Expanded(child: pages),
          ],
        ),
      );
    }
    final typing = MediaQuery.viewInsetsOf(context).bottom > 0;
    return Scaffold(
      // The lists continue under the floating bar.
      extendBody: true,
      body: pages,
      bottomNavigationBar: typing
          ? null
          : ListenableBuilder(
              listenable: _session.visits,
              builder: (context, _) => AppBottomNavBar(
                items: _items,
                selectedIndex: _tab,
                onSelected: _openTab,
              ),
            ),
    );
  }

  Widget _rail() => ColoredBox(
    color: AppColors.surface,
    child: SafeArea(
      right: false,
      left: false,
      child: NavigationRail(
        selectedIndex: _tab,
        onDestinationSelected: _openTab,
        groupAlignment: -0.85,
        scrollable: true,
        // No room for it on a phone held sideways.
        leading: MediaQuery.sizeOf(context).height < 480
            ? null
            : const Padding(
                padding: EdgeInsets.only(
                  top: AppSpacing.xs,
                  bottom: AppSpacing.md,
                ),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: AppRadius.control,
                    boxShadow: AppShadows.floating,
                  ),
                  child: AppEmblem(size: 44),
                ),
              ),
        destinations: [
          for (final item in _items)
            NavigationRailDestination(
              icon: NavIcon(item: item, selected: false),
              selectedIcon: NavIcon(item: item, selected: true),
              label: Text(item.label),
            ),
        ],
      ),
    ),
  );
}
