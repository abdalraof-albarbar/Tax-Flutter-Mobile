import 'package:flutter/material.dart';

enum TaskKind { tasks, reports }

class TasksScreen extends StatelessWidget {
  const TasksScreen({super.key, required this.title, required this.kind});
  final String title;
  final TaskKind kind;

  @override
  Widget build(BuildContext context) {
    final isReports = kind == TaskKind.reports;
    final subject = isReports ? 'المحاضر' : 'المهام اليومية';
    final neededEndpoint = isReports
        ? 'GET /api/flutter/reports'
        : 'GET /api/flutter/tasks';
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Icon(
                        Icons.cloud_sync_outlined,
                        size: 52,
                        color: Color(0xFF1F7A4D),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'لا يمكن عرض $subject الآن',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'التطبيق لا يعرض بيانات وهمية. ولا توجد حالياً واجهة على الخادم لجلب $subject للمفتش.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(height: 1.7),
                      ),
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF7FBF8),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFDCEADE)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'المطلوب من الخادم (عند التجهيز):',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 8),
                            _NeedLine(text: 'واجهة: $neededEndpoint'),
                            const _NeedLine(
                              text: 'المصدر: قاعدة البيانات عبر الخادم فقط.',
                            ),
                            const _NeedLine(
                              text:
                                  'البيانات المطلوبة: رقم/معرف، العنوان، الجهة/المكلف، العنوان، الحالة، التاريخ، وأي تعليمات من الإدارة.',
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'لا يوجد مصدر بيانات متاح على الخادم لهذه الشاشة حالياً.',
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.refresh),
                        label: const Text('التحقق من توفر البيانات'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NeedLine extends StatelessWidget {
  const _NeedLine({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 3),
            child: Icon(Icons.check_circle_outline,
                size: 16, color: Color(0xFF1F7A4D)),
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: const TextStyle(height: 1.5))),
        ],
      ),
    );
  }
}