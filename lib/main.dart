import 'package:material_ui/material_ui.dart';

import 'controllers/auth_controller.dart';
import 'services/api_client.dart';
import 'services/api_config.dart';
import 'services/auth_service.dart';
import 'services/token_storage.dart';
import 'view/app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  AuthController controller;
  try {
    const rawBaseUrl = String.fromEnvironment('API_BASE_URL');
    final config = ApiConfig(rawBaseUrl);
    final storage = SecureTokenStorage();
    controller = AuthController(AuthService(ApiClient(config), storage));
  } on FormatException catch (error) {
    controller = AuthController(null, configurationError: error.message);
  }
  runApp(InspectorApp(controller: controller));
  controller.restore();
}
