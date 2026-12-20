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
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (configurationError == null && controller.message == null) ...[
              const CircularProgressIndicator(),
              const SizedBox(height: 20),
            ],
            Text(
              configurationError ??
                  controller.message ??
                  'جارٍ التحقق من الجلسة…',
              textAlign: TextAlign.center,
            ),
            if (controller.message != null) ...[
              const SizedBox(height: 16),
              SizedBox(
                height: 48,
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
  );
}
