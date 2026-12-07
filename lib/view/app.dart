import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import '../controllers/auth_controller.dart';
import 'home_screen.dart';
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
          return HomeScreen(controller: controller, user: controller.user!);
        }
        return LoginScreen(controller: controller);
      },
    ),
  );
}
