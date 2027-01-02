import 'package:flutter/foundation.dart';

import '../models/user.dart';
import '../services/api_exception.dart';
import '../services/auth_service.dart';

enum AuthState { restoring, signedOut, signedIn, configurationError }

class AuthController extends ChangeNotifier {
  AuthController(this.auth, {String? configurationError})
    : _configurationError = configurationError {
    _state = configurationError == null
        ? AuthState.restoring
        : AuthState.configurationError;
  }
  final AuthService? auth;
  final String? _configurationError;
  late AuthState _state;
  AuthState get state => _state;
  User? user;
  String? message;
  bool busy = false;
  String? get configurationError => _configurationError;

  Future<void> restore() async {
    if (_state == AuthState.configurationError || busy) return;
    message = null;
    _state = AuthState.restoring;
    notifyListeners();
    try {
      final token = await auth!.tokens.read();
      if (token == null || token.isEmpty) {
        _state = AuthState.signedOut;
      } else {
        user = await auth!.me(token);
        _state = AuthState.signedIn;
      }
    } on ApiException catch (error) {
      if (error.statusCode == 401 || error.statusCode == 403) {
        try {
          await auth!.clearToken();
          user = null;
          message = error.message;
          _state = AuthState.signedOut;
        } catch (storageError, stack) {
          debugPrint(
            'Could not clear rejected session token: $storageError\n$stack',
          );
          message = 'تعذر مسح الجلسة المحلية. أعد المحاولة.';
          _state = AuthState.restoring;
        }
      } else {
        message = error.message;
        _state = AuthState.restoring;
      }
    } catch (error, stack) {
      debugPrint('Session restore failed: $error\n$stack');
      message = 'تعذر استعادة الجلسة. أعد المحاولة.';
      _state = AuthState.restoring;
    }
    notifyListeners();
  }

  Future<void> login(String email, String password) async {
    busy = true;
    message = null;
    notifyListeners();
    try {
      final result = await auth!.login(email, password);
      user = result.user;
      _state = AuthState.signedIn;
    } on ApiException catch (error) {
      message = error.message;
      _state = AuthState.signedOut;
    } catch (error, stack) {
      debugPrint('Login failed unexpectedly: $error\n$stack');
      message = 'حدث خطأ غير متوقع أثناء تسجيل الدخول.';
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<void> changePassword(
    String currentPassword,
    String newPassword,
  ) async {
    final currentUser = user;
    if (_state != AuthState.signedIn ||
        busy ||
        currentUser == null ||
        !currentUser.mustChangePassword) {
      return;
    }
    busy = true;
    message = null;
    notifyListeners();
    try {
      await auth!.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
      user = User(
        id: currentUser.id,
        name: currentUser.name,
        email: currentUser.email,
        isActive: currentUser.isActive,
        mustChangePassword: false,
      );
    } on ApiException catch (error) {
      if (error.isUnauthorized) {
        await expireSession();
      } else {
        message = error.message;
      }
    } catch (_) {
      message = 'تعذر تغيير كلمة المرور. أعد المحاولة.';
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  /// Any request answered 401: the token is no longer valid on the server.
  Future<void> expireSession() async {
    if (_state != AuthState.signedIn) return;
    try {
      await auth!.clearToken();
    } catch (error, stack) {
      debugPrint('Could not clear expired token: $error\n$stack');
    }
    user = null;
    message = 'انتهت الجلسة. سجّل الدخول مرة أخرى.';
    _state = AuthState.signedOut;
    notifyListeners();
  }

  Future<void> logout() async {
    if (_state != AuthState.signedIn || busy) return;
    busy = true;
    message = null;
    notifyListeners();
    try {
      final token = await auth!.tokens.read();
      if (token == null || token.isEmpty) {
        await auth!.clearToken();
      } else {
        await auth!.logout(token);
      }
      user = null;
      _state = AuthState.signedOut;
    } on ApiException catch (error) {
      message = error.message;
    } catch (error, stack) {
      debugPrint('Logout failed unexpectedly: $error\n$stack');
      message = 'تعذر تسجيل الخروج حاليًا. أعد المحاولة.';
    } finally {
      busy = false;
      notifyListeners();
    }
  }
}
