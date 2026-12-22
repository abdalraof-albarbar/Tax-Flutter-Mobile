import 'package:material_ui/material_ui.dart';

import '../controllers/session.dart';
import 'format.dart';
import 'theme.dart';
import 'widgets/common.dart';
import 'widgets/layout.dart';
import 'widgets/location_card.dart';
import 'widgets/state_views.dart';

/// "حسابي": the account data from GET /me, location state and logout.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.session});
  final Session session;

  Future<void> _logout(BuildContext context) async {
    final ok = await confirmAction(
      context,
      title: 'تسجيل الخروج',
      message: 'ستحتاج إلى البريد الإلكتروني وكلمة المرور للدخول مرة أخرى.',
      confirmLabel: 'خروج',
      icon: Icons.logout_rounded,
      color: AppColors.danger,
    );
    if (ok) await session.auth.logout();
  }

  @override
  Widget build(BuildContext context) {
    final user = session.user;
    return Scaffold(
      appBar: AppBar(title: const Text('حسابي')),
      body: ListView(
        padding: pagePadding(context, top: AppSpacing.xs),
        children: [
          Column(
            children: [
              CircleAvatar(
                radius: 40,
                backgroundColor: AppColors.secondary,
                child: Text(
                  initialOf(user.name),
                  style: AppTypography.headline.copyWith(
                    color: Colors.white,
                    fontSize: 28,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                user.name,
                textAlign: TextAlign.center,
                style: AppTypography.titleLarge,
              ),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                user.email,
                textDirection: TextDirection.ltr,
                style: AppTypography.caption,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          if (user.mustChangePassword) ...[
            const InfoBanner(
              title: 'تغيير كلمة المرور مطلوب',
              text: 'تواصل مع الإدارة لتغيير كلمة المرور.',
              color: AppColors.warning,
              icon: Icons.lock_reset_rounded,
            ),
            const SizedBox(height: AppSpacing.lg),
          ],
          const SectionTitle('بيانات الحساب'),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                const InfoRow(
                  icon: Icons.badge_outlined,
                  label: 'الدور',
                  value: 'مفتش ميداني',
                ),
                const Divider(indent: 48),
                InfoRow(
                  icon: Icons.tag_rounded,
                  label: 'رقم المستخدم',
                  value: '${user.id}',
                ),
                const Divider(indent: 48),
                InfoRow(
                  icon: Icons.verified_user_outlined,
                  label: 'حالة الحساب',
                  value: user.isActive ? 'مفعّل' : 'غير مفعّل',
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          const SectionTitle('الجهاز'),
          AppCard(
            padding: EdgeInsets.zero,
            child: LocationCard(location: session.location),
          ),
          const SizedBox(height: AppSpacing.xl),
          ListenableBuilder(
            listenable: session.auth,
            builder: (context, _) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (session.auth.message != null) ...[
                  InfoBanner(
                    text: session.auth.message!,
                    color: AppColors.danger,
                    icon: Icons.error_outline_rounded,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                ],
                AppCard(
                  padding: EdgeInsets.zero,
                  child: ListTile(
                    enabled: !session.auth.busy,
                    onTap: () => _logout(context),
                    leading: const Icon(
                      Icons.logout_rounded,
                      color: AppColors.danger,
                    ),
                    title: const Text(
                      'تسجيل الخروج',
                      style: TextStyle(color: AppColors.danger),
                    ),
                    trailing: session.auth.busy
                        ? const ButtonSpinner(color: AppColors.danger)
                        : null,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          const Text(
            'منظومة التفتيش الضريبي · مصلحة الضرائب',
            textAlign: TextAlign.center,
            style: AppTypography.caption,
          ),
        ],
      ),
    );
  }
}
