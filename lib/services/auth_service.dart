import '../models/user.dart';
import 'api_client.dart';
import 'api_exception.dart';
import 'token_storage.dart';

class AuthService {
  AuthService(this.api, this.tokens);
  final ApiClient api;
  final TokenStorage tokens;

  Future<({String token, User user})> login(
    String email,
    String password,
  ) async {
    final data = await _loginRequest(email, password);
    if (data is! Map ||
        data['access_token'] is! String ||
        (data['access_token'] as String).isEmpty ||
        data['user'] is! Map) {
      throw const ApiException('استجابة تسجيل الدخول من الخادم غير صالحة.');
    }
    final user = _parseUser(data['user'] as Map);
    final token = data['access_token'] as String;
    await tokens.write(token);
    return (token: token, user: user);
  }

  Future<User> me(String token) async {
    try {
      final data = await api.request('GET', 'me', token: token);
      if (data is! Map) {
        throw const ApiException(
          'استجابة بيانات المستخدم من الخادم غير صالحة.',
        );
      }
      return _parseUser(data);
    } on ApiException catch (error) {
      if (error.statusCode == 401) {
        throw const ApiException(
          'انتهت الجلسة. سجّل الدخول مرة أخرى.',
          statusCode: 401,
        );
      }
      if (error.statusCode == 403) {
        throw const ApiException(
          'لا تملك صلاحية استخدام هذا التطبيق.',
          statusCode: 403,
        );
      }
      rethrow;
    }
  }

  Future<void> logout(String token) async {
    try {
      await api.request('POST', 'logout', token: token);
    } on ApiException catch (error) {
      if (error.statusCode != 401) rethrow;
    }
    await tokens.delete();
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final token = await tokens.read();
    if (token == null || token.isEmpty) {
      throw const ApiException('انتهت الجلسة.', statusCode: 401);
    }
    try {
      await api.request(
        'PUT',
        'me/password',
        token: token,
        body: {
          'current_password': currentPassword,
          'password': newPassword,
          'password_confirmation': newPassword,
        },
      );
    } on ApiException catch (error) {
      final message = switch (error.statusCode) {
        422 => 'تحقق من كلمة المرور الحالية وشروط كلمة المرور الجديدة.',
        429 => 'محاولات كثيرة. انتظر قليلًا ثم أعد المحاولة.',
        _ => error.inArabic().message,
      };
      throw ApiException(message, statusCode: error.statusCode);
    }
  }

  Future<void> clearToken() => tokens.delete();

  Future<dynamic> _loginRequest(String email, String password) async {
    try {
      return await api.request(
        'POST',
        'login',
        body: {'email': email, 'password': password},
      );
    } on ApiException catch (error) {
      throw ApiException(
        _loginMessage(error),
        statusCode: error.statusCode,
        retryAfterSeconds: error.retryAfterSeconds,
      );
    }
  }

  // The server answers in English; the inspector reads Arabic.
  String _loginMessage(ApiException error) {
    final wait = error.retryAfterSeconds;
    return switch ((error.statusCode, error.message)) {
      (401, _) => 'البريد الإلكتروني أو كلمة المرور غير صحيحة.',
      (403, 'Account disabled') => 'الحساب متوقف.',
      (403, 'Not allowed in this app') => 'هذا الحساب غير مخصص لهذا التطبيق.',
      (429, _) when wait != null =>
        'محاولات كثيرة. حاول مرة أخرى بعد $wait ثانية.',
      (429, _) => 'محاولات كثيرة. حاول مرة أخرى لاحقًا.',
      _ => error.message,
    };
  }

  User _parseUser(Map data) {
    try {
      return User.fromJson(Map<String, dynamic>.from(data));
    } on FormatException catch (error) {
      throw ApiException(error.message);
    }
  }
}
