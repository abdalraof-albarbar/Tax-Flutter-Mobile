import 'package:material_ui/material_ui.dart';

import '../../controllers/auth_controller.dart';
import '../theme.dart';

class RestoreScreen extends StatelessWidget {
  const RestoreScreen({
    super.key,
    required this.controller,
    this.configurationError,
  });
  final AuthController controller;
  final String? configurationError;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 84,
                height: 84,
                decoration: BoxDecoration(
                  color: AppColors.tint(AppColors.primary),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.account_balance_outlined,
                  color: AppColors.primary,
                  size: 42,
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'منظومة التفتيش الضريبي',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              if (configurationError == null && controller.message == null) ...[
                const SizedBox(height: 8),
                const CircularProgressIndicator(),
                const SizedBox(height: 16),
              ],
              Text(
                configurationError ??
                    controller.message ??
                    'جارٍ التحقق من الجلسة...',
                textAlign: TextAlign.center,
                style: const TextStyle(height: 1.6),
              ),
              if (configurationError == null && controller.message != null) ...[
                const SizedBox(height: 18),
                SizedBox(
                  height: 48,
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: controller.restore,
                    child: const Text('إعادة المحاولة'),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    ),
  );
}
