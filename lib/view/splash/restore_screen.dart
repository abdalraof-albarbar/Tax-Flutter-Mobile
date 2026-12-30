import 'package:material_ui/material_ui.dart';

import '../../controllers/auth_controller.dart';
import '../theme.dart';
import '../widgets/brand.dart';

/// Shown while the saved session is checked, or when the app is not
/// configured / the check failed.
class RestoreScreen extends StatelessWidget {
  const RestoreScreen({
    super.key,
    required this.controller,
    this.configurationError,
  });
  final AuthController controller;
  final String? configurationError;

  @override
  Widget build(BuildContext context) {
    final problem = configurationError ?? controller.message;
    return AnnotatedRegion(
      value: AppSystemBars.onBrand.copyWith(
        systemNavigationBarColor: AppColors.secondary,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: AppColors.secondary,
        body: BrandSurface(
          child: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const AppEmblem(size: 80),
                      const SizedBox(height: AppSpacing.xl),
                      Text(
                        'منظومة التفتيش الضريبي',
                        textAlign: TextAlign.center,
                        style: AppTypography.headline.copyWith(
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        'مصلحة الضرائب',
                        style: AppTypography.body.copyWith(
                          color: AppColors.onDarkMuted,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xxl),
                      if (problem == null) ...[
                        const SizedBox(
                          width: 120,
                          child: LinearProgressIndicator(
                            minHeight: 3,
                            color: AppColors.accent,
                            backgroundColor: Color(0x1FFFFFFF),
                            borderRadius: BorderRadius.all(Radius.circular(4)),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                      ],
                      Text(
                        problem ?? 'جارٍ التحقق من الجلسة...',
                        textAlign: TextAlign.center,
                        style: AppTypography.body.copyWith(
                          color: problem == null
                              ? AppColors.onDarkMuted
                              : Colors.white,
                        ),
                      ),
                      if (configurationError == null &&
                          controller.message != null) ...[
                        const SizedBox(height: AppSpacing.lg),
                        _retryButton(),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// White, because the main button color is too close to the navy page.
  Widget _retryButton() => SizedBox(
    width: double.infinity,
    child: FilledButton.icon(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.primary,
      ),
      onPressed: controller.restore,
      icon: const Icon(Icons.refresh_rounded),
      label: const Text('إعادة المحاولة'),
    ),
  );
}
