import 'package:material_ui/material_ui.dart';

import '../controllers/session.dart';
import 'map_screen.dart';
import 'navigation.dart';
import 'reports_screen.dart';
import 'theme.dart';
import 'widgets/common.dart';
import 'widgets/home_cards.dart';
import 'widgets/location_card.dart';
import 'widgets/state_views.dart';
import 'widgets/visit_card.dart';
import '../models/visit.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.session, required this.onOpenTab});
  final Session session;
  final ValueChanged<int> onOpenTab;

  Future<void> _refresh() async {
    await Future.wait([session.visits.load(), session.location.check()]);
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    child: RefreshIndicator(
      onRefresh: _refresh,
      child: ListenableBuilder(
        listenable: session.visits,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.all(AppSizes.page),
          children: [
            const AppHeader(),
            const SizedBox(height: 16),
            ProfileCard(user: session.user),
            if (session.user.mustChangePassword) ...[
              const SizedBox(height: AppSizes.gap),
              const InfoBanner(
                text: 'يجب تغيير كلمة المرور. تواصل مع الإدارة لتغييرها.',
                color: AppColors.warning,
                icon: Icons.lock_reset_outlined,
              ),
            ],
            const SizedBox(height: AppSizes.gap),
            LocationCard(location: session.location),
            const SizedBox(height: 20),
            const SectionTitle('ملخص المهام'),
            if (session.visits.error != null) ...[
              InfoBanner(
                text: session.visits.error!,
                color: AppColors.danger,
                icon: Icons.error_outline,
              ),
              const SizedBox(height: AppSizes.gap),
            ],
            _numbers(),
            const SizedBox(height: 20),
            const SectionTitle('الخدمات'),
            _features(context),
            const SizedBox(height: 20),
            SectionTitle(
              'أحدث المهام',
              action: 'عرض الكل',
              onAction: () => onOpenTab(1),
            ),
            ..._recent(context),
          ],
        ),
      ),
    ),
  );

  Widget _numbers() {
    final v = session.visits;
    String show(int n) => v.loaded ? '$n' : '—';
    return Row(
      children: [
        Expanded(
          child: NumberCard(
            value: show(v.newCount),
            label: 'مهام جديدة',
            icon: Icons.fiber_new_outlined,
            color: AppColors.info,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: NumberCard(
            value: show(v.underReviewCount),
            label: 'بانتظار المراجعة',
            icon: Icons.hourglass_top_rounded,
            color: AppColors.warning,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: NumberCard(
            value: show(v.completedCount),
            label: 'مكتملة',
            icon: Icons.task_alt_rounded,
            color: AppColors.success,
          ),
        ),
      ],
    );
  }

  Widget _features(BuildContext context) => GridView.count(
    crossAxisCount: 2,
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    mainAxisSpacing: AppSizes.gap,
    crossAxisSpacing: AppSizes.gap,
    childAspectRatio: 1.45,
    children: [
      FeatureCard(
        icon: Icons.assignment_outlined,
        title: 'مهامي',
        subtitle: 'الزيارات المسندة إليك',
        color: AppColors.primary,
        count: session.visits.newCount,
        onTap: () => onOpenTab(1),
      ),
      FeatureCard(
        icon: Icons.description_outlined,
        title: 'محاضري',
        subtitle: 'المحاضر التي أنشأتها',
        color: AppColors.secondary,
        onTap: () => onOpenTab(2),
      ),
      FeatureCard(
        icon: Icons.hourglass_top_rounded,
        title: 'بانتظار المراجعة',
        subtitle: 'محاضر لدى المشرف',
        color: AppColors.warning,
        count: session.visits.underReviewCount,
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => ReportsScreen(
              session: session,
              initialStatus: ReportStatus.pendingReview,
              standalone: true,
            ),
          ),
        ),
      ),
      FeatureCard(
        icon: Icons.map_outlined,
        title: 'الخريطة',
        subtitle: 'مواقع المحاضر',
        color: AppColors.info,
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => MapScreen(session: session)),
        ),
      ),
    ],
  );

  List<Widget> _recent(BuildContext context) {
    final v = session.visits;
    if (!v.loaded && v.loading) return const [SkeletonList(count: 3)];
    if (!v.loaded) return const [];
    if (v.visits.isEmpty) {
      return const [
        EmptyState(
          title: 'لا توجد مهام حاليًا',
          text: 'ستظهر هنا الزيارات التي يسندها إليك المشرف.',
          icon: Icons.assignment_turned_in_outlined,
        ),
      ];
    }
    return [
      for (final visit in v.visits.take(3))
        VisitCard(
          visit: visit,
          onTap: () => openVisit(context, session, visit),
        ),
    ];
  }
}
