import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import 'layout.dart';

/// The navy surface of the authority, with the fine line rosette that is
/// printed on official papers. Used by page headers and document heads.
class BrandSurface extends StatelessWidget {
  const BrandSurface({
    super.key,
    this.child,
    this.padding = EdgeInsets.zero,
    this.borderRadius = BorderRadius.zero,
    this.rosetteTop = 16,
  });
  final Widget? child;
  final EdgeInsetsGeometry padding;
  final BorderRadius borderRadius;

  /// Where the middle of the rosette is, from the top of the surface.
  final double rosetteTop;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: borderRadius,
    child: ColoredBox(
      color: AppColors.secondary,
      child: CustomPaint(
        painter: _RosettePainter(Directionality.of(context), rosetteTop),
        child: Padding(
          padding: padding,
          child: child ?? const SizedBox.expand(),
        ),
      ),
    ),
  );
}

/// Turned ellipses around one point at the far top corner.
class _RosettePainter extends CustomPainter {
  const _RosettePainter(this.direction, this.top);
  final TextDirection direction;
  final double top;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = Colors.white.withValues(alpha: 0.05);
    final x = direction == TextDirection.rtl ? 24.0 : size.width - 24;
    canvas
      ..clipRect(Offset.zero & size)
      ..translate(x, top);
    const turns = 18;
    for (var i = 0; i < turns; i++) {
      canvas
        ..drawOval(
          Rect.fromCenter(center: Offset.zero, width: 320, height: 130),
          paint,
        )
        ..rotate(math.pi / turns);
    }
  }

  @override
  bool shouldRepaint(_RosettePainter old) =>
      old.direction != direction || old.top != top;
}

/// The emblem of the authority on a white tile, for navy backgrounds.
class AppEmblem extends StatelessWidget {
  const AppEmblem({super.key, this.size = 60});
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(size * 0.28),
      ),
      padding: EdgeInsets.all(size * 0.12),
      child: Image.asset(
        'assets/branding/tax_authority_logo.png',
        fit: BoxFit.contain,
      ),
    ),
  );
}

/// A tab page with a navy header and a white card that sits on its edge
/// (home, account).
class BrandPage extends StatelessWidget {
  const BrandPage({
    super.key,
    required this.header,
    required this.card,
    required this.children,
    this.onRefresh,
  });
  final Widget header;
  final Widget card;
  final List<Widget> children;
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    final list = ListView(
      padding: EdgeInsets.zero,
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        HeaderWithCard(header: header, card: card),
        Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.page(context),
            AppSpacing.md,
            AppSpacing.page(context),
            AppSpacing.xl + MediaQuery.paddingOf(context).bottom,
          ),
          child: ContentWidth(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            ),
          ),
        ),
      ],
    );
    final statusBar = MediaQuery.paddingOf(context).top;
    return AnnotatedRegion(
      value: AppSystemBars.onBrand,
      child: Column(
        children: [
          // Stays behind the clock while the page scrolls. Its lines continue
          // into the header under it.
          SizedBox(
            width: double.infinity,
            height: statusBar,
            child: BrandSurface(rosetteTop: statusBar + 16),
          ),
          Expanded(
            child: onRefresh == null
                ? list
                : RefreshIndicator(onRefresh: onRefresh!, child: list),
          ),
        ],
      ),
    );
  }
}

/// A navy header whose lower edge passes behind [card].
class HeaderWithCard extends StatelessWidget {
  const HeaderWithCard({
    super.key,
    required this.header,
    required this.card,
    this.top = AppSpacing.md,
    this.overlap = 48,
    this.maxWidth = AppBreakpoints.content,
  });
  final Widget header;
  final Widget card;
  final double top;
  final double overlap;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Positioned.fill(
        bottom: overlap,
        child: const BrandSurface(borderRadius: AppRadius.header),
      ),
      Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.page(context),
          top,
          AppSpacing.page(context),
          0,
        ),
        child: ContentWidth(
          maxWidth: maxWidth,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              header,
              const SizedBox(height: AppSpacing.lg),
              card,
            ],
          ),
        ),
      ),
    ],
  );
}
