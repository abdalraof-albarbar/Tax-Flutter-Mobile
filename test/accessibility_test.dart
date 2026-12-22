import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tax_inspector_mobile/controllers/location_controller.dart';
import 'package:tax_inspector_mobile/services/location_service.dart';
import 'package:tax_inspector_mobile/view/theme.dart';
import 'package:tax_inspector_mobile/view/widgets/location_card.dart';
import 'package:tax_inspector_mobile/view/widgets/state_views.dart';

class GpsOff extends LocationService {
  @override
  Future<LocationReadiness> readiness({bool askPermission = false}) async =>
      LocationReadiness.serviceOff;
}

/// WCAG contrast ratio of two opaque colors.
double contrast(Color a, Color b) {
  final x = a.computeLuminance() + 0.05;
  final y = b.computeLuminance() + 0.05;
  return x > y ? x / y : y / x;
}

Future<void> show(WidgetTester tester, Widget child) => tester.pumpWidget(
  MaterialApp(
    theme: buildAppTheme(),
    home: Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(body: Center(child: child)),
    ),
  ),
);

void main() {
  const minText = 4.5;
  const minBoundary = 3.0;
  const statusColors = {
    'primary': AppColors.primary,
    'success': AppColors.success,
    'warning': AppColors.warning,
    'danger': AppColors.danger,
    'info': AppColors.info,
    'textMuted': AppColors.textMuted,
  };

  for (final MapEntry(key: name, value: color) in statusColors.entries) {
    test('$name text is readable on every light surface', () {
      for (final surface in [AppColors.surface, AppColors.background]) {
        final badge = Color.alphaBlend(AppColors.tint(color), surface);
        expect(contrast(color, surface), greaterThanOrEqualTo(minText));
        expect(contrast(color, badge), greaterThanOrEqualTo(minText));
      }
      expect(
        contrast(color, AppColors.surfaceMuted),
        greaterThanOrEqualTo(minText),
      );
    });
  }

  test('text on the blue cards and navy messages is readable', () {
    for (final surface in [AppColors.primary, AppColors.secondary]) {
      for (final color in [
        Colors.white,
        AppColors.onDarkMuted,
        AppColors.onDarkWarning,
        AppColors.accent,
      ]) {
        expect(contrast(color, surface), greaterThanOrEqualTo(minText));
      }
    }
    // The stage pill on the blue card.
    expect(
      contrast(AppColors.primary, AppColors.onDarkMuted),
      greaterThanOrEqualTo(minText),
    );
  });

  test('field borders are visible', () {
    final border = buildAppTheme().inputDecorationTheme.enabledBorder!;
    for (final surface in [AppColors.surface, AppColors.background]) {
      expect(
        contrast(border.borderSide.color, surface),
        greaterThanOrEqualTo(minBoundary),
      );
    }
  });

  testWidgets('the GPS pill is readable and easy to tap', (tester) async {
    final semantics = tester.ensureSemantics();
    final location = LocationController(GpsOff());
    await location.check();
    await show(tester, LocationPill(location: location));
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));

    final color = tester
        .widget<Text>(find.text('الموقع غير مفعّل'))
        .style!
        .color!;
    expect(
      contrast(color, AppColors.tintOnWhite(color)),
      greaterThanOrEqualTo(minText),
    );
    semantics.dispose();
  });

  testWidgets('banner actions and icon buttons are easy to tap', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await show(
      tester,
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          InfoBanner(text: 'تنبيه', actionLabel: 'تفعيل', onAction: () {}),
          IconButton(
            tooltip: 'إزالة',
            onPressed: () {},
            icon: const Icon(Icons.close_rounded),
          ),
        ],
      ),
    );
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    semantics.dispose();
  });
}
