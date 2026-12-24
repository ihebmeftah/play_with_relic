import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_extensions.dart';
import '../../models/calendar.dart';
import 'entry_style.dart';

/// Everything on the selected [day], in full. Tap an entry to open it.
class DayPanel extends StatelessWidget {
  const DayPanel({
    super.key,
    required this.day,
    required this.entries,
    required this.onOpen,
  });

  final DateTime day;
  final List<CalendarEntry> entries;
  final void Function(CalendarEntry entry) onOpen;

  @override
  Widget build(BuildContext context) {
    return ShadCard(
      key: const ValueKey('day-panel'),
      title: Text(
        DateFormat('EEEE, MMMM d').format(day),
        style: context.text.large,
      ),
      child: Padding(
        padding: const EdgeInsets.only(top: AppSpacing.sm),
        child: entries.isEmpty
            ? Text('Nothing on this day.', style: context.text.muted)
            : Column(
                children: [
                  for (final e in entries)
                    _Row(entry: e, onTap: () => onOpen(e)),
                ],
              ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.entry, required this.onTap});

  final CalendarEntry entry;
  final VoidCallback onTap;

  String get _details => switch (entry) {
    MeetingEntry(:final meeting) => [
      meetingTimes(meeting),
      ?meeting.location,
    ].join(' · '),
    TaskEntry(:final task) => [
      'Due · ${task.status.label}',
      ?task.project?.name,
      ?task.assignee?.name,
    ].join(' · '),
    ProjectEntry(:final project) => 'Project · ${project.status.label}',
  };

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Icon(
                    entryIcon(entry),
                    size: 16,
                    color: kindColor(context, entry.kind),
                  ),
                ),
                Gap.md,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        entry.title,
                        style: context.text.small.copyWith(
                          fontWeight: FontWeight.w600,
                          decoration: isDone(entry)
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                      Text(
                        _details,
                        style: context.text.muted.copyWith(fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
