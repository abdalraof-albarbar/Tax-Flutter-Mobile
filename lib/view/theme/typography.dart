import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

const appFont = 'IBMPlexSansArabic';

/// The type scale. Arabic needs a taller line height than Latin text.
/// Sizes follow the phone's font-size setting (Text scales them).
class AppTypography {
  static const display = TextStyle(
    fontFamily: appFont,
    color: AppColors.text,
    fontSize: 28,
    fontWeight: FontWeight.w700,
    height: 1.2,
  );
  static const headline = TextStyle(
    fontFamily: appFont,
    color: AppColors.text,
    fontSize: 22,
    fontWeight: FontWeight.w700,
    height: 1.35,
  );
  static const titleLarge = TextStyle(
    fontFamily: appFont,
    color: AppColors.text,
    fontSize: 18,
    fontWeight: FontWeight.w700,
    height: 1.4,
  );
  static const titleMedium = TextStyle(
    fontFamily: appFont,
    color: AppColors.text,
    fontSize: 16,
    fontWeight: FontWeight.w600,
    height: 1.45,
  );
  static const titleSmall = TextStyle(
    fontFamily: appFont,
    color: AppColors.text,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: 1.45,
  );
  static const body = TextStyle(
    fontFamily: appFont,
    color: AppColors.text,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.55,
  );
  static const bodyMuted = TextStyle(
    fontFamily: appFont,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.55,
    color: AppColors.textMuted,
  );
  static const caption = TextStyle(
    fontFamily: appFont,
    fontSize: 12.5,
    fontWeight: FontWeight.w400,
    height: 1.5,
    color: AppColors.textMuted,
  );
  static const label = TextStyle(
    fontFamily: appFont,
    color: AppColors.text,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: 1.3,
  );
  static const labelSmall = TextStyle(
    fontFamily: appFont,
    color: AppColors.text,
    fontSize: 12,
    fontWeight: FontWeight.w600,
    height: 1.3,
  );

  static const textTheme = TextTheme(
    displaySmall: display,
    headlineSmall: headline,
    titleLarge: titleLarge,
    titleMedium: titleMedium,
    titleSmall: titleSmall,
    bodyLarge: TextStyle(fontFamily: appFont, fontSize: 15, height: 1.6),
    bodyMedium: body,
    bodySmall: caption,
    labelLarge: label,
    labelMedium: labelSmall,
    labelSmall: TextStyle(
      fontFamily: appFont,
      fontSize: 11.5,
      fontWeight: FontWeight.w500,
    ),
  );
}
