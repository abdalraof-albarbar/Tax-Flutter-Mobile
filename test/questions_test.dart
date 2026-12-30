import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:tax_inspector_mobile/controllers/questions_controller.dart';
import 'package:tax_inspector_mobile/services/api_client.dart';
import 'package:tax_inspector_mobile/services/api_config.dart';
import 'package:tax_inspector_mobile/services/visit_service.dart';

import 'support/fakes.dart';

void main() {
  test('Visit loads both pages and saves only changed answers', () async {
    var writes = 0;
    final api = ApiClient(
      ApiConfig('https://example.test'),
      client: MockClient((r) async {
        expect(r.url.path, endsWith('/visits/7/questions'));
        if (r.method == 'GET') {
          final page = int.parse(r.url.queryParameters['page']!);
          return utf8Response(
            jsonEncode({
              'last_page': 2,
              'data': [
                {
                  'visit_question_id': page,
                  'text': 'سؤال',
                  'type': page == 1 ? 'yes_no' : 'number',
                  'answer': page == 1 ? 'no' : null,
                  'is_required': true,
                },
              ],
            }),
            200,
          );
        }
        expect(r.method, 'PATCH');
        expect(jsonDecode(r.body), {
          'answers': [
            {'visit_question_id': 2, 'answer': '12.5'},
          ],
        });
        writes++;
        return utf8Response('', 204);
      }),
    );
    final c = QuestionsController(
      VisitService(api, MemoryTokens('t')),
      7,
      () => fail('expired'),
    );
    expect(await c.run(), true);
    expect(c.items.length, 2);
    expect(c.value(c.items.first), 'no');
    c.change(c.items.last, '١٢٫٥');
    expect(await c.run(save: true), true);
    expect(writes, 1);
    expect(c.edits, isEmpty);
    c.dispose();
  });
}
