import 'package:material_ui/material_ui.dart';
import '../../controllers/auth_controller.dart';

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
    final theme = Theme.of(context);
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: const Color(0xFFDFE7E9)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Image.asset(
                      'assets/images/field-welcome.png',
                      height: 180,
                      fit: BoxFit.contain,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'تفتيش',
                    style: theme.textTheme.headlineMedium?.copyWith(
                      color: const Color(0xFF006B65),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (configurationError == null &&
                      controller.message == null) ...[
                    const SizedBox(height: 8),
                    const CircularProgressIndicator(color: Color(0xFF006B65)),
                    const SizedBox(height: 16),
                  ],
                  Text(
                    configurationError ??
                        controller.message ??
                        'جارٍ التحقق من الجلسة...',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      height: 1.6,
                      color: Color(0xFF607078),
                    ),
                  ),
                  if (configurationError == null &&
                      controller.message != null) ...[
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
      ),
    );
  }
}
