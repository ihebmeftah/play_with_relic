import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../core/theme/theme_extensions.dart';
import '../../../tasks/models/task.dart';
import '../../models/calendar.dart';

final timeFormat = DateFormat.Hm();

Color kindColor(BuildContext context, CalendarKind kind) => switch (kind) {
  CalendarKind.meetings => context.colors.primary,
  CalendarKind.tasks => context.colors.warning,
  CalendarKind.projects => context.colors.success,
};

IconData entryIcon(CalendarEntry entry) => switch (entry) {
  MeetingEntry() => LucideIcons.users,
  TaskEntry(:final task) =>
    task.status == TaskStatus.done
        ? LucideIcons.circleCheck
        : LucideIcons.squareCheckBig,
  ProjectEntry(isStart: true) => LucideIcons.flag,
  ProjectEntry() => LucideIcons.flagTriangleRight,
};

bool isDone(CalendarEntry entry) =>
    entry is TaskEntry && entry.task.status == TaskStatus.done;

/// "09:30 – 10:00", with the day when it ends on another one.
String meetingTimes(Meeting m) {
  final end = timeFormat.format(m.endsAt);
  final sameDay = dayOf(m.startsAt) == dayOf(m.endsAt);
  return '${timeFormat.format(m.startsAt)} – '
      '${sameDay ? end : '${DateFormat.MMMd().format(m.endsAt)}, $end'}';
}
