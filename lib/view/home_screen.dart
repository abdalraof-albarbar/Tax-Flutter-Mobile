import 'package:material_ui/material_ui.dart';

import '../controllers/session.dart';
import '../models/visit.dart';
import 'map_screen.dart';
import 'navigation.dart';
import 'reports_screen.dart';
import 'theme.dart';
import 'visits_screen.dart';
import 'widgets/app_button.dart';
import 'widgets/brand.dart';
import 'widgets/common.dart';
import 'widgets/home_cards.dart';
import 'widgets/layout.dart';
import 'widgets/state_views.dart';
import 'widgets/visit_card.dart';

/// "الرئيسية": the inspector, the numbers, what needs an action now, the
/// next task and the latest tasks.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.session, required this.onOpenTab});
  final Session session;
  final ValueChanged<int> onOpenTab;

  Future<void> _refresh() async {
    await Future.wait([session.visits.load(), session.location.check()]);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: session.visits,
    builder: (context, _) => BrandPage(
      onRefresh: _refresh,
      header: InspectorHeader(user: session.user, location: session.location),
      card: _stats(context),
      children: [..._alerts(context), _body(context)],
    ),
  );

  Widget _body(BuildContext context) {
    // Nothing arrived yet: the error above says it, not empty sections.
    final hasTasks = session.visits.loaded || session.visits.loading;
    final wide = MediaQuery.sizeOf(context).width >= AppBreakpoints.tablet;
    final main = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (hasTasks) const SectionTitle('المهمة التالية'),
        _next(context),
        LinkRow(
          icon: Icons.map_outlined,
          title: 'خريطة المحلات',
          subtitle: 'مواقع محلات زياراتك',
          onTap: () => _push(context, MapScreen(session: session)),
        ),
      ],
    );
    final recent = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (hasTasks)
          SectionTitle(
            'أحدث المهام',
            action: 'عرض الكل',
            onAction: () => onOpenTab(1),
          ),
        ..._recent(context),
      ],
    );
    if (!wide) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          main,
          const SizedBox(height: AppSpacing.md),
          recent,
        ],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: main),
        const SizedBox(width: AppSpacing.xl),
        Expanded(child: recent),
      ],
    );
  }

  /// Everything that waits for the inspector, before the daily work.
  List<Widget> _alerts(BuildContext context) => [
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
                    title: 'الموقع مطلوب لبدء الزيارة',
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
    if (session.visits.needsCorrectionCount > 0)
      _Spaced(
        LinkRow(
          icon: Icons.assignment_late_outlined,
          color: AppColors.danger,
          title: 'محاضر تحتاج تصحيح: ${session.visits.needsCorrectionCount}',
          subtitle: 'أعادها المشرف إليك بعد المراجعة',
          onTap: () => _push(
            context,
            ReportsScreen(
              session: session,
              initialStatus: VisitStatus.notCorrect,
            ),
          ),
        ),
      ),
  ];

  void _push(BuildContext context, Widget screen) =>
      Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => screen));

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
          ? const _Spaced(_NothingToDo())
          : VisitCard(
              visit: next,
              onTap: () => _openNext(context, next),
              action: AppButton(
                label: next.hasReport ? 'متابعة المحضر' : 'بدء الزيارة',
                icon: next.hasReport
                    ? Icons.edit_document
                    : Icons.play_arrow_rounded,
                onPressed: () => _openNext(context, next),
              ),
            ),
    );
  }

  /// The three task numbers. Each opens its own list.
  Widget _stats(BuildContext context) {
    final v = session.visits;
    return StatsCard(
      tiles: [
        StatTile(
          value: v.loaded ? v.newCount : null,
          label: 'مهام جديدة',
          icon: Icons.assignment_outlined,
          color: AppColors.primary,
          onTap: () => _push(
            context,
            VisitsScreen(
              session: session,
              initialFilter: VisitsScreen.newVisits,
            ),
          ),
        ),
        StatTile(
          value: v.loaded ? v.underReviewCount : null,
          label: 'بانتظار المراجعة',
          icon: Icons.hourglass_empty_rounded,
          color: AppColors.warning,
          onTap: () => _push(
            context,
            ReportsScreen(
              session: session,
              initialStatus: VisitStatus.reviewRequested,
            ),
          ),
        ),
        StatTile(
          value: v.loaded ? v.completedCount : null,
          label: 'مكتملة',
          icon: Icons.task_alt_rounded,
          color: AppColors.success,
          onTap: () => _push(
            context,
            VisitsScreen(
              session: session,
              initialFilter: VisitsScreen.completed,
            ),
          ),
        ),
      ],
    );
  }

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

/// Shown instead of the next task when there is none.
class _NothingToDo extends StatelessWidget {
  const _NothingToDo();

  @override
  Widget build(BuildContext context) => const AppCard(
    child: Row(
      children: [
        IconTile(icon: Icons.task_alt_rounded, color: AppColors.success),
        SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('لا توجد مهام معلّقة', style: AppTypography.titleSmall),
              Text(
                'ستظهر هنا الزيارة التالية عندما يسندها إليك المشرف.',
                style: AppTypography.caption,
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

/// A block with space under it.
class _Spaced extends StatelessWidget {
  const _Spaced(this.child);
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
    child: child,
  );
}
