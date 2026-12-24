import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_extensions.dart';
import '../../models/calendar.dart';
import 'entry_style.dart';

/// Six weeks of days. Roomy cells list their first entries; [compact] ones
/// (phones) show a dot per entry. Tap a day to select it.
class MonthGrid extends StatelessWidget {
  const MonthGrid({
    super.key,
    required this.month,
    required this.selected,
    required this.today,
    required this.entriesOn,
    required this.onSelect,
    required this.onOpen,
    required this.compact,
  });

  final DateTime month;
  final DateTime selected;
  final DateTime today;
  final List<CalendarEntry> Function(DateTime day) entriesOn;
  final void Function(DateTime day) onSelect;
  final void Function(CalendarEntry entry) onOpen;
  final bool compact;

  static const _shown = 3;

  @override
  Widget build(BuildContext context) {
    final days = monthGrid(month);
    final border = BorderSide(color: context.colors.border);
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: AppRadius.card,
        border: Border.fromBorderSide(border),
      ),
      child: Column(
        children: [
          Row(
            children: [
              for (final d in days.take(7))
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.sm,
                    ),
                    child: Text(
                      compact
                          ? DateFormat.E().format(d)[0]
                          : DateFormat.E().format(d),
                      textAlign: TextAlign.center,
                      style: context.text.muted.copyWith(fontSize: 12),
                    ),
                  ),
                ),
            ],
          ),
          for (var week = 0; week < 6; week++)
            DecoratedBox(
              decoration: BoxDecoration(border: Border(top: border)),
              child: Row(
                children: [
                  for (var i = 0; i < 7; i++)
                    Expanded(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          border: i == 0 ? null : Border(left: border),
                        ),
                        child: _day(context, days[week * 7 + i]),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _day(BuildContext context, DateTime day) {
    final colors = context.colors;
    final entries = entriesOn(day);
    final isToday = day == today;
    final isSelected = day == selected;
    final inMonth = day.month == month.month;

    final number = Container(
      width: 24,
      height: 24,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isToday ? colors.primary : null,
      ),
      child: Text(
        '${day.day}',
        style: context.text.small.copyWith(
          fontSize: 12,
          color: isToday
              ? colors.primaryForeground
              : inMonth
              ? colors.foreground
              : colors.mutedForeground,
        ),
      ),
    );

    return Semantics(
      button: true,
      selected: isSelected,
      label:
          '${DateFormat.yMMMMd().format(day)}, '
          '${entries.length} ${entries.length == 1 ? 'entry' : 'entries'}',
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          key: ValueKey('day-${DateFormat('yyyy-MM-dd').format(day)}'),
          behavior: HitTestBehavior.opaque,
          onTap: () => onSelect(day),
          child: Container(
            height: compact ? 52 : 112,
            color: isSelected
                ? colors.primary.withValues(alpha: 0.12)
                : inMonth
                ? null
                : colors.muted.withValues(alpha: 0.35),
            padding: const EdgeInsets.all(AppSpacing.xs),
            child: Column(
              crossAxisAlignment: compact
                  ? CrossAxisAlignment.center
                  : CrossAxisAlignment.stretch,
              children: [
                if (compact)
                  number
                else
                  Align(alignment: Alignment.centerLeft, child: number),
                const SizedBox(height: AppSpacing.xxs),
                if (compact)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (final e in entries.take(_shown))
                        Container(
                          width: 6,
                          height: 6,
                          margin: const EdgeInsets.symmetric(horizontal: 1),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: kindColor(context, e.kind),
                          ),
                        ),
                    ],
                  )
                else ...[
                  for (final e in entries.take(_shown))
                    _Chip(entry: e, onTap: () => onOpen(e)),
                  if (entries.length > _shown)
                    Text(
                      '+${entries.length - _shown} more',
                      style: context.text.muted.copyWith(
                        fontSize: 11,
                        height: 1.2,
                      ),
                    ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.entry, required this.onTap});

  final CalendarEntry entry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = kindColor(context, entry.kind);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 18,
        margin: const EdgeInsets.only(bottom: 2),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
        alignment: Alignment.centerLeft,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(4),
          border: Border(left: BorderSide(color: color, width: 2)),
        ),
        child: Text(
          // What matters first: the end is often cut off.
          switch (entry) {
            MeetingEntry(:final meeting) =>
              '${timeFormat.format(meeting.startsAt)} ${meeting.title}',
            ProjectEntry(:final project, :final isStart) =>
              '${isStart ? 'Start' : 'Due'}: ${project.name}',
            TaskEntry(:final task) => task.title,
          },
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.text.small.copyWith(
            fontSize: 11,
            height: 1.2,
            decoration: isDone(entry) ? TextDecoration.lineThrough : null,
          ),
        ),
      ),
    );
  }
}
