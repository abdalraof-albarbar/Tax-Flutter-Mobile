import '../models/visit_question.dart';
import '../services/api_exception.dart';
import '../services/visit_service.dart';
import 'safe_notifier.dart';

class QuestionsController extends SafeNotifier {
  QuestionsController(this.service, this.id, this.expire);
  final VisitService service;
  final int id;
  final void Function() expire;
  List<VisitQuestion> items = [];
  final saved = <int, String>{}, edits = <int, String>{};
  bool busy = false;
  String? error;
  String value(VisitQuestion q) => edits[q.id] ?? saved[q.id] ?? '';
  void change(VisitQuestion q, String input) {
    final v = q.normalize(input);
    if (v == saved[q.id]) {
      edits.remove(q.id);
    } else {
      edits[q.id] = v;
    }
    notifyListeners();
  }

  Future<bool> run({bool save = false}) async {
    if (busy) return false;
    busy = true;
    error = null;
    notifyListeners();
    try {
      if (save) {
        await service.saveAnswers(id, edits);
        saved.addAll(edits);
        edits.clear();
      } else {
        items = await service.questions(id);
        for (final q in items) {
          saved[q.id] = q.answer;
        }
      }
      return true;
    } on ApiException catch (e) {
      error = e.message;
      if (e.isUnauthorized) expire();
      return false;
    } finally {
      busy = false;
      notifyListeners();
    }
  }
}
