import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:tax_inspector_mobile/services/token_storage.dart';

class MemoryTokens implements TokenStorage {
  MemoryTokens([this.value]);
  String? value;
  @override
  Future<String?> read() async => value;
  @override
  Future<void> write(String token) async {
    value = token;
  }

  @override
  Future<void> delete() async {
    value = null;
  }
}

/// The server sends JSON as UTF-8 bytes; mocks must do the same for Arabic.
http.Response utf8Response(String body, int status) =>
    http.Response.bytes(utf8.encode(body), status);
