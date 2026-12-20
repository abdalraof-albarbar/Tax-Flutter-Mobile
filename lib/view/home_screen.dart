import 'package:material_ui/material_ui.dart';

import '../controllers/auth_controller.dart';
import '../models/user.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.controller, required this.user});
  final AuthController controller;
  final User user;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('حساب المفتش')),
    body: Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                user.name,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                user.email,
                textDirection: TextDirection.ltr,
                textAlign: TextAlign.center,
              ),
              if (user.mustChangePassword) ...[
                const SizedBox(height: 20),
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text(
                      'يجب تغيير كلمة المرور. تواصل مع المسؤول لإتمام ذلك.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ],
              if (controller.message != null) ...[
                const SizedBox(height: 16),
                Text(
                  controller.message!,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
              const SizedBox(height: 24),
              SizedBox(
                height: 48,
                child: FilledButton.tonal(
                  onPressed: controller.busy ? null : controller.logout,
                  child: controller.busy
                      ? const CircularProgressIndicator()
                      : const Text('تسجيل الخروج'),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
