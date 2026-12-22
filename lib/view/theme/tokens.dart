import 'package:material_ui/material_ui.dart';

/// Brand colors: shades of blue, from the "Government Portal" palette of the
/// ui-ux-pro-max skill. Screens use these names, never hex values.
/// Every text color is at least 4.5:1 on the surfaces it is used on, so it
/// can be read outdoors (checked in test/accessibility_test.dart).
class AppColors {
  static const primary = Color(0xFF1E40AF);

  /// Navy, for small dark surfaces such as messages and tooltips.
  static const secondary = Color(0xFF172554);

  /// Light blue details on [primary] and [secondary].
  static const accent = Color(0xFF93C5FD);
  static const background = Color(0xFFEFF6FF);
  static const surface = Color(0xFFFFFFFF);

  /// Quiet fill for skeletons, image placeholders and disabled buttons.
  static const surfaceMuted = Color(0xFFE1ECFA);
  static const text = Color(0xFF0F1E45);
  static const textMuted = Color(0xFF475569);

  /// Muted and warning text on [primary] and [secondary].
  static const onDarkMuted = Color(0xFFDBEAFE);
  static const onDarkWarning = Color(0xFFFBBF24);

  /// Quiet lines around cards and between rows.
  static const border = Color(0xFFD3E3FA);

  /// Border of text fields: visible enough (3:1) to show where to tap.
  static const inputBorder = Color(0xFF6B84AD);

  /// "Ready" and "accepted" are blue too; amber means waiting or a warning,
  /// red a problem.
  static const success = Color(0xFF0A5FC2);
  static const info = Color(0xFF1D4ED8);
  static const warning = Color(0xFFA34A08);
  static const danger = Color(0xFFB91C1C);

  /// A light tint of [color] for icon backgrounds and badges.
  static Color tint(Color color) => color.withValues(alpha: 0.08);

  /// The same tint on white, for pills and banners placed directly on the
  /// blue page [background], where a see-through tint looks gray.
  static Color tintOnWhite(Color color) =>
      Color.alphaBlend(tint(color), surface);
}

/// The spacing scale. Every gap and padding is one of these values.
class AppSpacing {
  static const xxs = 4.0;
  static const xs = 8.0;
  static const sm = 12.0;
  static const md = 16.0;
  static const lg = 20.0;
  static const xl = 24.0;
  static const xxl = 32.0;
  static const xxxl = 40.0;

  /// Side padding of a page: wider on tablets.
  static double page(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= AppBreakpoints.tablet ? xl : md;
}

class AppRadius {
  static const sm = 8.0;
  static const md = 14.0;
  static const lg = 18.0;
  static const pill = 999.0;

  static const card = BorderRadius.all(Radius.circular(lg));
  static const control = BorderRadius.all(Radius.circular(md));
  static const sheet = BorderRadius.vertical(top: Radius.circular(28));
}

/// Cards are flat with a thin border. Shadows are kept for things that float
/// above other content (map overlays, the bottom action bar).
class AppShadows {
  static const floating = [
    BoxShadow(color: Color(0x140F172A), blurRadius: 16, offset: Offset(0, 4)),
  ];
  static const bar = [
    BoxShadow(color: Color(0x0D0F172A), blurRadius: 12, offset: Offset(0, -2)),
  ];
}

/// Short, calm motion. Durations drop to zero when the phone asks for
/// reduced motion.
class AppMotion {
  static const fast = Duration(milliseconds: 150);
  static const normal = Duration(milliseconds: 220);
  static const slow = Duration(milliseconds: 300);
  static const curve = Curves.easeOutCubic;

  static Duration of(BuildContext context, Duration duration) =>
      MediaQuery.disableAnimationsOf(context) ? Duration.zero : duration;
}

class AppBreakpoints {
  /// From here the app uses a side navigation rail and two-column layouts.
  static const tablet = 720.0;

  /// Readable width of a single column of content.
  static const content = 760.0;
}

/// Standard icon sizes.
class AppIconSize {
  static const sm = 16.0;
  static const md = 20.0;
  static const lg = 24.0;
}

/// The white card shape used by every content block: flat, 1px border.
BoxDecoration cardDecoration({Color? color, Color? border}) => BoxDecoration(
  color: color ?? AppColors.surface,
  borderRadius: AppRadius.card,
  border: Border.all(color: border ?? AppColors.border),
);
