import 'package:material_ui/material_ui.dart';

import '../controllers/auth_controller.dart';
import '../models/user.dart';
import 'inspector_profile_sheet.dart';
import 'tasks_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.controller, required this.user});
  final AuthController controller;
  final User user;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('الرئيسية'),
        actions: [
          IconButton(
            tooltip: 'تسجيل الخروج',
            onPressed: controller.busy ? null : controller.logout,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: controller.restore,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _InspectorHeader(user: user),
              if (user.mustChangePassword) ...[
                const SizedBox(height: 12),
                _InfoBanner(
                  icon: Icons.lock_reset_outlined,
                  color: const Color(0xFFB26A00),
                  background: const Color(0xFFFFF8E7),
                  border: const Color(0xFFF2DEA8),
                  text: 'يجب تغيير كلمة المرور. هذه الميزة تحتاج واجهة تغيير كلمة المرور من الخادم.',
                ),
              ],
              if (controller.message != null) ...[
                const SizedBox(height: 12),
                _InfoBanner(
                  icon: Icons.error_outline,
                  color: theme.colorScheme.error,
                  background: const Color(0xFFFBEAEA),
                  border: const Color(0xFFF0CACA),
                  text: controller.message!,
                ),
              ],
              const SizedBox(height: 16),
              Text(
                'مهام العمل الميداني',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF1F7A4D),
                ),
              ),
              const SizedBox(height: 10),
              _ActionCard(
                icon: Icons.assignment_outlined,
                title: 'المهام اليومية',
                subtitle: 'عرض المهام المرسلة من الإدارة للمفتش.',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const TasksScreen(
                      title: 'المهام اليومية',
                      kind: TaskKind.tasks,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              _ActionCard(
                icon: Icons.description_outlined,
                title: 'المحاضر',
                subtitle: 'استلام المحاضر الموجهة من الإدارة ومتابعتها.',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const TasksScreen(
                      title: 'المحاضر',
                      kind: TaskKind.reports,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              _ActionCard(
                icon: Icons.person_outline,
                title: 'حساب المفتش',
                subtitle: 'بيانات الحساب الحالية من الخادم.',
                onTap: () => showInspectorProfile(context, user),
              ),
              const SizedBox(height: 20),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.info_outline, color: Color(0xFF1F7A4D)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'يعرض التطبيق بيانات المفتش من الخادم فقط. عند توفر واجهات المهام والمحاضر في الخادم سيتم ربطها هنا بدون بيانات وهمية.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            height: 1.6,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InspectorHeader extends StatelessWidget {
  const _InspectorHeader({required this.user});
  final User user;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF1F7A4D),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: Colors.white,
            child: Text(
              user.name.isNotEmpty ? user.name.characters.first : 'م',
              style: const TextStyle(
                color: Color(0xFF1F7A4D),
                fontWeight: FontWeight.w800,
                fontSize: 22,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'مرحبًا',
                  style: TextStyle(color: Color(0xFFDCEFE6), fontSize: 13),
                ),
                const SizedBox(height: 2),
                Text(
                  user.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'مفتش ميداني',
                  style: TextStyle(color: Colors.white, fontSize: 13),
                ),
              ],
            ),
          ),
          const Icon(Icons.verified_user, color: Colors.white, size: 28),
        ],
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF6EF),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: const Color(0xFF1F7A4D)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: Color(0xFF5A6B63),
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_left, color: Color(0xFF7A8B83)),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoBanner extends StatelessWidget {
  const _InfoBanner({
    required this.icon,
    required this.color,
    required this.background,
    required this.border,
    required this.text,
  });
  final IconData icon;
  final Color color;
  final Color background;
  final Color border;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text, style: TextStyle(color: color, height: 1.5)),
          ),
        ],
      ),
    );
  }
}
