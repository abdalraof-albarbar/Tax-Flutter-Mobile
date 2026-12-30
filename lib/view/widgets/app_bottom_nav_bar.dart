import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import 'layout.dart';

/// One tab: its name, its two icons and how many things wait inside it.
class AppNavItem {
  const AppNavItem({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    this.count = 0,
    this.countLabel = '',
  });
  final String label;
  final IconData icon;
  final IconData selectedIcon;

  /// Shown on the icon. Zero shows nothing.
  final int count;

  /// What [count] counts, for screen readers ("مهام جديدة").
  final String countLabel;
}

/// The floating bar at the bottom of the phone. A soft highlight slides to
/// the selected tab.
class AppBottomNavBar extends StatelessWidget {
  const AppBottomNavBar({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
  });
  final List<AppNavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  static const _height = 64.0;
  static const _inset = 6.0;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    // The list under the bar fades out instead of being cut.
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          AppColors.background.withValues(alpha: 0),
          AppColors.background,
        ],
        stops: const [0, 0.6],
      ),
    ),
    child: SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.xs,
        AppSpacing.md,
        AppSpacing.sm,
      ),
      // The bar has a fixed height: its text grows only a little.
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.2,
        child: ContentWidth(maxWidth: 480, child: _bar(context)),
      ),
    ),
  );

  Widget _bar(BuildContext context) => Container(
    height: _height,
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.xl - AppSpacing.xxs),
      border: Border.all(color: AppColors.border),
      boxShadow: AppShadows.floating,
    ),
    child: Material(
      type: MaterialType.transparency,
      child: Padding(
        padding: const EdgeInsets.all(_inset),
        child: Stack(
          children: [
            Positioned.fill(child: _highlight(context)),
            Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, item) in items.indexed)
                  Expanded(
                    child: _NavButton(
                      item: item,
                      selected: i == selectedIndex,
                      onTap: () => onSelected(i),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    ),
  );

  Widget _highlight(BuildContext context) => AnimatedAlign(
    // -1 is the first tab and 1 the last, in the reading direction.
    alignment: AlignmentDirectional(
      -1 + 2 * selectedIndex / (items.length - 1),
      0,
    ),
    duration: AppMotion.of(context, AppMotion.slow),
    curve: AppMotion.curve,
    child: FractionallySizedBox(
      widthFactor: 1 / items.length,
      heightFactor: 1,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.tint(AppColors.primary),
          borderRadius: BorderRadius.circular(18),
        ),
      ),
    ),
  );
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.item,
    required this.selected,
    required this.onTap,
  });
  final AppNavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.primary : AppColors.textMuted;
    final duration = AppMotion.of(context, AppMotion.normal);
    return Semantics(
      button: true,
      selected: selected,
      label: item.count == 0
          ? item.label
          : '${item.label}، ${item.countLabel}: ${item.count}',
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            NavIcon(item: item, selected: selected, color: color),
            const SizedBox(height: 2),
            AnimatedDefaultTextStyle(
              duration: duration,
              style: AppTypography.navLabel.copyWith(
                color: color,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(item.label, maxLines: 1),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The icon of a tab, outlined or filled, with its count.
class NavIcon extends StatelessWidget {
  const NavIcon({
    super.key,
    required this.item,
    required this.selected,
    this.color,
  });
  final AppNavItem item;
  final bool selected;
  final Color? color;

  @override
  Widget build(BuildContext context) => Badge.count(
    count: item.count,
    isLabelVisible: item.count > 0,
    // Beside the icon, so the icon can still be recognized.
    offset: Directionality.of(context) == TextDirection.rtl
        ? const Offset(-10, -4)
        : const Offset(10, -4),
    child: AnimatedSwitcher(
      duration: AppMotion.of(context, AppMotion.normal),
      child: Icon(
        selected ? item.selectedIcon : item.icon,
        key: ValueKey(selected),
        color: color,
        size: AppIconSize.lg,
      ),
    ),
  );
}
