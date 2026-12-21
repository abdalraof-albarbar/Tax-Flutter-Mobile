import 'package:material_ui/material_ui.dart';

import '../../controllers/visits_controller.dart';
import '../../models/visit.dart';
import '../theme.dart';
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
  String _search = '';

  List<Visit> _visible() {
    final query = _search.trim();
    final filter = widget.filters[_filter.clamp(0, widget.filters.length - 1)];
    return widget.source().where((v) {
      if (!filter.test(v)) return false;
      if (query.isEmpty) return true;
      return v.title.contains(query) ||
          v.taxNumber.contains(query) ||
          '${v.id}' == query ||
          '${v.reportId}' == query;
    }).toList();
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
        child: TextField(
          onChanged: (value) => setState(() => _search = value),
          decoration: const InputDecoration(
            hintText: 'ابحث باسم المحل أو الرقم الضريبي أو الرقم',
            prefixIcon: Icon(Icons.search),
            isDense: true,
          ),
        ),
      ),
      SizedBox(
        height: 44,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: widget.filters.length,
          separatorBuilder: (_, _) => const SizedBox(width: 8),
          itemBuilder: (context, i) => ChoiceChip(
            label: Text(widget.filters[i].label),
            selected: _filter == i,
            onSelected: (_) => setState(() => _filter = i),
            labelStyle: TextStyle(
              color: _filter == i ? AppColors.primary : AppColors.text,
              fontWeight: _filter == i ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
      const SizedBox(height: 4),
      Expanded(
        child: ListenableBuilder(
          listenable: widget.controller,
          builder: (context, _) => RefreshIndicator(
            onRefresh: widget.controller.load,
            child: _list(),
          ),
        ),
      ),
    ],
  );

  Widget _list() {
    final c = widget.controller;
    const padding = EdgeInsets.fromLTRB(16, 8, 16, 24);
    // Lists must scroll so pull-to-refresh works on empty and error states.
    if (!c.loaded && c.loading) {
      return ListView(padding: padding, children: const [SkeletonList()]);
    }
    if (!c.loaded && c.error != null) {
      return ListView(
        padding: padding,
        children: [ErrorState(message: c.error!, onRetry: c.load)],
      );
    }
    final visits = _visible();
    return ListView.builder(
      padding: padding,
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: visits.isEmpty ? 1 : visits.length + (c.error != null ? 1 : 0),
      itemBuilder: (context, i) {
        if (visits.isEmpty) {
          return EmptyState(
            title: _search.isEmpty ? widget.emptyTitle : 'لا توجد نتائج للبحث',
            text: _search.isEmpty ? 'اسحب للأسفل للتحديث.' : null,
          );
        }
        if (i == visits.length) {
          // A refresh failed but older data is still shown.
          return InfoBanner(
            text: c.error!,
            color: AppColors.danger,
            icon: Icons.error_outline,
          );
        }
        return VisitCard(
          visit: visits[i],
          showReport: widget.showReport,
          onTap: () => widget.onOpen(visits[i]),
        );
      },
    );
  }
}
