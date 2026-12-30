import 'package:material_ui/material_ui.dart';

import '../controllers/session.dart';
import '../controllers/questions_controller.dart';
import '../models/visit.dart';
import '../models/visit_question.dart';
import 'widgets/home_cards.dart';
import 'widgets/app_button.dart';
import 'widgets/layout.dart';
import 'widgets/state_views.dart';
import 'theme.dart';

class QuestionsLink extends StatelessWidget {
  const QuestionsLink(this.session, this.visit, {super.key});
  final Session session;
  final Visit visit;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 12),
    child: LinkRow(
      icon: Icons.fact_check_outlined,
      title: 'أسئلة النشاط',
      subtitle: visit.business?.activity ?? 'لم يرسل الخادم اسم النشاط',
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => QuestionsScreen(session, visit)),
      ),
    ),
  );
}

class QuestionsScreen extends StatefulWidget {
  const QuestionsScreen(this.session, this.visit, {super.key});
  final Session session;
  final Visit visit;
  @override
  State<QuestionsScreen> createState() => _QuestionsState();
}

class _QuestionsState extends State<QuestionsScreen> {
  late final c = QuestionsController(
    widget.session.visitService,
    widget.visit.id,
    widget.session.auth.expireSession,
  )..run();
  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  Future<void> save() async {
    final ok = await c.run(save: true);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(ok ? 'تم حفظ الإجابات' : c.error ?? 'تعذّر الحفظ'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: c,
    builder: (context, _) {
      final editable = widget.visit.isStarted;
      final invalid = c.items.any(
        (q) => c.edits.containsKey(q.id) && !q.valid(c.value(q)),
      );
      return PopScope(
        canPop: !c.busy && c.edits.isEmpty || c.items.isEmpty,
        onPopInvokedWithResult: (didPop, _) async {
          if (didPop || c.busy) return;
          final discard = await showDialog<bool>(
            context: context,
            builder: (ctx) => AlertDialog(
              title: const Text('مغادرة دون حفظ الإجابات؟'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: const Text('متابعة الإجابة'),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  child: const Text('مغادرة دون حفظ'),
                ),
              ],
            ),
          );
          if (discard == true && context.mounted) Navigator.pop(context);
        },
        child: Scaffold(
          appBar: AppBar(
            title: Text(
              widget.visit.business?.activity ?? 'اسم النشاط غير متاح',
            ),
          ),
          body: SafeArea(
            child: c.items.isEmpty
                ? Center(
                    child: c.busy
                        ? const CircularProgressIndicator()
                        : c.error != null
                        ? ErrorState(message: c.error!, onRetry: () => c.run())
                        : const EmptyState(
                            title: 'لم يُرجع الخادم أسئلة لهذه الزيارة',
                          ),
                  )
                : ListView(
                    padding: pagePadding(context),
                    children: [
                      header(),
                      for (int i = 0; i < c.items.length; i++)
                        question(c.items[i], i + 1, editable && !c.busy),
                    ],
                  ),
          ),
          bottomNavigationBar: editable && c.items.isNotEmpty
              ? BottomActionBar(
                  child: AppButton(
                    label: 'حفظ الإجابات',
                    loading: c.busy,
                    onPressed: c.busy || invalid || c.edits.isEmpty
                        ? null
                        : save,
                  ),
                )
              : null,
        ),
      );
    },
  );

  Widget header() {
    final total = c.items.length;
    final done = c.items.where((q) => q.valid(c.value(q))).length;
    final left = c.items
        .where((q) => q.mandatory && !q.valid(c.value(q)))
        .length;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(20),
      ),
      child: DefaultTextStyle(
        style: const TextStyle(color: Colors.white, fontSize: 15, height: 1.7),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.visit.title,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
            ),
            const SizedBox(height: 12),
            Text('تمت الإجابة عن $done من $total'),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: done / total,
              color: Colors.white,
              backgroundColor: Colors.white24,
              minHeight: 6,
            ),
            const SizedBox(height: 10),
            Text(
              left == 0
                  ? 'اكتملت الإجابات المطلوبة'
                  : 'المتبقي من الأسئلة المطلوبة: $left',
            ),
            if (!widget.visit.isStarted)
              const Text('للعرض فقط • يمكن التعديل أثناء الزيارة'),
            if (c.edits.isNotEmpty) const Text('لديك إجابات غير محفوظة'),
          ],
        ),
      ),
    );
  }

  Widget question(VisitQuestion q, int number, bool enabled) {
    final value = c.value(q);
    return Card(
      margin: const EdgeInsets.only(top: 14),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'سؤال $number',
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                Text(q.mandatory ? 'مطلوب' : 'اختياري'),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              q.text,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            if (q.options.isNotEmpty)
              Wrap(
                spacing: 10,
                runSpacing: 6,
                children: [
                  for (final option in q.options)
                    ChoiceChip(
                      label: Text(
                        q.type == 'yes_no'
                            ? (option == 'yes' ? 'نعم' : 'لا')
                            : option,
                      ),
                      selected: option == value,
                      onSelected: enabled ? (_) => c.change(q, option) : null,
                    ),
                ],
              )
            else
              TextFormField(
                initialValue: value,
                readOnly: !enabled,
                keyboardType: q.type == 'number'
                    ? const TextInputType.numberWithOptions(
                        decimal: true,
                        signed: true,
                      )
                    : TextInputType.multiline,
                maxLines: q.type == 'number' ? 1 : 3,
                maxLength: q.type == 'number' ? null : 1000,
                decoration: InputDecoration(
                  border: const OutlineInputBorder(),
                  hintText: q.type == 'number' ? 'أدخل رقماً' : 'اكتب إجابتك',
                  errorText: c.edits.containsKey(q.id) && !q.valid(value)
                      ? value.isEmpty
                            ? 'لا يمكن مسح إجابة محفوظة'
                            : 'أدخل رقماً بحد أقصى ٣ منازل عشرية'
                      : null,
                ),
                onChanged: (s) => c.change(q, s),
              ),
          ],
        ),
      ),
    );
  }
}
