import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../controllers/session.dart';
import '../models/visit.dart';
import 'map_screen.dart';
import 'navigation.dart';
import 'reports_screen.dart';
import 'theme.dart';
import 'widgets/common.dart';
import 'widgets/home_cards.dart';
import 'widgets/layout.dart';
import 'widgets/state_views.dart';
import 'widgets/visit_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.session, required this.onOpenTab});
  final Session session;
  final ValueChanged<int> onOpenTab;

  Future<void> _refresh() async {
    await Future.wait([session.visits.load(), session.location.check()]);
  }

  @override
  Widget build(BuildContext context) {
    final side = pagePadding(context).left;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Column(
        children: [
          // Keeps the status bar dark while the page scrolls under it.
          Container(
            height: MediaQuery.paddingOf(context).top,
            color: AppColors.secondary,
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _refresh,
              child: ListenableBuilder(
                listenable: session.visits,
                builder: (context, _) => ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    Container(
                      padding: EdgeInsets.fromLTRB(
                        side,
                        AppSpacing.xs,
                        side,
                        AppSpacing.xl,
                      ),
                      decoration: const BoxDecoration(
                        color: AppColors.secondary,
                        borderRadius: BorderRadius.vertical(
                          bottom: Radius.circular(24),
                        ),
                      ),
                      child: HomeHeader(
                        user: session.user,
                        visits: session.visits,
                        location: session.location,
                      ),
                    ),
                    Padding(
                      padding: pagePadding(context, top: AppSpacing.md),
                      child: _body(context),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _body(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= AppBreakpoints.tablet;
    final main = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionTitle('المهمة التالية'),
        _next(context),
        const SizedBox(height: AppSpacing.lg),
        const SectionTitle('الوصول السريع'),
        _shortcuts(context),
      ],
    );
    final recent = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(
          'أحدث المهام',
          action: 'عرض الكل',
          onAction: () => onOpenTab(1),
        ),
        ..._recent(context),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ..._banners(),
        if (wide)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: main),
              const SizedBox(width: AppSpacing.xl),
              Expanded(child: recent),
            ],
          )
        else ...[
          main,
          const SizedBox(height: AppSpacing.lg),
          recent,
        ],
      ],
    );
  }

  List<Widget> _banners() => [
    if (session.user.mustChangePassword)
      const _Spaced(
        InfoBanner(
          title: 'تغيير كلمة المرور مطلوب',
          text: 'تواصل مع الإدارة لتغيير كلمة المرور.',
          color: AppColors.warning,
          icon: Icons.lock_reset_rounded,
        ),
      ),
    ListenableBuilder(
      listenable: session.location,
      builder: (context, _) {
        final loc = session.location;
        final show = loc.readiness != null && !loc.isReady;
        return AnimatedSize(
          duration: AppMotion.of(context, AppMotion.normal),
          curve: AppMotion.curve,
          child: !show
              ? const SizedBox(width: double.infinity)
              : _Spaced(
                  InfoBanner(
                    title: 'الموقع مطلوب لبدء المعاينة',
                    text: loc.readinessText,
                    color: AppColors.warning,
                    icon: Icons.location_off_outlined,
                    actionLabel: 'تفعيل',
                    onAction: loc.checking ? null : loc.openSettings,
                  ),
                ),
        );
      },
    ),
    if (session.visits.error != null)
      _Spaced(
        InfoBanner(
          text: session.visits.error!,
          color: AppColors.danger,
          icon: Icons.error_outline_rounded,
          actionLabel: 'إعادة المحاولة',
          onAction: session.visits.load,
        ),
      ),
  ];

  void _openNext(BuildContext context, Visit visit) => visit.hasReport
      ? openReport(context, session, visit)
      : openVisit(context, session, visit);

  Widget _next(BuildContext context) {
    final v = session.visits;
    if (!v.loaded) {
      return v.loading
          ? const SkeletonList(count: 1, height: 190)
          : const SizedBox.shrink();
    }
    final next = v.nextVisit;
    return FadeSwitcher(
      switchKey: next?.id ?? 0,
      child: next == null
          ? const AppCard(
              child: Row(
                children: [
                  IconTile(
                    icon: Icons.task_alt_rounded,
                    color: AppColors.success,
                  ),
                  SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'لا توجد مهام معلّقة',
                          style: AppTypography.titleSmall,
                        ),
                        Text(
                          'ستظهر هنا الزيارة التالية عندما يسندها إليك المشرف.',
                          style: AppTypography.caption,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            )
          : NextTaskCard(visit: next, onOpen: () => _openNext(context, next)),
    );
  }

  Widget _shortcuts(BuildContext context) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ShortcutTile(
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
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: ShortcutTile(
            icon: Icons.map_outlined,
            title: 'خريطة المحاضر',
            subtitle: 'مواقع المعاينات',
            color: AppColors.info,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => MapScreen(session: session),
              ),
            ),
          ),
        ),
      ],
    ),
  );

  List<Widget> _recent(BuildContext context) {
    final v = session.visits;
    if (!v.loaded && v.loading) return const [SkeletonList(count: 3)];
    if (!v.loaded) return const [];
    // The next task is already shown above.
    final next = v.nextVisit;
    final recent = v.visits.where((visit) => visit != next).take(4).toList();
    if (recent.isEmpty) {
      return const [
        EmptyState(
          title: 'لا توجد مهام أخرى',
          text: 'ستظهر هنا الزيارات التي يسندها إليك المشرف.',
          icon: Icons.assignment_turned_in_outlined,
        ),
      ];
    }
    return [
      for (final visit in recent)
        VisitCard(
          visit: visit,
          onTap: () => openVisit(context, session, visit),
        ),
    ];
  }
}

/// A banner with space under it.
class _Spaced extends StatelessWidget {
  const _Spaced(this.child);
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
    child: child,
  );
}
