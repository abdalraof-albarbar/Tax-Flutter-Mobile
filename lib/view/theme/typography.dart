import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

/// IBM Plex Sans Arabic, bundled in assets/fonts so it works offline.
/// Weights: 400 reading, 500 quiet labels, 600 titles and buttons, 700 names
/// and numbers.
const appFont = 'IBMPlexSansArabic';

/// The type scale. Arabic needs a taller line height than Latin text.
/// Sizes follow the phone's font-size setting (Text scales them).
class AppTypography {
  static const display = TextStyle(
    fontFamily: appFont,
    leadingDistribution: TextLeadingDistribution.even,
    color: AppColors.text,
    fontSize: 28,
    fontWeight: FontWeight.w700,
    height: 1.35,
  );
  static const headline = TextStyle(
    fontFamily: appFont,
    leadingDistribution: TextLeadingDistribution.even,
    color: AppColors.text,
    fontSize: 22,
    fontWeight: FontWeight.w700,
    height: 1.4,
  );
  static const titleLarge = TextStyle(
    fontFamily: appFont,
    leadingDistribution: TextLeadingDistribution.even,
    color: AppColors.text,
    fontSize: 18,
    fontWeight: FontWeight.w600,
    height: 1.45,
  );
  static const titleMedium = TextStyle(
    fontFamily: appFont,
    leadingDistribution: TextLeadingDistribution.even,
    color: AppColors.text,
    fontSize: 16,
    fontWeight: FontWeight.w600,
    height: 1.5,
  );
  static const titleSmall = TextStyle(
    fontFamily: appFont,
    leadingDistribution: TextLeadingDistribution.even,
    color: AppColors.text,
    fontSize: 15,
    fontWeight: FontWeight.w600,
    height: 1.5,
  );
  static const body = TextStyle(
    fontFamily: appFont,
    leadingDistribution: TextLeadingDistribution.even,
    color: AppColors.text,
    fontSize: 15,
    fontWeight: FontWeight.w400,
    height: 1.65,
  );
  static const bodyMuted = TextStyle(
    fontFamily: appFont,
    leadingDistribution: TextLeadingDistribution.even,
    fontSize: 15,
    fontWeight: FontWeight.w400,
    height: 1.65,
    color: AppColors.textMuted,
  );
  static const caption = TextStyle(
    fontFamily: appFont,
    leadingDistribution: TextLeadingDistribution.even,
    fontSize: 13,
    fontWeight: FontWeight.w400,
    height: 1.6,
    color: AppColors.textMuted,
  );

  /// Buttons and field labels.
  static const label = TextStyle(
    fontFamily: appFont,
    leadingDistribution: TextLeadingDistribution.even,
    color: AppColors.text,
    fontSize: 15,
    fontWeight: FontWeight.w600,
    height: 1.35,
  );

  /// Badges, chips and pills.
  static const labelSmall = TextStyle(
    fontFamily: appFont,
    leadingDistribution: TextLeadingDistribution.even,
    color: AppColors.text,
    fontSize: 13,
    fontWeight: FontWeight.w500,
    height: 1.35,
  );

  /// Names under the navigation icons.
  static const navLabel = TextStyle(
    fontFamily: appFont,
    leadingDistribution: TextLeadingDistribution.even,
    color: AppColors.textMuted,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    height: 1.35,
  );

  static const textTheme = TextTheme(
    displaySmall: display,
    headlineSmall: headline,
    titleLarge: titleLarge,
    titleMedium: titleMedium,
    titleSmall: titleSmall,
    // The text inside fields.
    bodyLarge: TextStyle(fontFamily: appFont, fontSize: 16, height: 1.5),
    bodyMedium: body,
    bodySmall: caption,
    labelLarge: label,
    labelMedium: labelSmall,
    labelSmall: navLabel,
  );
}
