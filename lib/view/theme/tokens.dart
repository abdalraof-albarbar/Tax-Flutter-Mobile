import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// The palette: navy and blue on a cool gray page, with a small brass detail
/// on dark surfaces. Screens use these names, never hex values.
/// Every text color is at least 4.5:1 on the surfaces it is used on, so it
/// can be read outdoors (checked in test/accessibility_test.dart).
class AppColors {
  /// Buttons, links and the selected tab.
  static const primary = Color(0xFF0F4C81);

  /// Navy: the page headers, messages and tooltips.
  static const secondary = Color(0xFF0B2545);

  /// Brass details on [primary] and [secondary]. Never on white.
  static const accent = Color(0xFFE2C07A);
  static const background = Color(0xFFF4F6F9);
  static const surface = Color(0xFFFFFFFF);

  /// Quiet fill for skeletons, image placeholders and disabled buttons.
  static const surfaceMuted = Color(0xFFEBEFF4);
  static const text = Color(0xFF0F1B2D);
  static const textMuted = Color(0xFF546173);

  /// Muted and warning text on [primary] and [secondary].
  static const onDarkMuted = Color(0xFFC9D6E6);
  static const onDarkWarning = Color(0xFFFBBF24);

  /// Quiet lines around cards and between rows.
  static const border = Color(0xFFE3E8EF);

  /// Border of text fields: visible enough (3:1) to show where to tap.
  static const inputBorder = Color(0xFF7F8DA1);

  /// Green is done or ready, blue in progress, amber waiting or a warning,
  /// red a problem.
  static const success = Color(0xFF0A6B4A);
  static const info = Color(0xFF1F63C6);
  static const warning = Color(0xFF8F5200);
  static const danger = Color(0xFFB3261E);

  /// A light tint of [color] for icon backgrounds and badges.
  static Color tint(Color color) => color.withValues(alpha: 0.08);

  /// The same tint on white, for pills and banners that are not on a card.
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
  static const sm = 10.0;
  static const md = 14.0;
  static const lg = 20.0;
  static const xl = 28.0;
  static const pill = 999.0;

  static const card = BorderRadius.all(Radius.circular(lg));
  static const control = BorderRadius.all(Radius.circular(md));

  /// Things attached to the bottom of the screen (sheets, action bars).
  static const sheet = BorderRadius.vertical(top: Radius.circular(xl));

  /// The navy header at the top of a page.
  static const header = BorderRadius.vertical(bottom: Radius.circular(xl));
}

/// Soft navy shadows: a card barely lifts, floating things a little more.
class AppShadows {
  static const card = [
    BoxShadow(color: Color(0x0A0B2545), blurRadius: 16, offset: Offset(0, 4)),
  ];
  static const floating = [
    BoxShadow(color: Color(0x1F0B2545), blurRadius: 24, offset: Offset(0, 8)),
  ];
  static const bar = [
    BoxShadow(color: Color(0x120B2545), blurRadius: 20, offset: Offset(0, -4)),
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

/// Colors of the phone's status and navigation bars.
class AppSystemBars {
  /// Dark icons, for light pages.
  static const light = SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    statusBarBrightness: Brightness.light,
    systemNavigationBarColor: AppColors.background,
    systemNavigationBarIconBrightness: Brightness.dark,
  );

  /// White icons over a navy header; the bottom of the page is still light.
  static const onBrand = SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    statusBarBrightness: Brightness.dark,
    systemNavigationBarColor: AppColors.background,
    systemNavigationBarIconBrightness: Brightness.dark,
  );
}

/// The white card shape used by every content block.
BoxDecoration cardDecoration({Color? color, Color? border}) => BoxDecoration(
  color: color ?? AppColors.surface,
  borderRadius: AppRadius.card,
  border: Border.all(color: border ?? AppColors.border),
  boxShadow: AppShadows.card,
);
