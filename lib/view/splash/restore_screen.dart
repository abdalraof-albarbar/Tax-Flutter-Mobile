import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../controllers/auth_controller.dart';
import '../theme.dart';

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
    final waiting = configurationError == null && controller.message == null;
    final failed = configurationError != null || controller.message != null;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.secondary,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.12),
                        ),
                      ),
                      child: const Icon(
                        Icons.account_balance_outlined,
                        color: AppColors.accent,
                        size: 36,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      'منظومة التفتيش الضريبي',
                      textAlign: TextAlign.center,
                      style: AppTypography.headline.copyWith(
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    if (waiting)
                      const SizedBox(
                        width: 160,
                        child: LinearProgressIndicator(
                          color: AppColors.accent,
                          backgroundColor: Color(0x1FFFFFFF),
                          borderRadius: BorderRadius.all(Radius.circular(4)),
                        ),
                      ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      configurationError ??
                          controller.message ??
                          'جارٍ التحقق من الجلسة...',
                      textAlign: TextAlign.center,
                      style: AppTypography.body.copyWith(
                        color: failed ? Colors.white : AppColors.onDarkMuted,
                      ),
                    ),
                    if (configurationError == null &&
                        controller.message != null) ...[
                      const SizedBox(height: AppSpacing.lg),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.accent,
                            foregroundColor: AppColors.secondary,
                          ),
                          onPressed: controller.restore,
                          icon: const Icon(Icons.refresh_rounded),
                          label: const Text('إعادة المحاولة'),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
