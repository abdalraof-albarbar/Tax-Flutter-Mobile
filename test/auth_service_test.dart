import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:tax_inspector_mobile/services/api_client.dart';
import 'package:tax_inspector_mobile/services/api_config.dart';
import 'package:tax_inspector_mobile/services/api_exception.dart';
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
http.Response response(
  int status,
  Object body, [
  Map<String, String> headers = const {},
]) => http.Response.bytes(
  utf8.encode(jsonEncode(body)),
  status,
  headers: headers,
);

void main() {
  final config = ApiConfig('https://example.test');

  test('login saves token and sends JSON headers and credentials', () async {
    late http.Request captured;
    final client = MockClient((request) async {
      captured = request;
      return response(200, {
        'access_token': 'secret-token',
        'token_type': 'Bearer',
        'user': user,
      });
    });
    final tokens = MemoryTokens();
    final auth = AuthService(ApiClient(config, client: client), tokens);
    final result = await auth.login('i@example.com', 'pw');
    expect(result.user.email, 'i@example.com');
    expect(tokens.value, 'secret-token');
    expect(captured.url.path, '/api/flutter/login');
    expect(captured.headers['accept'], 'application/json');
    expect(captured.headers['content-type'], 'application/json');
    expect(jsonDecode(captured.body), {
      'email': 'i@example.com',
      'password': 'pw',
    });
  });

  for (final entry in <int, Map<String, Object>>{
    401: {'message': 'Invalid login credentials'},
    403: {'message': 'Account disabled'},
    422: {
      'message': 'Invalid input',
      'errors': {
        'email': ['Required'],
      },
    },
    429: {'message': 'Too Many Attempts.'},
    500: {'message': 'Server error'},
  }.entries) {
    test('login maps ${entry.key} errors', () async {
      final auth = AuthService(
        ApiClient(
          config,
          client: MockClient(
            (_) async => response(
              entry.key,
              entry.value,
              entry.key == 429 ? {'retry-after': '30'} : const {},
            ),
          ),
        ),
        MemoryTokens(),
      );
      await expectLater(
        auth.login('i@example.com', 'pw'),
        throwsA(
          isA<ApiException>().having((e) => e.statusCode, 'status', entry.key),
        ),
      );
    });
  }

  test(
    '429 captures Retry-After and malformed success body fails clearly',
    () async {
      final rateLimited = AuthService(
        ApiClient(
          config,
          client: MockClient(
            (_) async => response(
              429,
              {'message': 'Too Many Attempts.'},
              {'retry-after': '30'},
            ),
          ),
        ),
        MemoryTokens(),
      );
      await expectLater(
        rateLimited.login('i@example.com', 'pw'),
        throwsA(
          isA<ApiException>().having(
            (e) => e.retryAfterSeconds,
            'retry delay',
            30,
          ),
        ),
      );
      final malformed = AuthService(
        ApiClient(
          config,
          client: MockClient(
            (_) async => response(200, {
              'access_token': 'x',
              'user': {'id': 1},
            }),
          ),
        ),
        MemoryTokens(),
      );
      await expectLater(
        malformed.login('i@example.com', 'pw'),
        throwsA(isA<ApiException>()),
      );
    },
  );

  for (final (status, serverMessage, shown) in const [
    (
      401,
      'Invalid login credentials',
      'البريد الإلكتروني أو كلمة المرور غير صحيحة.',
    ),
    (403, 'Account disabled', 'الحساب متوقف.'),
    (403, 'Not allowed in this app', 'هذا الحساب غير مخصص لهذا التطبيق.'),
    (429, 'Too Many Attempts.', 'محاولات كثيرة. حاول مرة أخرى بعد 30 ثانية.'),
  ]) {
    test('login shows Arabic message for $status $serverMessage', () async {
      final auth = AuthService(
        ApiClient(
          config,
          client: MockClient(
            (_) async => response(
              status,
              {'message': serverMessage},
              {'retry-after': '30'},
            ),
          ),
        ),
        MemoryTokens(),
      );
      await expectLater(
        auth.login('i@example.com', 'pw'),
        throwsA(isA<ApiException>().having((e) => e.message, 'message', shown)),
      );
    });
  }
}
