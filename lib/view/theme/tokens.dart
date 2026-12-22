import 'package:material_ui/material_ui.dart';

/// Brand colors (same as the React dashboard). Screens use these names,
/// never hex values.
class AppColors {
  static const primary = Color(0xFF0F766E);
  static const primaryDark = Color(0xFF0B5C56);
  static const secondary = Color(0xFF102D38);
  static const accent = Color(0xFF14B8A6);
  static const background = Color(0xFFF4F7F9);
  static const surface = Color(0xFFFFFFFF);

  /// Quiet fill for skeletons, image placeholders and pressed rows.
  static const surfaceMuted = Color(0xFFEEF2F5);
  static const text = Color(0xFF0F172A);
  static const textMuted = Color(0xFF64748B);

  /// Muted text on the dark (secondary) header.
  static const onDarkMuted = Color(0xFFA7BEC4);
  static const border = Color(0xFFE2E8F0);
  static const success = Color(0xFF16A34A);
  static const warning = Color(0xFFD97706);
  static const danger = Color(0xFFDC2626);
  static const info = Color(0xFF2563EB);

  /// A light tint of [color] for icon backgrounds and badges.
  static Color tint(Color color) => color.withValues(alpha: 0.10);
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
  static const md = 12.0;
  static const lg = 16.0;
  static const pill = 999.0;

  static const card = BorderRadius.all(Radius.circular(md));
  static const control = BorderRadius.all(Radius.circular(md));
  static const sheet = BorderRadius.vertical(top: Radius.circular(20));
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
