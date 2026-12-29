import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../primitives/nouveau_feedback_controls.dart';
import '../primitives/prism_press.dart';
import '../theme/nouveau_contrast.dart';
import '../theme/nouveau_labels.dart';
import '../theme/nouveau_theme.dart';

/// A controlled month grid. Navigation skips months without activity.
///
/// Dates are grouped by their written year, month and day. There is no time
/// zone conversion. Multiple entries for the same date are summed and the
/// first positive source key is passed to callbacks. Empty and negative counts
/// do not contribute to the totals or expose a selectable date.
///
/// Pass [selected] back from [onSelected] to keep the selection. When it
/// is missing or no longer active, the latest active day is shown.
class NouveauActivityCalendar extends StatelessWidget {
  const NouveauActivityCalendar({
    super.key,
    required this.days,
    required this.onSelected,
    this.selected,
    this.actionBuilder,
    this.footnote,
    this.empty = const SizedBox.shrink(),
  });

  final Map<DateTime, int> days;
  final DateTime? selected;
  final ValueChanged<DateTime> onSelected;
  final Widget Function(BuildContext, DateTime)? actionBuilder;
  final String? footnote;
  final Widget empty;

  // UTC gives stable month boundaries across daylight-saving changes. Keep
  // the caller's original key separately, even when it carries a time of day.
  static DateTime _date(DateTime d) => DateTime.utc(d.year, d.month, d.day);

  @override
  Widget build(BuildContext context) {
    final data = <DateTime, int>{};
    final keys = <DateTime, DateTime>{};
    for (final entry in days.entries) {
      if (entry.value <= 0) continue;
      final date = _date(entry.key);
      data[date] = (data[date] ?? 0) + entry.value;
      keys[date] ??= entry.key;
    }
    if (data.isEmpty) return empty;
    final dates = data.keys.toList()..sort();
    final cursor = this.selected == null ? null : _date(this.selected!);
    final selected = cursor != null && data.containsKey(cursor)
        ? cursor
        : dates.last;
    void select(DateTime day) => onSelected(keys[day]!);
    final active = dates
        .where((d) => DateUtils.isSameMonth(d, selected))
        .toList();
    final earlier = dates.lastIndexWhere((d) => d.isBefore(active.first));
    final later = dates.indexWhere((d) => d.isAfter(active.last));
    final loc = MaterialLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final start = DateTime.utc(selected.year, selected.month);
    final offset = (start.weekday - loc.firstDayOfWeekIndex) % 7;
    final count = DateUtils.getDaysInMonth(start.year, start.month);
    final peak = data.values.reduce(math.max);
    final total = active.fold(0, (a, d) => a + data[d]!);
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: NouveauContentPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  IconButton(
                    tooltip: context.nouveauText(
                      '上个活跃月份',
                      'Previous active month',
                    ),
                    onPressed: earlier < 0
                        ? null
                        : () => select(dates[earlier]),
                    icon: const Icon(Icons.chevron_left_rounded),
                  ),
                  Expanded(
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          loc.formatMonthYear(selected),
                          style: text.titleLarge,
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: context.nouveauText('下个活跃月份', 'Next active month'),
                    onPressed: later < 0 ? null : () => select(dates[later]),
                    icon: const Icon(Icons.chevron_right_rounded),
                  ),
                ],
              ),
              Text(
                context.nouveauText(
                  '活跃 ${active.length} 天 · $total 次',
                  '${active.length} active ${active.length == 1 ? 'day' : 'days'} · $total ${total == 1 ? 'activity' : 'activities'}',
                ),
                textAlign: TextAlign.center,
                style: text.bodyMedium,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  for (var i = 0; i < 7; i++)
                    Expanded(
                      child: Text(
                        loc.narrowWeekdays[(i + loc.firstDayOfWeekIndex) % 7],
                        textAlign: TextAlign.center,
                        style: text.labelMedium,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              for (var first = 1 - offset; first <= count; first += 7)
                Row(
                  children: [
                    for (var i = first; i < first + 7; i++)
                      Expanded(
                        child: i < 1 || i > count
                            ? const SizedBox.shrink()
                            : _day(
                                context,
                                DateTime.utc(start.year, start.month, i),
                                selected,
                                peak,
                                data,
                                select,
                              ),
                      ),
                  ],
                ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      _label(context, selected, data[selected]!),
                      style: text.titleSmall,
                    ),
                  ),
                  if (actionBuilder != null)
                    actionBuilder!(context, keys[selected]!),
                ],
              ),
              if (footnote != null && footnote!.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  footnote!,
                  style: text.bodySmall?.copyWith(
                    color: context.nouveau.scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  String _label(BuildContext context, DateTime day, int count) {
    final date = MaterialLocalizations.of(context).formatShortDate(day);
    return context.nouveauText(
      '$date · $count 次',
      '$date · $count ${count == 1 ? 'activity' : 'activities'}',
    );
  }

  Widget _day(
    BuildContext context,
    DateTime day,
    DateTime selected,
    int peak,
    Map<DateTime, int> data,
    ValueChanged<DateTime> select,
  ) {
    final scheme = context.nouveau.scheme;
    final active = data[day];
    final current = selected == day;
    final shade = active == null
        ? scheme.surfaceContainer
        : Color.alphaBlend(
            scheme.primary.withValues(
              alpha: .20 + .80 * math.sqrt(active / peak),
            ),
            scheme.surfaceContainer,
          );
    final ink = nouveauContrastingInk(shade, backdrop: scheme.surface);
    final cell = Container(
      alignment: Alignment.center,
      margin: const EdgeInsets.all(2),
      height: 40,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: shade,
        borderRadius: BorderRadius.circular(10),
      ),
      foregroundDecoration: current
          ? BoxDecoration(
              border: Border.all(color: ink, width: 2),
              borderRadius: BorderRadius.circular(10),
            )
          : null,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          '${day.day}',
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: active == null ? scheme.onSurfaceVariant : ink,
            fontWeight: active == null ? FontWeight.w400 : FontWeight.bold,
          ),
        ),
      ),
    );
    if (active == null) return ExcludeSemantics(child: cell);
    final label = _label(context, day, active);
    return PrismPress(
      onTap: () => select(day),
      selected: current,
      child: Semantics(
        label: label,
        child: Tooltip(
          message: label,
          excludeFromSemantics: true,
          child: ExcludeSemantics(child: cell),
        ),
      ),
    );
  }
}
