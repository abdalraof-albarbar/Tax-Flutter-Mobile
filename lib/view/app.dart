import 'package:material_ui/material_ui.dart';

import '../controllers/auth_controller.dart';
import 'change_password_screen.dart';
import 'main_shell.dart';
import 'login_screen.dart';
import 'splash/restore_screen.dart';
import 'theme.dart';

class InspectorApp extends StatelessWidget {
  const InspectorApp({super.key, required this.controller});
  final AuthController controller;

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    locale: const Locale('ar'),
    supportedLocales: const [Locale('ar')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    theme: buildAppTheme(),
    home: AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        if (controller.state == AuthState.configurationError) {
          return RestoreScreen(
            controller: controller,
            configurationError: controller.configurationError,
          );
        }
        if (controller.state == AuthState.restoring) {
          return RestoreScreen(controller: controller);
        }
        if (controller.state == AuthState.signedIn) {
          if (controller.user?.mustChangePassword == true) {
            return ChangePasswordScreen(controller: controller);
          }
          return MainShell(auth: controller);
        }
        return LoginScreen(controller: controller);
      },
    ),
  );
}
