class VisitQuestion {
  final int id;
  final String text, type;
  final bool mandatory;
  final List<String> options;
  final String answer;
  VisitQuestion.fromJson(Map json)
    : id = json['visit_question_id'] as int,
      text = json['text'] as String,
      type = json['type'] as String,
      mandatory = json['is_required'] as bool,
      options = json['type'] == 'yes_no'
          ? const ['yes', 'no']
          : List<String>.from(json['options'] ?? []),
      answer = json['answer']?.toString() ?? '' {
    if (!const ['choice', 'yes_no', 'text', 'number'].contains(type) ||
        type == 'choice' && options.isEmpty) {
      throw const FormatException();
    }
  }

  String normalize(String raw) {
    final value = raw.trim();
    if (type != 'number') return value;
    return value
        .replaceAll('٫', '.')
        .replaceAllMapped(
          RegExp('[٠-٩]'),
          (m) => '${m[0]!.codeUnitAt(0) - 1632}',
        );
  }

  bool valid(String value) =>
      value.isNotEmpty &&
      (type != 'number' ||
          RegExp(r'^-?[0-9]+(?:\.[0-9]{1,3})?$').hasMatch(value));
}
