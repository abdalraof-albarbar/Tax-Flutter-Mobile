import 'package:material_ui/material_ui.dart';
import '../controllers/auth_controller.dart';
import '../models/user.dart';
import 'tasks_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.controller, required this.user});
  final AuthController controller;
  final User user;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final wide = MediaQuery.sizeOf(context).width >= 720;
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
          onRefresh: () async {
            await controller.restore();
          },
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _Header(user: user),
              if (user.mustChangePassword) ...[
                const SizedBox(height: 12),
                _Banner(
                  icon: Icons.lock_reset_outlined,
                  color: const Color(0xFF946000),
                  background: const Color(0xFFFFEBC8),
                  text:
                      'يجب تغيير كلمة المرور من خلال الخادم/الإدارة قبل المتابعة.',
                ),
              ],
              if (controller.message != null) ...[
                const SizedBox(height: 12),
                _Banner(
                  icon: Icons.error_outline,
                  color: theme.colorScheme.error,
                  background: const Color(0xFFFBEAEA),
                  text: controller.message!,
                ),
              ],
              const SizedBox(height: 18),
              _SectionTitle('ملخص اليوم'),
              const SizedBox(height: 10),
              _OverviewCard(user: user),
              const SizedBox(height: 18),
              _SectionTitle('العمل الميداني'),
              const SizedBox(height: 10),
              GridView.count(
                crossAxisCount: wide ? 2 : 1,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: wide ? 2.8 : 2.9,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _ActionCard(
                    icon: Icons.assignment_outlined,
                    title: 'المهام اليومية',
                    subtitle: 'استلام المهام الموجهة من الإدارة من الخادم.',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const TasksScreen(
                          title: 'المهام اليومية',
                          kind: TaskKind.tasks,
                        ),
                      ),
                    ),
                  ),
                  _ActionCard(
                    icon: Icons.description_outlined,
                    title: 'المحاضر',
                    subtitle: 'استلام المحاضر الميدانية ومتابعتها.',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const TasksScreen(
                          title: 'المحاضر',
                          kind: TaskKind.reports,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              _ActionCard(
                icon: Icons.person_outline,
                title: 'حساب المفتش',
                subtitle: 'عرض بيانات الحساب المستلمة من الخادم.',
                onTap: () => _showProfile(context),
              ),
              const SizedBox(height: 18),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.info_outline, color: Color(0xFF006B65)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'يعرض التطبيق البيانات الحقيقية من السيرفر/قاعدة البيانات فقط. عند إضافة واجهات المهام والمحاضر في السيرفر سيتم ربطها مباشرة.',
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

  void _showProfile(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'حساب المفتش',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 16),
            _RowLine(label: 'الاسم', value: user.name),
            _RowLine(label: 'البريد الإلكتروني', value: user.email, ltr: true),
            _RowLine(
              label: 'رقم المستخدم',
              value: user.id.toString(),
              ltr: true,
            ),
            _RowLine(
              label: 'الحالة',
              value: user.isActive ? 'مفعّل' : 'غير مفعّل',
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.user});
  final User user;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF006B65),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: Colors.white,
            child: Text(
              user.name.isNotEmpty ? user.name.characters.first : 'م',
              style: const TextStyle(
                color: Color(0xFF006B65),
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
                  'صباح الخير',
                  style: TextStyle(color: Color(0xFFD8ECEA)),
                ),
                const SizedBox(height: 4),
                Text(
                  user.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'مفتش ميداني',
                  style: TextStyle(color: Colors.white),
                ),
              ],
            ),
          ),
          const Icon(Icons.verified_user_outlined, color: Colors.white),
        ],
      ),
    );
  }
}

class _OverviewCard extends StatelessWidget {
  const _OverviewCard({required this.user});
  final User user;
  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'حساب متصل بالخادم',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _StatChip(label: 'المستخدم', value: user.email),
                _StatChip(label: 'المهام اليومية', value: 'من الخادم'),
                _StatChip(label: 'المحاضر', value: 'من الخادم'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({required this.label, required this.value});
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F9F8),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFDFE7E9)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: const TextStyle(color: Color(0xFF607078), fontSize: 12),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            textDirection: value.contains('@') ? TextDirection.ltr : null,
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);
  final String title;
  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontSize: 21),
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
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: const Color(0xFFE7F5F0),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: const Color(0xFF006B65)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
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
                        color: Color(0xFF607078),
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_left, color: Color(0xFF607078)),
            ],
          ),
        ),
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({
    required this.icon,
    required this.color,
    required this.background,
    required this.text,
  });
  final IconData icon;
  final Color color;
  final Color background;
  final String text;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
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

class _RowLine extends StatelessWidget {
  const _RowLine({required this.label, required this.value, this.ltr = false});
  final String label;
  final String value;
  final bool ltr;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: const TextStyle(color: Color(0xFF607078)),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textDirection: ltr ? TextDirection.ltr : TextDirection.rtl,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
