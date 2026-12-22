import 'package:material_ui/material_ui.dart';

import '../../controllers/visits_controller.dart';
import '../../models/visit.dart';
import '../theme.dart';
import 'layout.dart';
import 'state_views.dart';
import 'visit_card.dart';

/// One filter chip: a label and the rule that keeps a visit.
class VisitFilter {
  const VisitFilter(this.label, this.test);
  final String label;
  final bool Function(Visit visit) test;
}

/// Search box, filter chips and the list of visits, with pull-to-refresh,
/// loading, empty and error states. Used by the tasks and reports tabs.
class FilteredVisitList extends StatefulWidget {
  const FilteredVisitList({
    super.key,
    required this.controller,
    required this.source,
    required this.filters,
    required this.onOpen,
    required this.emptyTitle,
    this.initialFilter = 0,
    this.showReport = false,
  });
  final VisitsController controller;

  /// Which visits this list starts from (all visits, or those with a report).
  final List<Visit> Function() source;
  final List<VisitFilter> filters;
  final void Function(Visit visit) onOpen;
  final String emptyTitle;
  final int initialFilter;
  final bool showReport;

  @override
  State<FilteredVisitList> createState() => _FilteredVisitListState();
}

class _FilteredVisitListState extends State<FilteredVisitList> {
  late int _filter = widget.initialFilter;
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  bool _matches(Visit v) {
    final query = _search.text.trim();
    if (query.isEmpty) return true;
    return v.title.contains(query) ||
        v.taxNumber.contains(query) ||
        '${v.id}' == query ||
        '${v.reportId}' == query;
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.controller,
    builder: (context, _) {
      final all = widget.source().where(_matches).toList();
      final filter =
          widget.filters[_filter.clamp(0, widget.filters.length - 1)];
      final visible = all.where(filter.test).toList();
      return Column(
        children: [
          // One white block with the title bar above it.
          Container(
            decoration: const BoxDecoration(
              color: AppColors.surface,
              border: Border(bottom: BorderSide(color: AppColors.border)),
            ),
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: pagePadding(
                    context,
                    top: AppSpacing.xxs,
                    bottom: AppSpacing.xs,
                  ),
                  child: _searchField(),
                ),
                _chips(all),
              ],
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: widget.controller.load,
              child: _list(visible),
            ),
          ),
        ],
      );
    },
  );

  Widget _searchField() => TextField(
    controller: _search,
    onChanged: (_) => setState(() {}),
    textInputAction: TextInputAction.search,
    onTapOutside: (_) => FocusScope.of(context).unfocus(),
    decoration: InputDecoration(
      hintText: 'ابحث باسم المحل أو الرقم الضريبي أو الرقم',
      prefixIcon: const Icon(Icons.search_rounded),
      isDense: true,
      suffixIcon: _search.text.isEmpty
          ? null
          : IconButton(
              tooltip: 'مسح البحث',
              icon: const Icon(Icons.close_rounded),
              onPressed: () => setState(_search.clear),
            ),
    ),
  );

  /// Phones scroll the chips sideways; wide screens show them all.
  Widget _chips(List<Visit> searched) {
    final side = pagePadding(context).left;
    final chips = [
      for (var i = 0; i < widget.filters.length; i++) _chip(i, searched),
    ];
    if (MediaQuery.sizeOf(context).width >= AppBreakpoints.tablet) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: side),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: chips,
          ),
        ),
      );
    }
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(horizontal: side),
      child: Row(
        children: [
          for (final (i, chip) in chips.indexed) ...[
            if (i > 0) const SizedBox(width: AppSpacing.xs),
            chip,
          ],
        ],
      ),
    );
  }

  Widget _chip(int i, List<Visit> searched) {
    final on = _filter == i;
    final f = widget.filters[i];
    final count = searched.where(f.test).length;
    return ChoiceChip(
      selected: on,
      onSelected: (_) => setState(() => _filter = i),
      side: BorderSide(color: on ? AppColors.primary : AppColors.border),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs),
      labelPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs),
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(f.label),
          const SizedBox(width: AppSpacing.xxs),
          Text(
            '$count',
            style: TextStyle(
              color: on ? AppColors.onDarkMuted : AppColors.textMuted,
            ),
          ),
        ],
      ),
      labelStyle: AppTypography.labelSmall.copyWith(
        color: on ? Colors.white : AppColors.text,
      ),
    );
  }

  Widget _list(List<Visit> visits) {
    final c = widget.controller;
    final padding = pagePadding(context);
    // Lists must scroll so pull-to-refresh works on empty and error states.
    Widget fixed(String key, Widget child) => FadeSwitcher(
      switchKey: key,
      child: ListView(
        padding: padding,
        physics: const AlwaysScrollableScrollPhysics(),
        children: [child],
      ),
    );
    if (!c.loaded && c.loading) return fixed('loading', const SkeletonList());
    if (!c.loaded && c.error != null) {
      return fixed('error', ErrorState(message: c.error!, onRetry: c.load));
    }
    if (visits.isEmpty) {
      final searching = _search.text.trim().isNotEmpty;
      return fixed(
        'empty',
        EmptyState(
          title: searching ? 'لا توجد نتائج للبحث' : widget.emptyTitle,
          text: searching
              ? 'جرّب كلمة أخرى أو امسح البحث.'
              : 'اسحب للأسفل للتحديث.',
          icon: searching ? Icons.search_off_rounded : Icons.inbox_outlined,
        ),
      );
    }
    final failed = c.error != null;
    return FadeSwitcher(
      switchKey: 'list',
      child: ListView.builder(
        padding: padding,
        physics: const AlwaysScrollableScrollPhysics(),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        itemCount: visits.length + (failed ? 1 : 0),
        itemBuilder: (context, i) {
          if (failed && i == 0) {
            // A refresh failed but the older data is still shown.
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: InfoBanner(
                text: c.error!,
                color: AppColors.danger,
                icon: Icons.error_outline_rounded,
                actionLabel: 'إعادة المحاولة',
                onAction: c.load,
              ),
            );
          }
          final visit = visits[failed ? i - 1 : i];
          return VisitCard(
            visit: visit,
            showReport: widget.showReport,
            onTap: () => widget.onOpen(visit),
          );
        },
      ),
    );
  }
}
