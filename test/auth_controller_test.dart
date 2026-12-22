import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:tax_inspector_mobile/controllers/auth_controller.dart';
import 'package:tax_inspector_mobile/services/api_client.dart';
import 'package:tax_inspector_mobile/services/api_config.dart';
import 'package:tax_inspector_mobile/services/auth_service.dart';

import 'support/fakes.dart';

const user = {
  'id': 7,
  'name': 'مفتش تجريبي',
  'email': 'i@example.com',
  'role': 'inspector',
  'is_active': true,
  'must_change_password': false,
};
http.Response ok(Object body) => utf8Response(jsonEncode(body), 200);
AuthController controller(
  MemoryTokens tokens,
  Future<http.Response> Function(http.Request) handler,
) => AuthController(
  AuthService(
    ApiClient(ApiConfig('https://example.test'), client: MockClient(handler)),
    tokens,
  ),
);

void main() {
  test('restore without token signs out', () async {
    final tokens = MemoryTokens();
    final c = controller(tokens, (_) async => ok(user));
    await c.restore();
    expect(c.state, AuthState.signedOut);
  });
  test('restore 200 signs in', () async {
    final tokens = MemoryTokens('t');
    final c = controller(tokens, (_) async => ok(user));
    await c.restore();
    expect(c.user?.name, 'مفتش تجريبي');
    expect(c.state, AuthState.signedIn);
  });
  for (final status in [401, 403]) {
    test('restore $status removes token', () async {
      final tokens = MemoryTokens('t');
      final c = controller(
        tokens,
        (_) async => utf8Response('{"message":"denied"}', status),
      );
      await c.restore();
      expect(tokens.value, isNull);
      expect(c.state, AuthState.signedOut);
    });
  }
  test('restore network error keeps token and can retry', () async {
    final tokens = MemoryTokens('t');
    final c = controller(
      tokens,
      (_) async => throw http.ClientException('offline'),
    );
    await c.restore();
    expect(tokens.value, 't');
    expect(c.state, AuthState.restoring);
    expect(c.message, isNotNull);
  });
  test('login success and failure', () async {
    final tokens = MemoryTokens();
    final c = controller(
      tokens,
      (request) async => request.url.path.endsWith('/login')
          ? ok({'access_token': 't', 'user': user})
          : ok(user),
    );
    await c.login('i@example.com', 'pw');
    expect(c.state, AuthState.signedIn);
    expect(tokens.value, 't');
    final bad = controller(
      MemoryTokens(),
      (_) async => utf8Response('{"message":"Invalid"}', 401),
    );
    await bad.login('i@example.com', 'pw');
    expect(bad.state, AuthState.signedOut);
    expect(bad.message, 'البريد الإلكتروني أو كلمة المرور غير صحيحة.');
  });
  test(
    'logout success deletes token; offline logout keeps signed-in session',
    () async {
      final tokens = MemoryTokens('t');
      final c = controller(
        tokens,
        (request) async => request.url.path.endsWith('/me') ? ok(user) : ok({}),
      );
      await c.restore();
      await c.logout();
      expect(tokens.value, isNull);
      expect(c.state, AuthState.signedOut);
      final still = MemoryTokens('t');
      final online = controller(
        still,
        (request) async => request.url.path.endsWith('/me')
            ? ok(user)
            : throw http.ClientException('offline'),
      );
      await online.restore();
      await online.logout();
      expect(still.value, 't');
      expect(online.state, AuthState.signedIn);
    },
  );

  test('session refresh sends no request during logout', () async {
    final tokens = MemoryTokens('t');
    final logoutStarted = Completer<void>();
    final logoutResponse = Completer<http.Response>();
    var sessionRequests = 0;
    final c = controller(tokens, (request) async {
      if (request.url.path.endsWith('/logout')) {
        logoutStarted.complete();
        return logoutResponse.future;
      }
      sessionRequests++;
      return ok(user);
    });

    await c.restore();
    final logout = c.logout();
    await logoutStarted.future;
    await c.restore();
    logoutResponse.complete(ok({}));
    await logout;

    expect(sessionRequests, 1);
    expect(tokens.value, isNull);
    expect(c.state, AuthState.signedOut);
  });
}
