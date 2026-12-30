import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// Space at each side of a page. On wide screens the content keeps a
/// readable width in the middle while the list still scrolls edge to edge.
double pageSide(
  BuildContext context, {
  double maxWidth = AppBreakpoints.content,
}) {
  final width = MediaQuery.sizeOf(context).width;
  return math.max(AppSpacing.page(context), (width - maxWidth) / 2);
}

/// Padding of a scrolling page. The end of the page stays above the floating
/// navigation bar and the phone's own bar.
EdgeInsets pagePadding(
  BuildContext context, {
  double top = AppSpacing.md,
  double bottom = AppSpacing.xl,
  double maxWidth = AppBreakpoints.content,
}) {
  final side = pageSide(context, maxWidth: maxWidth);
  final inset = MediaQuery.paddingOf(context).bottom;
  return EdgeInsets.fromLTRB(side, top, side, bottom + inset);
}

/// Keeps a block of content at a readable width in the middle.
class ContentWidth extends StatelessWidget {
  const ContentWidth({
    super.key,
    required this.child,
    this.maxWidth = AppBreakpoints.content,
  });
  final Widget child;
  final double maxWidth;

  @override
  // heightFactor 1: only as tall as the content (a plain Center would fill
  // a bottom bar up to the whole screen).
  Widget build(BuildContext context) => Center(
    heightFactor: 1,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: child,
    ),
  );
}

/// The bar at the bottom of a screen that holds its main action.
class BottomActionBar extends StatelessWidget {
  const BottomActionBar({super.key, required this.child, this.note});
  final Widget child;

  /// A short line above the button (why it is disabled, for example).
  final Widget? note;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      color: AppColors.surface,
      borderRadius: AppRadius.sheet,
      boxShadow: AppShadows.bar,
    ),
    child: SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.page(context),
          vertical: AppSpacing.md,
        ),
        child: ContentWidth(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AnimatedSize(
                duration: AppMotion.of(context, AppMotion.normal),
                curve: AppMotion.curve,
                child: note == null
                    ? const SizedBox(width: double.infinity)
                    : Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                        child: note,
                      ),
              ),
              child,
            ],
          ),
        ),
      ),
    ),
  );
}

/// Fades its child in when the value of [switchKey] changes: used to move
/// between loading, content and error without a hard cut.
class FadeSwitcher extends StatelessWidget {
  const FadeSwitcher({super.key, required this.switchKey, required this.child});
  final Object switchKey;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: AppMotion.of(context, AppMotion.normal),
    switchInCurve: AppMotion.curve,
    switchOutCurve: AppMotion.curve,
    layoutBuilder: (current, previous) => Stack(
      alignment: AlignmentDirectional.topStart,
      children: [...previous, ?current],
    ),
    child: KeyedSubtree(key: ValueKey(switchKey), child: child),
  );
}
