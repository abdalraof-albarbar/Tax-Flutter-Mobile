import 'package:material_ui/material_ui.dart';

import '../controllers/session.dart';
import 'format.dart';
import 'theme.dart';
import 'widgets/common.dart';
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
      message: 'هل تريد تسجيل الخروج من التطبيق؟',
      confirmLabel: 'خروج',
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
        padding: const EdgeInsets.all(AppSizes.page),
        children: [
          AppCard(
            child: Column(
              children: [
                CircleAvatar(
                  radius: 36,
                  backgroundColor: AppColors.tint(AppColors.primary),
                  child: Text(
                    initialOf(user.name),
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  user.name,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Text(
                  'مفتش ميداني',
                  style: TextStyle(color: AppColors.textMuted),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSizes.gap),
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              children: [
                InfoRow(
                  icon: Icons.alternate_email,
                  label: 'البريد الإلكتروني',
                  value: user.email,
                  ltr: true,
                ),
                InfoRow(
                  icon: Icons.badge_outlined,
                  label: 'رقم المستخدم',
                  value: '${user.id}',
                ),
                InfoRow(
                  icon: Icons.verified_outlined,
                  label: 'حالة الحساب',
                  value: user.isActive ? 'مفعّل' : 'غير مفعّل',
                ),
              ],
            ),
          ),
          if (user.mustChangePassword) ...[
            const SizedBox(height: AppSizes.gap),
            const InfoBanner(
              text: 'يجب تغيير كلمة المرور. تواصل مع الإدارة لتغييرها.',
              color: AppColors.warning,
              icon: Icons.lock_reset_outlined,
            ),
          ],
          const SizedBox(height: AppSizes.gap),
          LocationCard(location: session.location),
          const SizedBox(height: 24),
          ListenableBuilder(
            listenable: session.auth,
            builder: (context, _) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (session.auth.message != null) ...[
                  InfoBanner(
                    text: session.auth.message!,
                    color: AppColors.danger,
                    icon: Icons.error_outline,
                  ),
                  const SizedBox(height: AppSizes.gap),
                ],
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.danger,
                    side: BorderSide(
                      color: AppColors.danger.withValues(alpha: 0.4),
                    ),
                  ),
                  onPressed: session.auth.busy ? null : () => _logout(context),
                  icon: const Icon(Icons.logout),
                  label: const Text('تسجيل الخروج'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
