import 'package:material_ui/material_ui.dart';

import '../controllers/session.dart';
import 'theme.dart';
import 'widgets/app_button.dart';
import 'widgets/brand.dart';
import 'widgets/common.dart';
import 'widgets/home_cards.dart';
import 'widgets/info_list.dart';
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
      danger: true,
    );
    if (ok) await session.auth.logout();
  }

  @override
  Widget build(BuildContext context) {
    final user = session.user;
    return BrandPage(
      header: _header(),
      card: InfoList([
        const InfoRow('الدور', 'مفتش ميداني', icon: Icons.badge_outlined),
        InfoRow('رقم المستخدم', '${user.id}', icon: Icons.tag_rounded),
        InfoRow(
          'حالة الحساب',
          user.isActive ? 'مفعّل' : 'غير مفعّل',
          icon: Icons.verified_user_outlined,
        ),
      ]),
      children: [
        if (user.mustChangePassword) ...[
          const InfoBanner(
            title: 'تغيير كلمة المرور مطلوب',
            text: 'تواصل مع الإدارة لتغيير كلمة المرور.',
            color: AppColors.warning,
            icon: Icons.lock_reset_rounded,
          ),
          const SizedBox(height: AppSpacing.xs),
        ],
        const SectionTitle('الجهاز'),
        AppCard(
          padding: EdgeInsets.zero,
          child: LocationCard(location: session.location),
        ),
        const SizedBox(height: AppSpacing.xl),
        ListenableBuilder(
          listenable: session.auth,
          builder: (context, _) => _logoutBlock(context),
        ),
        const SizedBox(height: AppSpacing.xl),
        const Text(
          'منظومة التفتيش الضريبي · مصلحة الضرائب',
          textAlign: TextAlign.center,
          style: AppTypography.caption,
        ),
      ],
    );
  }

  Widget _header() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Semantics(
        header: true,
        child: Text(
          'حسابي',
          style: AppTypography.titleLarge.copyWith(color: Colors.white),
        ),
      ),
      const SizedBox(height: AppSpacing.lg),
      Row(
        children: [
          UserAvatar(session.user.name, radius: 32),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  session.user.name,
                  style: AppTypography.headline.copyWith(color: Colors.white),
                ),
                Text(
                  session.user.email,
                  textDirection: TextDirection.ltr,
                  style: AppTypography.body.copyWith(
                    color: AppColors.onDarkMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ],
  );

  Widget _logoutBlock(BuildContext context) => Column(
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
          leading: const IconTile(
            icon: Icons.logout_rounded,
            color: AppColors.danger,
            size: 40,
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
  );
}
